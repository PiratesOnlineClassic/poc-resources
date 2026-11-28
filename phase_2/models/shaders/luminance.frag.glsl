// GLSL port of luminance.cg's fragment program (originally Cg profile
// arbvp1 arbfp1). See luminance.vert.glsl for context on why this port
// exists (this Panda3D build has no Cg support compiled in).
//
// tex_0 (TEXUNIT0) is the card's own texture, p3d_Texture0.
#version 120

varying vec2 l_texcoord0;

uniform sampler2D p3d_Texture0;

void main()
{
  vec4 o_color;
//  vec3 luminance_constants = vec3 (0.299, 0.587, 0.114);
  vec3 luminance_constants = vec3 (0.2125, 0.7154, 0.0721);
  vec4 color;
  float luminance;

  color = texture2D(p3d_Texture0, l_texcoord0);
  luminance = dot (color.xyz, luminance_constants);
  if (false)
  {
    // display luminance only
    o_color.xyz = vec3 (luminance);
  }
  else
  {
    // modify original color with luminance
    if (luminance >= 0.00)
    {
        o_color.xyz = color.xyz * luminance * 0.75;
    }
    else
    {
        o_color.xyz = color.xyz * 0.33;
    }

    // TEST
    // o_color.xyz = color.xyz;
  }
  o_color.w = 1.0;

  gl_FragColor = o_color;
}
