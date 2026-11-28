// GLSL port of ship_hull_colorhilightgrungehole.cg's vertex program (originally Cg profile
// arbvp1 arbfp1).
//
// This Panda3D build has no Cg support compiled in
// ("Tried to load Cg shader, but no Cg support is enabled"), so the
// original ship_hull_colorhilightgrungehole.cg can never load. This is a line-for-line GLSL
// translation with the same math. Nothing in the game code or the ship
// models in resources loads the ship hull shaders today; the port keeps
// them usable if something does.
//
// Bindings: the Cg `k_` uniforms are declared under their shader input
// names (k_fogExpDensity -> setShaderInput('fogExpDensity', ...), and
// alightColor, dlightColor, dlightVector, fadeDist likewise);
// mat_modelproj is p3d_ModelViewProjectionMatrix; the trans_ matrices
// keep their names, so trans_portalSlider_to_hull and trans_model_to_hull
// still need NodePath shader inputs named 'portalSlider' and 'hull'.
// vtx_texcoordN is p3d_MultiTexCoordN and vtx_color is p3d_Color.
//
// l_color0 and l_lightColor were Cg COLOR0/COLOR1 outputs, which arbvp1
// clamps to [0, 1] before interpolation; plain GLSL varyings are not
// clamped, so that clamp is written out explicitly.
#version 120

attribute vec4 p3d_Vertex;
attribute vec4 p3d_Normal;
attribute vec4 p3d_Color;
attribute vec4 p3d_MultiTexCoord0;
attribute vec4 p3d_MultiTexCoord1;
attribute vec4 p3d_MultiTexCoord3;

varying vec4 l_color0;
varying vec2 l_texcoord0;
varying vec2 l_texcoord1;
varying vec2 l_texcoord3;
varying vec4 l_fogFactor;
varying vec4 l_lightColor;
varying vec4 l_compositeColor;

uniform vec4 fogExpDensity;
uniform vec4 alightColor;
uniform vec4 dlightColor;
uniform vec4 dlightVector;
uniform mat4 trans_portalSlider_to_hull;
uniform mat4 trans_model_to_hull;
uniform vec4 fadeDist;
uniform mat4 trans_model_to_view;
uniform mat4 trans_model_to_world;
uniform mat4 p3d_ModelViewProjectionMatrix;

void main() {
  gl_Position           = p3d_ModelViewProjectionMatrix * p3d_Vertex;
  l_texcoord0           = p3d_MultiTexCoord0.xy;
  l_texcoord1           = p3d_MultiTexCoord1.xy;
  l_texcoord3           = p3d_MultiTexCoord3.xy;
  l_color0              = clamp(p3d_Color, 0.0, 1.0);
  l_compositeColor      = clamp(alightColor + dlightColor, 0.0, 1.0);

  // Fog calculations
  vec4 viewSpacePos     = trans_model_to_view * p3d_Vertex;
  l_fogFactor.x         = 1.0 - exp(-1.0 * (fogExpDensity.x * viewSpacePos.y));

  // Lighting Calculations
  vec3 worldVtxNormal   = normalize(mat3(trans_model_to_world) * p3d_Normal.xyz);
  vec3 dLightVec        = normalize(dlightVector.xyz);
  vec3 dIntensity       = vec3(clamp(-1.0 * dot(worldVtxNormal, dLightVec), 0.0, 1.0));
  l_lightColor.xyz      = (alightColor.xyz + (dIntensity * dlightColor.xyz));

  // Transparency wipe
  vec4 origin           = vec4(0.0, 0.0, 0.0, 1.0);
  vec4 wallModelPos     = trans_portalSlider_to_hull * origin;
  vec4 vtxModelPos      = trans_model_to_hull * p3d_Vertex;
  float aScale          = clamp((wallModelPos.y - vtxModelPos.y) * fadeDist.x, 0.0, 1.0);
        aScale          = aScale * aScale;

  l_lightColor.w        = p3d_Color.w * aScale;

  // COLOR1 output clamp (see header)
  l_lightColor          = clamp(l_lightColor, 0.0, 1.0);
}
