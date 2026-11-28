// GLSL port of half_tonemap.cg's fragment program (originally Cg profile arbvp1
// arbfp1). See half_tonemap.vert.glsl for context on why this port exists (this
// Panda3D build has no Cg support compiled in).
//
// Cg's k_parameters, k_factors, k_parameters2, k_original and k_average
// are the "parameters", "factors", "parameters2", "original" and "average"
// shader inputs set by Blur.py, and tex_0 (TEXUNIT0) is the card's own
// texture (the blurred image), p3d_Texture0. enable_half_display is a
// compile-time toggle, matching the original Cg #define.
#version 120

#define enable_half_display 1

varying vec2 l_texcoord0;

uniform vec4 parameters;
uniform vec4 factors;
uniform vec4 parameters2;
uniform sampler2D p3d_Texture0;
uniform sampler2D original;
uniform sampler2D average;

void main()
{
  vec4 color;
  vec4 original_color;
  vec4 blurred_color;

  float c_exposure;
  float c_gamma;
  float c_exposure2;

  float c_factor;
  float c_factor2;

  float minimum_exposure;
  float maximum_exposure;

  c_exposure = parameters.x;
  c_gamma = parameters.y;
  c_exposure2 = parameters.z;

  c_factor = factors.x;
  c_factor2 = factors.y;

  minimum_exposure = factors.z;
  maximum_exposure = factors.w;

  // use average scene luminance to adjust exposure
  if (parameters.w > 0.0)
  {
    float exposure;
    vec4 average_color;

    float luminance;
    vec3 luminance_constants = vec3 (0.2125, 0.7154, 0.0721);

    average_color = texture2D (average, vec2 (0.0, 0.0));
    luminance = dot (average_color.xyz, luminance_constants);

    exposure = 0.5 / luminance;
    if (exposure < minimum_exposure)
    {
      exposure = minimum_exposure;
    }
    if (exposure > maximum_exposure)
    {
      exposure = maximum_exposure;
    }

    c_exposure = exposure;
    c_exposure2 = exposure;
  }

  original_color = texture2D (original, l_texcoord0);
#if enable_half_display
  if (l_texcoord0.x < 0.5)
  {
    color.xyz = original_color.xyz;
  }
  else
#endif
  {
    blurred_color = texture2D (p3d_Texture0, l_texcoord0);
    blurred_color.xyz = blurred_color.xyz * c_exposure2;

    color.xyz = (original_color.xyz * c_exposure * c_factor) + (blurred_color.xyz * c_factor2);

    color.xyz = mix(original_color.xyz, color.xyz, parameters2.x);
  }

  color.xyz = pow (color.xyz, vec3 (c_gamma));
  color.w = 1.0;

  gl_FragColor = color;
}
