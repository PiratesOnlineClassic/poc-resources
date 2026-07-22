// GLSL port of water008_11.cg (originally Cg profile vp20 fp20).
//
// This Panda3D build has no Cg support compiled in
// ("Tried to load Cg shader, but no Cg support is enabled"), so the
// original water008_*.cg shaders can never load. This is a line-for-line
// GLSL translation of the original vertex program, preserving the exact
// same math and the same /trans_ uniform names (Panda3D binds shader
// inputs by name identically for Cg and GLSL).
#version 120

attribute vec4 p3d_Vertex;
attribute vec3 p3d_Normal;
attribute vec4 p3d_MultiTexCoord0;

varying vec2 l_texcoord0;    // unused by the fragment program, kept for parity
varying vec2 l_texcoord1;    // projective texture coordinates
varying vec2 l_interpolate;  // xy = color map uv
varying vec2 l_alpha_uv;     // xy = alpha color map uv
varying vec4 l_color;        // w = fog factor

uniform vec4 lightposition;
uniform vec4 ambientcolor;
uniform vec4 diffusecolor;
uniform vec4 lightparameters;
uniform vec4 watercolor;

uniform vec4 fogexpdensity;
uniform vec4 map;       // xy = map origin, zw = map scaling factor
uniform vec4 alphamap;  // xy = alpha map origin, zw = alpha map scaling factor

uniform mat4 trans_view_to_world;
uniform mat4 trans_model_to_view;
uniform mat4 trans_model_to_apiclip;

void main() {
  vec4 vertex = vec4(p3d_Vertex.xyz, 1.0);
  vec4 position = trans_model_to_apiclip * vertex;

  l_texcoord0 = p3d_MultiTexCoord0.xy;

  vec4 view_space_position = trans_model_to_view * vertex;

  // world coordinates to map UV
  vec2 world_space_position = (trans_view_to_world * view_space_position).xy;
  l_interpolate.xy = (world_space_position.xy - map.xy) * map.zw;

  l_alpha_uv.xy = (world_space_position.xy - alphamap.xy) * alphamap.zw;

  // use alpha component for fog
  l_color.w = 1.0 - exp(-1.0 * (fogexpdensity.x * view_space_position.y));

  // Equivalent to multiplying `position` by the standard Cg
  // NDC[-1,1] -> [0,1] bias/scale matrix
  // { 0.5 0 0 0.5 / 0 0.5 0 0.5 / 0 0 0.5 0.5 / 0 0 0 1 }, then dividing by w.
  vec4 projective_coordinates = vec4(
      0.5 * (position.x + position.w),
      0.5 * (position.y + position.w),
      0.5 * (position.z + position.w),
      position.w);
  l_texcoord1.xy = projective_coordinates.xy / projective_coordinates.w;

  vec3 light_position = lightposition.xyz;
  float diffuse_factor2 = lightparameters.x;

  // point light
  vec3 light_direction = normalize(vertex.xyz - light_position);
  vec3 opposite_light_direction = normalize(-light_direction);

  // NOTE: the water mesh's *static, baked* vertex normals point in -Z
  // (downward), which used to require negating here (see repo memory,
  // Bug 8). Now that SeaPatchNode.update()/doWave()/doFlat() actually run
  // every frame (Bug 9) and rewrite the vertex buffer's normal column with
  // correctly-oriented (+Z, upward) dynamic wave normals each frame, the
  // negation is no longer correct and must NOT be applied - p3d_Normal is
  // used as-is.
  float diffuse = dot(p3d_Normal, opposite_light_direction);
  l_color.xyz = (diffusecolor.xyz * diffuse * diffuse_factor2) + ambientcolor.xyz;

  gl_Position = position;
}
