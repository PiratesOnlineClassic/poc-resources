// GLSL port of water007_2X.cg's fragment program (originally Cg profile
// arbvp1 arbfp1). See water007_2X.vert.glsl for context on why this port
// exists (this Panda3D build has no Cg support compiled in).
//
// The enable_* flags below are compile-time toggles, matching the original
// Cg `#define`s exactly (this older tier has foam on, always applies the
// LIGHT 1 term, scales the color map by 1.5 instead of the
// watercolorfactor/watercoloradd inputs, and uses the blended perturbation
// with a saturate on the projected uv). The Cg `register (cN)` bindings are
// dropped; Panda binds every input by name.
//
// Samplers: tex_0_d/_n/_bb/_low2 keep the names water008_*.glsl use,
// which SeaPatch.py sets explicitly with setShaderInput('tex_0_d', ...)
// etc. (GLSL has no Cg-style related-texture suffix lookup). tex_0 is
// declared but unused, as in the Cg.
#version 120

#define enable_foam 1
#define enable_reflection 1
#define enable_specular 1
#define enable_perturbation 1
#define enable_color_map 1
#define enable_alpha_map 1
#define debug_display_desintation_alpha 0

varying vec2 l_texcoord0;
varying vec4 l_texcoord1;
varying vec3 l_normal;
varying vec3 l_surface_pos;
varying vec3 l_interpolate;
varying vec2 l_alpha_uv;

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

uniform sampler2D tex_0;
uniform sampler2D tex_0_d;
uniform sampler2D tex_0_n;
uniform sampler2D tex_0_bb;
uniform sampler2D tex_0_low2;
uniform sampler2D watercolortexture;
uniform sampler2D reflectiontexture;
uniform sampler2D wateralphatexture;

void main() {
  float diffuse_factor = 0.35;
  float specular_exponent = 20.0;

  float diffuse_factor2 = lightparameters.x;
  float specular_factor2 = lightparameters.y;
  float specular_exponent2 = lightparameters.z;

  vec4 colormap_d = texture2D(tex_0_d, (l_texcoord0 + uvanim.xy) * 2.0);

  // get the normal map texels and convert them from rgb [0,1] format into normal format [-1, 1]
  vec4 normalmap = (texture2D(tex_0_n, l_texcoord0 + uvanim.zw) * 2.0) - 1.0;
  vec4 normalmap2 = (texture2D(tex_0_bb, l_texcoord0 + uvanim.xy) * 2.0) - 1.0;
  vec4 normalmap3 = texture2D(tex_0_low2, l_texcoord0 + uvanim.xy) - 1.0;

  // LIGHT 1: this light puts a little bit shine on the surface
  vec3 light_position = vec3(0.0, -200.0, -1000.0);
  float specular_factor = 0.075;

  // point light
  vec3 light_direction = normalize(light_position - l_surface_pos);
  vec3 opposite_light_direction = normalize(-light_direction);

  // blend normals
  vec3 world_normal = (normalmap.xzy * 0.10) + (normalmap2.xzy * 0.25) + (l_normal * 0.70);
  world_normal = normalize(world_normal);

  float diffuse = dot(world_normal, opposite_light_direction);
  vec3 reflection_vector = normalize((2.0 * diffuse * world_normal) - opposite_light_direction);

  // using opposite_light_direction instead of surface_to_camera_vector
  float specular = specular_factor * pow(clamp(dot(reflection_vector, opposite_light_direction), 0.0, 1.0), specular_exponent);
  diffuse = diffuse * diffuse_factor;
  if (diffuse < 0.0) {
    diffuse = 0.0;
    specular = 0.0;
  }

  vec4 base_water_color;
  vec4 water_color;

#if enable_color_map
  base_water_color = texture2D(watercolortexture, l_interpolate.xy);
  base_water_color.xyz *= 1.50;
#else
  base_water_color = watercolor;
#endif
  water_color = (colormap_d * 0.10) + (diffuse * base_water_color) + specular;

#if 0
  // for low end shader version ???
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

  // LIGHT 2: this is the primary light
  light_position = lightposition.xyz;

  // the camera only moves in the z direction for the water mesh
  vec3 camera_position = vec3(0.0, 0.0, cameraposition.z);
  vec3 surface_to_camera_vector = normalize(camera_position - l_surface_pos);

  // point light
  light_direction = normalize(l_surface_pos - light_position);
  opposite_light_direction = normalize(-light_direction);

  vec3 surface_normal;

  // bias the normal pointing up and a little towards the camera
#if 0
  surface_normal = normalize(vec3(0.0, -0.2, 1.0));
#else
  surface_normal = normalize(vec3(0.0, -0.1, 1.0));
#endif

  // blend normals
  // this is not true normal mapping since we do not have binormal and tangent vectors
  surface_normal = surface_normal + (l_normal * 0.10) + (normalmap2.xyz * 0.05);
  surface_normal = normalize(surface_normal);

  diffuse = dot(surface_normal, opposite_light_direction);

  reflection_vector = normalize((2.0 * diffuse * surface_normal) - opposite_light_direction);
  specular = specular_factor2 * pow(clamp(dot(reflection_vector, surface_to_camera_vector), 0.0, 1.0), specular_exponent2);

  diffuse = diffuse * diffuse_factor2;

  // DEBUG OVERRIDE
#if 0
  diffuse = diffuse_factor2;
  specular = 0.0;
#endif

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

  vec4 output_color = (ambientcolor * water_color) + (diffuse * diffusecolor * water_color) + (specular * specularcolor);

  // FOAM
#if enable_foam
  light_position = vec3(0.0, -4100.0, 13600.0);

  opposite_light_direction = normalize(light_position - l_surface_pos);

  vec3 normal_bias = vec3(0.0, 0.0, 0.0);

  surface_normal = normalize(l_normal + (normalmap2.xyz * 0.2) + (normal_bias * 0.25));
  diffuse = dot(surface_normal, opposite_light_direction);

  vec3 camera_position2 = vec3(0.0, 0.0, -5.0);
  vec3 surface_to_camera_vector2 = normalize(camera_position2 - l_surface_pos);

  reflection_vector = normalize((2.0 * diffuse * surface_normal) - opposite_light_direction);
  specular = clamp(dot(reflection_vector, surface_to_camera_vector2), 0.0, 1.0);

  // foam altitude attenuation
  float maximum_altitude = 500.0;
  float z_factor = (maximum_altitude - min(camera_position.z, maximum_altitude)) / maximum_altitude;

  // foam distance attenuation
  float maximum_distance = 350.0;
  float y_factor = (maximum_distance - min(l_surface_pos.y, maximum_distance)) / maximum_distance;

  output_color.xyz += specular * z_factor * y_factor;
#endif

#if enable_reflection
  output_color.xyz = output_color.xyz + (reflection_factor * reflection_texel.xyz);
#endif

  // FOG
  output_color.xyz = mix(output_color.xyz, fogcolor.xyz, l_interpolate.z);

  // ALPHA
#if enable_alpha_map
  output_color.w = 1.0 - texture2D(wateralphatexture, l_alpha_uv.xy).x;
#else
  output_color.w = watercolor.w;
#endif

#if debug_display_desintation_alpha
  output_color.xyz = vec3(reflection_texel.w);
  output_color.w = 1.0;
#endif

  gl_FragColor = output_color;
}
