// GLSL port of water008_20.cg's vertex program (originally Cg profile
// arbvp1 arbfp1).
//
// This Panda3D build has no Cg support compiled in
// ("Tried to load Cg shader, but no Cg support is enabled"), so the
// original water008_*.cg shaders can never load. This is a line-for-line
// GLSL translation, preserving the exact same math and the same /trans_
// uniform names (Panda3D binds shader inputs by name identically for Cg
// and GLSL). This vertex program is textually identical between
// water008_20.cg and water008_2X.cg in the original Cg source, so
// water008_2X.vert.glsl is a copy of this file.
#version 120

attribute vec4 p3d_Vertex;
attribute vec3 p3d_Normal;
attribute vec4 p3d_MultiTexCoord0;

varying vec2 l_texcoord0;
varying vec4 l_texcoord1;    // reflection projective texture coordinates
varying vec3 l_normal;
varying vec3 l_surface_pos;
varying vec3 l_interpolate;  // xy = color map uv, z = fog factor
varying vec2 l_alpha_uv;     // xy = alpha color map uv

uniform vec4 fogexpdensity;
uniform vec4 map;       // xy = map origin, zw = map scaling factor
uniform vec4 alphamap;  // xy = alpha map origin, zw = alpha map scaling factor

uniform mat4 trans_view_to_world;
uniform mat4 trans_model_to_view;
uniform mat4 trans_model_to_apiclip;

void main() {
  vec4 vertex = vec4(p3d_Vertex.xyz, 1.0);
  vec4 position = trans_model_to_apiclip * vertex;

  // NOTE: the water mesh's *static, baked* vertex normals point in -Z
  // (downward), which used to require negating here (see repo memory,
  // Bug 8). Now that SeaPatchNode.update()/doWave()/doFlat() actually run
  // every frame (Bug 9) and rewrite the vertex buffer's normal column with
  // correctly-oriented (+Z, upward) dynamic wave normals each frame, the
  // negation is no longer correct and must NOT be applied - p3d_Normal is
  // used as-is.
  l_normal = p3d_Normal;
  l_surface_pos = vertex.xyz;

  l_texcoord0 = p3d_MultiTexCoord0.xy;

  vec4 view_space_position = trans_model_to_view * vertex;

  // world coordinates to map UV
  vec2 world_space_position = (trans_view_to_world * view_space_position).xy;
  l_interpolate.xy = (world_space_position.xy - map.xy) * map.zw;

  l_alpha_uv.xy = (world_space_position.xy - alphamap.xy) * alphamap.zw;

  // FOG
  l_interpolate.z = 1.0 - exp(-1.0 * (fogexpdensity.x * view_space_position.y));

  // Equivalent to multiplying `position` by the standard Cg
  // NDC[-1,1] -> [0,1] bias/scale matrix
  // { 0.5 0 0 0.5 / 0 0.5 0 0.5 / 0 0 0.5 0.5 / 0 0 0 1 }.
  l_texcoord1 = vec4(
      0.5 * (position.x + position.w),
      0.5 * (position.y + position.w),
      0.5 * (position.z + position.w),
      position.w);

  gl_Position = position;
}
