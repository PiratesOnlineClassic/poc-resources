// GLSL port of average.cg's fragment program (originally Cg profile
// arbvp1 arbfp1). See average.vert.glsl for context on why this port
// exists (this Panda3D build has no Cg support compiled in).
//
// Cg's k_parameters is the "parameters" shader input set by Blur.py, and
// tex_0 (TEXUNIT0) is the card's own texture, p3d_Texture0.
#version 120

varying vec2 l_texcoord0;

uniform vec4 parameters;
uniform sampler2D p3d_Texture0;

void main()
{
  vec4 color;
  vec4 offset;

  vec4 x_offsets;
  vec4 y_offsets;
  vec4 offset_multipliters = vec4 (0.0, 2.0, 0.0, 0.0);

  offset = parameters;
  color.xyzw = vec4 (0.0);

  x_offsets = l_texcoord0.x + (offset.x * offset_multipliters);
  y_offsets = l_texcoord0.y + (offset.y * offset_multipliters);

  color += texture2D (p3d_Texture0, vec2 (x_offsets.x, y_offsets.x));
  color += texture2D (p3d_Texture0, vec2 (x_offsets.y, y_offsets.x));
  color += texture2D (p3d_Texture0, vec2 (x_offsets.x, y_offsets.y));
  color += texture2D (p3d_Texture0, vec2 (x_offsets.y, y_offsets.y));

  color = color * (1.0 / 4.0);
  color.w = 1.0;

  gl_FragColor = color;
}
