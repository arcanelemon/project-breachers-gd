shader_type spatial;
render_mode blend_mix, cull_disabled;

// todo: this shader works pretty well, but does have an issue when multiple are stacked in view.
// 	Due to the limitation of using the hint_screen_texture, objects behind this shader will not be 
//  rendererd. Currently a 2D fix exists here, but we need to finda  fix for 3D if this proves an 
//  issue: https://www.youtube.com/watch?v=Kmc6zfhY_LI

#define USE_REFRACT 1
#define USE_PARALLAX 1
#define USE_SPECULAR 1
#define USE_FRESNEL 1

#include "common/clip.gdshaderinc"

group_uniforms transparency;
uniform vec4 tint: source_color = vec4(vec3(1.0), 0.0);
group_uniforms;

#if USE_REFRACT
#include "common/refract.gdshaderinc"
group_uniforms refraction;
uniform bool refraction_enabled;
uniform sampler2D refract_normal: hint_normal;
uniform vec2 refract_uv_scale  = vec2(1.0, 1.0);
uniform vec2 refract_uv_offset = vec2(0.0, 0.0);
uniform float refract_strength: hint_range(0.0, 1.0) = 1.0;
group_uniforms;
#endif

#if USE_PARALLAX
#include "common/parallax.gdshaderinc"
group_uniforms parallax;
uniform bool parallax_enabled;
uniform float parallax_depth;
uniform vec4 parallax_color: source_color = vec4(1.0);
uniform sampler2D parallax_texture;
uniform float parallax_clip_threshold: hint_range(0.0, 1.0) = 0.5;
uniform sampler2D parallax_clip_mask: filter_nearest;
group_uniforms;
#endif

group_uniforms overlay;
uniform bool overlay_enabled;
uniform vec4 overlay_color: source_color = vec4(1.0); 
uniform sampler2D overlay_texture;
uniform sampler2D overlay_clip_mask; 
uniform float overlay_clip_threshold: hint_range(0.0, 1.0) = 0.5;
group_uniforms;

#if USE_SPECULAR
#include "common/specular.gdshaderinc"
group_uniforms specular;
uniform bool specular_enabled;
uniform float specular_strength: hint_range(0.0, 1.0);
uniform float specular_size: hint_range(0.0, 1.0);
uniform float specular_falloff: hint_range(0.0, 1.0);
uniform vec3 specular_color: source_color = vec3(1.0);
uniform sampler2D specular_stencil_texture;
uniform vec2 specular_stencil_scale;
uniform sampler2D specular_clip_mask;
uniform float specular_clip_mask_threshold: hint_range(0.0, 1.0) = 0.5;
group_uniforms;
#endif

#if USE_FRESNEL
#include "common/fresnel.gdshaderinc"
group_uniforms fresnel;
uniform bool fresnel_enabled;
uniform float fresnel_power = 1.0;
uniform float fresnel_size: hint_range(0.0, 1.0) = 0.1;
uniform float fresnel_falloff: hint_range(0.0, 1.0)  = 0.02;
uniform vec4 fresnel_color: source_color = vec4(1.0);
group_uniforms;
#endif

uniform sampler2D SCREEN_TEXTURE: hint_screen_texture;

void fragment() {
	
	vec3 screen_col = texture(SCREEN_TEXTURE, SCREEN_UV).rgb;
	vec3 albedo_col = mix(screen_col, tint.rgb, tint.a);
	
	#if USE_REFRACT
	if (refraction_enabled) {
		vec2 refract_uv = refract_uv(refract_normal, refract_uv_scale, refract_uv_offset, UV, SCREEN_UV);
		vec3 refract_col = texture(SCREEN_TEXTURE, refract_uv).rgb;
		albedo_col = mix(albedo_col, refract_col, refract_strength);
	}
	#endif
	
	#if USE_PARALLAX
	if (parallax_enabled) {
		vec2 parallax_uv = parallax_uv(TANGENT, NORMAL, BINORMAL, VIEW, UV, parallax_depth);
		vec3 parallax_col = parallax_color.rgb * texture(parallax_texture, parallax_uv).rgb;
		float parallax_clip_weight = texture(parallax_clip_mask, parallax_uv).r;
		albedo_col = clip(albedo_col, parallax_col, parallax_clip_threshold, parallax_clip_weight);
	}
	#endif
	
	if (overlay_enabled) {
		vec3 overlay_col = overlay_color.rgb * texture(overlay_texture, UV).rgb;
		float overlay_mask = texture(overlay_clip_mask, UV).r;
	 	overlay_mask *= step(overlay_clip_threshold, overlay_mask);
		
		float overlay_weight = overlay_color.a * overlay_mask;
		albedo_col = mix(albedo_col, overlay_col, overlay_weight);
	}
	
	ALBEDO = vec3(0.0);
	EMISSION = albedo_col;
}

void light() {
	#if USE_SPECULAR
	if (specular_enabled && specular_strength > 0.0) {
		float spec_w = specular_weight(NORMAL, VIEW, LIGHT, specular_strength, specular_size, specular_falloff);
		float spec_stencil = specular_stencil(NORMAL, VIEW, LIGHT, specular_stencil_texture, specular_stencil_scale);
		float spec_mask = clip_mask(specular_clip_mask_threshold, specular_clip_mask, UV);
		vec3 spec_col = spec_w * spec_stencil * spec_mask * specular_color * LIGHT_COLOR;
		SPECULAR_LIGHT += spec_col;
	} 
	#endif
	
	#if USE_FRESNEL
	if (fresnel_enabled && fresnel_power > 0.0) {
		float fre_w = fresnel_color.a * fresnel_weight(NORMAL, VIEW, LIGHT, fresnel_power, fresnel_size, fresnel_falloff);
		vec3 fre_col = fre_w * fresnel_color.rgb;
		SPECULAR_LIGHT += fre_col;
	}
	#endif
}
