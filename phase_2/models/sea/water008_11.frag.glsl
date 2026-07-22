// GLSL port of water008_11.cg (originally Cg profile vp20 fp20).
//
// See water008_11.vert.glsl for context on why this port exists.
#version 120

// NOTE: enable_reflection / enable_color_map are declared in the original
// Cg source but are not actually referenced in this particular fragment
// program (reflection is applied unconditionally below); kept here only
// for documentation parity with the source file.
#define enable_reflection 1
#define enable_color_map 1
#define enable_alpha_map 1

varying vec2 l_texcoord0;
varying vec2 l_texcoord1;
varying vec2 l_interpolate;
varying vec2 l_alpha_uv;
varying vec4 l_color;

uniform vec4 fogcolor;
uniform vec4 reflectionparameters;

uniform sampler2D watercolortexture;
uniform sampler2D reflectiontexture;
uniform sampler2D wateralphatexture;

void main() {
  vec4 water_color = texture2D(watercolortexture, l_interpolate.xy);
  vec4 reflection_texel = texture2D(reflectiontexture, l_texcoord1.xy);

  float reflection_factor = reflectionparameters.z;

  vec4 output_color = l_color * water_color;
  output_color.xyz = output_color.xyz + (reflection_factor * reflection_texel.xyz);

  // FOG
  output_color.xyz = mix(output_color.xyz, fogcolor.xyz, l_color.w);

  // ALPHA
#if enable_alpha_map
  output_color.w = 1.0 - texture2D(wateralphatexture, l_alpha_uv.xy).x;
#else
  output_color.w = 1.0;
#endif

  gl_FragColor = output_color;
}
