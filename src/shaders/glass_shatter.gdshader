shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha;

#define USE_REFRACT 1

// todo: replace alpha mask with greyscale mask for shader consistency
group_uniforms alpha_clip;
uniform sampler2D clip_mask;
uniform float clip_threshold = 0.5;
group_uniforms;

#ifdef USE_REFRACT
#include "common/refract.gdshaderinc"
group_uniforms refraction;
uniform vec3 refact_tint : source_color = vec3(1.0);
uniform float refract_tint_strength : hint_range(0.0, 1.0);
uniform sampler2D refract_normal: hint_normal;
uniform vec2 refract_uv_scale  = vec2(1.0, 1.0);
uniform vec2 refract_uv_offset = vec2(0.0, 0.0);
uniform float refract_strength: hint_range(0.0, 1.0, 0.2);
group_uniforms;
#endif

group_uniforms edge_highlights;
uniform vec3 edge_color: source_color = vec3(1.0);
uniform float edge_thickness;
group_uniforms;

uniform sampler2D SCREEN_TEXTURE: hint_screen_texture, filter_linear;

void fragment() {
	vec4 base_col = texture(clip_mask, UV);
	float alpha = base_col.a * step(clip_threshold, base_col.a);
	vec3 albedo;

	// todo: use shared refract shader
	vec3 screen_col = texture(SCREEN_TEXTURE, SCREEN_UV).rgb;

	#if USE_REFRACT
	vec2 refract_normal_uv = UV * refract_uv_scale + refract_uv_offset;

	vec3 refract_normal_col = texture(refract_normal, refract_normal_uv).rgb;
	refract_normal_col.g *= -1.0;
	refract_normal_col = refract_normal_col * 2.0 - 1.0; // 0-1 -> -1-1
	vec2 refract_uv = SCREEN_UV + alpha * refract_strength *  refract_normal_col.rg;

	vec3 refract_col = texture(SCREEN_TEXTURE, refract_uv).rgb;
	refract_col = refract_col * mix(vec3(1.0), refact_tint, refract_tint_strength);
	albedo = mix(screen_col, refract_col, refract_strength);
	#endif

	vec2 g = vec2(dFdx(alpha), dFdy(alpha));
	float edge_mag = length(g);

	vec3 V = normalize(VIEW);
	vec3 N = normalize(NORMAL);
	// Project view vector onto surface plane
	vec3 V_proj = normalize(V - N * dot(V, N));

	// Sample alpha slightly inward along highlight direction
	vec2 highlight_dir = normalize(V_proj.xy);
	vec2 hdir = normalize(highlight_dir);
	float alpha_offset = texture(clip_mask, UV - hdir * edge_thickness).a;

	// Edge mask: becomes 1 when the offset sample leaves the shard
	float edge_mask = clamp(alpha - alpha_offset, 0.0, 1.0);
	albedo = mix(albedo, edge_color, edge_mask);

	ALBEDO = albedo;
	ALPHA = alpha;
}
