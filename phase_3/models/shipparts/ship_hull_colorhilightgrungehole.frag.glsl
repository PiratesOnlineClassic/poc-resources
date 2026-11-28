// GLSL port of ship_hull_colorhilightgrungehole.cg's fragment program (originally Cg profile
// arbvp1 arbfp1).
//
// This Panda3D build has no Cg support compiled in
// ("Tried to load Cg shader, but no Cg support is enabled"), so the
// original ship_hull_colorhilightgrungehole.cg can never load. This is a line-for-line GLSL
// translation with the same math. Nothing in the game code or the ship
// models in resources loads the ship hull shaders today; the port keeps
// them usable if something does.
//
// Bindings: tex_N : TEXUNITN is p3d_TextureN (texture stage N of the
// hull geometry); k_fogColor is setShaderInput('fogColor', ...). The Cg
// `register (c2)` binding is dropped; Panda binds inputs by name.
#version 120

varying vec4 l_color0;
varying vec2 l_texcoord0;
varying vec2 l_texcoord1;
varying vec2 l_texcoord3;
varying vec4 l_fogFactor;
varying vec4 l_lightColor;
varying vec4 l_compositeColor;

uniform sampler2D p3d_Texture0;
uniform sampler2D p3d_Texture1;
uniform sampler2D p3d_Texture3;
uniform vec4 fogColor;

void main() {
  vec4 baseTexVal         = texture2D(p3d_Texture0, l_texcoord0);
  vec4 baseTexColor       = vec4(1.0, 1.0, 1.0, 1.0); // TODO: grab the tex_0's texture stage color
       baseTexColor       = baseTexVal * baseTexColor;

  vec4 hilightTexVal      = texture2D(p3d_Texture1, l_texcoord1);
  vec4 hilightTexColor    = vec4(1.0, 1.0, 1.0, 1.0); // TODO: grab the tex_1's texture stage color
       hilightTexColor    = hilightTexVal * hilightTexColor;

  vec4 blendColor         = l_color0 * l_lightColor;
       blendColor.w       = l_color0.w;

  vec4 holeColor          = texture2D(p3d_Texture3, l_texcoord3);

  vec4 preFadeColor       = baseTexColor * hilightTexColor * blendColor * holeColor;

  vec3 preFogColor        = mix(l_compositeColor.xyz, preFadeColor.xyz, l_lightColor.w);

  vec3 postFogColor       = mix(preFogColor, fogColor.xyz, l_fogFactor.x);

  gl_FragColor.xyz        = postFogColor;
  gl_FragColor.w          = preFadeColor.w;
}
