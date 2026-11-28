// GLSL port of blur_x.cg's fragment program (originally Cg profile
// arbvp1 arbfp1). See blur_x.vert.glsl for context on why this port
// exists (this Panda3D build has no Cg support compiled in).
//
// tex_0 (TEXUNIT0) is the card's own texture, p3d_Texture0.
#version 120

varying vec2 l_texcoord0;

uniform sampler2D p3d_Texture0;

void main()
{
  vec4 o_color;
  vec3 offset = vec3(1.0/1024.0, 5.0/1024.0, 9.0/1024.0);
  o_color =  texture2D(p3d_Texture0, vec2(l_texcoord0.x - offset.z, l_texcoord0.y)) * 5.0;
  o_color += texture2D(p3d_Texture0, vec2(l_texcoord0.x - offset.y, l_texcoord0.y)) * 8.0;
  o_color += texture2D(p3d_Texture0, vec2(l_texcoord0.x - offset.x, l_texcoord0.y)) * 10.0;
  o_color += texture2D(p3d_Texture0, vec2(l_texcoord0.x + offset.x, l_texcoord0.y)) * 10.0;
  o_color += texture2D(p3d_Texture0, vec2(l_texcoord0.x + offset.y, l_texcoord0.y)) * 8.0;
  o_color += texture2D(p3d_Texture0, vec2(l_texcoord0.x + offset.z, l_texcoord0.y)) * 5.0;
  o_color = o_color * 0.030;

  gl_FragColor = o_color;
}
