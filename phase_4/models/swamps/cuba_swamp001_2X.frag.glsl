// GLSL port of cuba_swamp001_2X.cg's fragment program (originally Cg
// profile arbvp1 arbfp1). See cuba_swamp001_2X.vert.glsl for context on
// why this port exists (this Panda3D build has no Cg support compiled in).
//
// The enable_* flags below are compile-time toggles, matching the original
// Cg `#define`s exactly. The commented-out debug o_color overrides at the
// end of the Cg are left out.
//
// Samplers: Cg k_d/k_n/k_bb/k_low2 are Swamp.py's
// setShaderInput('d'/'n'/'bb'/'low2', ...), and k_watercolortexture,
// k_reflectiontexture and k_wateralphatexture are Water.py's
// 'watercolortexture'/'reflectiontexture'/'wateralphatexture' inputs
// (DistributedGameArea.py sets the color and alpha textures from the
// island's swamp model), so they are declared under those names. tex_0 is
// the swamp model's own stage 0 texture (p3d_Texture0).
#version 120

#define enable_reflection 1
#define enable_specular 0
#define enable_perturbation 1
#define enable_color_map 1
#define enable_alpha_map 1
#define enable_opacity_map 1
#define enable_color 1
#define debug_display_desintation_alpha 0

varying vec2 l_texcoord0;
varying vec4 l_texcoord1;
varying vec3 l_normal;
varying vec3 l_surface_pos;
varying vec3 l_interpolate;
varying vec3 l_alpha_uv;
varying vec4 l_color;

uniform vec4 fogcolor;
uniform vec4 uvanim;
uniform vec4 lightposition;
uniform vec4 cameraposition;
uniform vec4 ambientcolor;
uniform vec4 diffusecolor;
uniform vec4 specularcolor;
uniform vec4 lightparameters;
uniform vec4 watercolor;
uniform vec4 reflectionparameters;

uniform sampler2D p3d_Texture0;  // Cg tex_0
uniform sampler2D d;
uniform sampler2D n;
uniform sampler2D bb;
uniform sampler2D low2;
uniform sampler2D watercolortexture;
uniform sampler2D reflectiontexture;
uniform sampler2D wateralphatexture;

void main() {
  float diffuse_factor2 = lightparameters.x;
  float specular_factor2 = lightparameters.y;
  float specular_exponent2 = lightparameters.z;

  vec4 colormap_d = texture2D(d, (l_texcoord0 + uvanim.xy) * 2.0);

  vec4 colormap = texture2D(p3d_Texture0, l_texcoord0);

  // get the normal map texels and convert them from rgb [0,1] format into normal format [-1, 1]
  vec4 normalmap = (texture2D(n, l_texcoord0 + uvanim.zw) * 2.0) - 1.0;
  vec4 normalmap2 = (texture2D(bb, l_texcoord0 + uvanim.xy) * 2.0) - 1.0;
  vec4 normalmap3 = texture2D(low2, l_texcoord0 + uvanim.xy) - 1.0;

  vec4 water_color;

#if enable_color_map
  water_color = texture2D(watercolortexture, l_interpolate.xy * 32.0);

//  water_color.xyz = vec3(0.5);
#else
  water_color = watercolor;
#endif

  // REFLECTION
  float reflection_factor = 0.0;
  vec4 reflection_texel = vec4(0.0);

#if enable_reflection
  reflection_factor = reflectionparameters.z;

#if enable_perturbation
  vec2 projection_uv = l_texcoord1.xy / l_texcoord1.w;
  vec2 perturbation_factor = reflectionparameters.xy;
  projection_uv = projection_uv +
      reflectionparameters.w * ((normalmap3.xy - normalmap3.yx) * perturbation_factor) +
      (1.0 - reflectionparameters.w) * ((normalmap2.xy - normalmap2.yx) * perturbation_factor);

  // keep uv [0, 1], should use texture clamp render state instead
  projection_uv = clamp(projection_uv, 0.0, 1.0);

  reflection_texel = texture2D(reflectiontexture, projection_uv);
#else
  reflection_texel = texture2DProj(reflectiontexture, l_texcoord1);
#endif
#endif

  // LIGHT: this is the primary light
  vec3 light_position = lightposition.xyz;

  vec3 camera_position = vec3(cameraposition.x, cameraposition.y, cameraposition.z);
  vec3 surface_to_camera_vector = normalize(camera_position - l_surface_pos);

  // point light
  vec3 light_direction = normalize(l_surface_pos - light_position);
  vec3 opposite_light_direction = normalize(-light_direction);

  // bias the normal pointing up and a little towards the camera
  vec3 surface_normal = normalize(vec3(0.0, -0.1, 1.0));

  // blend normals
  // this is not true normal mapping since we do not have binormal and tangent vectors
//  surface_normal = (surface_normal + (l_normal * 0.10) + (normalmap2.xyz * 0.05));

  vec4 normalmap4;

  normalmap4 = (texture2D(n, (l_alpha_uv.xy * 16.0) + uvanim.zw) * 2.0) - 1.0;
//  normalmap4 = (texture2D(low2, l_alpha_uv.xy * 32.0) * 2.0) - 1.0;
//  normalmap4 = texture2D(n, l_alpha_uv.xy);
  surface_normal = normalmap4.xyz;

  surface_normal = normalize(surface_normal);

  opposite_light_direction = vec3(0.0, 0.0, 1.0);

  float diffuse = dot(surface_normal, opposite_light_direction);

  vec3 reflection_vector = normalize((2.0 * diffuse * surface_normal) - opposite_light_direction);
  float specular = specular_factor2 * pow(clamp(dot(reflection_vector, surface_to_camera_vector), 0.0, 1.0), specular_exponent2);

  diffuse = diffuse * diffuse_factor2;

  if (diffuse < 0.0) {
    diffuse = 0.0;
    specular = 0.0;
  }

#if enable_specular == 0
  specular = 0.0;
#endif

#if enable_reflection
  if (reflection_texel.w > 0.0) {
    specular = 0.0;
  }
#endif

//  vec4 output_color = (ambientcolor * water_color) + (diffuse * diffusecolor * water_color) + (specular * specularcolor);
  vec4 output_color = (ambientcolor * watercolor) + (diffuse * diffusecolor * watercolor) + (specular * specularcolor);

#if enable_reflection
  output_color.xyz = output_color.xyz + (reflection_factor * reflection_texel.xyz);
#endif

  // input texture alpha = reflection opacity
#if enable_opacity_map
  float opacity = texture2D(wateralphatexture, l_alpha_uv.xy).x;

//  output_color.xyz = (colormap.xyz * opacity) + (output_color.xyz * (1.0 - opacity));
  output_color.xyz = (water_color.xyz * opacity) + (output_color.xyz * (1.0 - opacity));
#endif

#if enable_color
  output_color.xyz = output_color.xyz * l_color.xyz;
#endif

  // FOG
  output_color.xyz = mix(output_color.xyz, fogcolor.xyz, l_interpolate.z);

#if enable_alpha_map
//  output_color.w = 1.0 - texture2D(wateralphatexture, l_alpha_uv.xy).x;
  output_color.w = texture2D(wateralphatexture, l_alpha_uv.xy).y;
#else
  // ALPHA
  output_color.w = 1.0;
#endif

#if debug_display_desintation_alpha
  output_color.xyz = vec3(reflection_texel.w);
  output_color.w = 1.0;
#endif

  gl_FragColor = output_color;
}
