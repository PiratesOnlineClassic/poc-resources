// GLSL port of cuba_swamp001_2X.cg's vertex program (originally Cg profile
// arbvp1 arbfp1).
//
// This Panda3D build has no Cg support compiled in
// ("Tried to load Cg shader, but no Cg support is enabled"), so the
// original cuba_swamp001_2X.cg can never load. This is a line-for-line GLSL
// translation with the same math, following the water008_*.glsl ports:
// the Cg `k_` uniforms are declared under their shader input names
// (Water.py's setShaderInput('map', ...) binds k_map), and the trans_
// matrices keep their names.
// Unlike swamp002_2X this variant passes the vertex color through
// (p3d_Color, white when the mesh has no color column) for the
// fragment program's enable_color tint.
#version 120

attribute vec4 p3d_Vertex;
attribute vec3 p3d_Normal;
attribute vec4 p3d_Color;
attribute vec4 p3d_MultiTexCoord0;

varying vec2 l_texcoord0;
varying vec4 l_texcoord1;    // reflection projective texture coordinates
varying vec3 l_normal;
varying vec3 l_surface_pos;
varying vec3 l_interpolate;  // xy = color map uv, z = fog factor
varying vec3 l_alpha_uv;     // xy = alpha color map uv
varying vec4 l_color;

uniform vec4 fogexpdensity;
uniform vec4 map;       // xy = map origin, zw = map scaling factor
uniform vec4 alphamap;  // xy = alpha map origin, zw = alpha map scaling factor

uniform mat4 trans_view_to_world;
uniform mat4 trans_model_to_view;
uniform mat4 trans_model_to_apiclip;

void main() {
  vec4 vertex = vec4(p3d_Vertex.xyz, 1.0);
  vec4 position = trans_model_to_apiclip * vertex;

  l_normal = p3d_Normal;
  l_surface_pos = vertex.xyz;

  l_texcoord0 = p3d_MultiTexCoord0.xy;

  vec4 view_space_position = trans_model_to_view * vertex;

  // world coordinates to map UV
  vec2 world_space_position = (trans_view_to_world * view_space_position).xy;
  l_interpolate.xy = (world_space_position.xy - map.xy) * map.zw;

  // the Cg leaves l_alpha_uv.z unwritten; zero it so the varying is defined
  l_alpha_uv = vec3(0.0);
  l_alpha_uv.xy = (world_space_position.xy - alphamap.xy) * alphamap.zw;

  // FOG
  l_interpolate.z = 1.0 - exp(-1.0 * (fogexpdensity.x * view_space_position.y));

  // Equivalent to multiplying `position` by the standard Cg
  // NDC[-1,1] -> [0,1] bias/scale matrix
  // { 0.5 0 0 0.5 / 0 0.5 0 0.5 / 0 0 0.5 0.5 / 0 0 0 1 }
  // (a row-major Cg literal; written out so there is no GLSL
  // column-major mat4 constructor to get backwards).
  l_texcoord1 = vec4(
      0.5 * (position.x + position.w),
      0.5 * (position.y + position.w),
      0.5 * (position.z + position.w),
      position.w);

  gl_Position = position;

  l_color = p3d_Color;
}
