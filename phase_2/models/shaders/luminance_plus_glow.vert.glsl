// GLSL port of luminance_plus_glow.cg's vertex program (originally Cg profile arbvp1
// arbfp1).
//
// This Panda3D build has no Cg support compiled in
// ("Tried to load Cg shader, but no Cg support is enabled"), so the
// original luminance_plus_glow.cg shader can never load. This is a line-for-line GLSL
// translation, preserving the exact same math. Cg's mat_modelproj is
// Panda3D's p3d_ModelViewProjectionMatrix.
#version 120

attribute vec4 p3d_Vertex;
attribute vec4 p3d_MultiTexCoord0;

varying vec2 l_texcoord0;

uniform mat4 p3d_ModelViewProjectionMatrix;

void main()
{
  gl_Position = p3d_ModelViewProjectionMatrix * p3d_Vertex;
  l_texcoord0 = p3d_MultiTexCoord0.xy;
}
