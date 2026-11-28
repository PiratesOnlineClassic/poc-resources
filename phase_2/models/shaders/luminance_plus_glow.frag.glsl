// GLSL port of luminance_plus_glow.cg's fragment program (originally Cg
// profile arbvp1 arbfp1). See luminance_plus_glow.vert.glsl for context on
// why this port exists (this Panda3D build has no Cg support compiled in).
//
// Cg's k_glowfactor and k_glow are the "glowfactor" and "glow" shader
// inputs set by Blur.py, and tex_0 (TEXUNIT0) is the card's own texture,
// p3d_Texture0.
#version 120

varying vec2 l_texcoord0;

uniform vec4 glowfactor;
uniform sampler2D p3d_Texture0;
uniform sampler2D glow;

void main()
{
  vec4 o_color;
//  vec3 luminance_constants = vec3 (0.299, 0.587, 0.114);
  vec3 luminance_constants = vec3 (0.2125, 0.7154, 0.0721);
  vec4 color;
  vec4 glow_color;
  float luminance;

  color = texture2D(p3d_Texture0, l_texcoord0);
  glow_color = texture2D(glow, l_texcoord0);

  luminance = dot (color.xyz, luminance_constants);
  if (false)
  {
    // display luminance only
    color.xyz = vec3 (luminance);
  }
  else
  {
    // modify original color with luminance
    if (luminance >= 0.00)
    {
        color.xyz = color.xyz * luminance * 0.75;
    }
    else
    {
        color.xyz = color.xyz * 0.33;
    }

    // TEST
    // color.xyz = color.xyz;
  }

  color.xyz = color.xyz + (glow_color.xyz * glowfactor.x);
  o_color.xyz = color.xyz;

  o_color.w = 1.0;

  gl_FragColor = o_color;
}
