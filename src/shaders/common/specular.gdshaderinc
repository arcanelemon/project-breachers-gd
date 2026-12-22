
// See also: "res://src/shaders/specular.png

#include "clip.gdshaderinc"
#include "falloff.gdshaderinc"

float specular_weight(vec3 N, vec3 V, vec3 L, float strength, float size, float falloff) {
	vec3 H = normalize(V + L);
	float d = dot(N, H);
	float d_clamped = clamp(d, 0.0, 1.0);
	
	return strength * falloff_weight(size, falloff, d_clamped);
}

float specular_stencil(vec3 N, vec3 V, vec3 L, sampler2D stencil_tex, vec2 stencil_scale) {
	// Build an orthonormal basis (T,B) around N WITHOUT mesh tangents
	//
	// First, we need to build a vector that anything but parallel to N; we will arbitrarily use
	// world up here.
	vec3 up = (abs(N.y) < 1.0) ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	
	// Next, we build our Tangent and Binormal vectors.
	vec3 T = cross(up, N);
	vec3 B = cross(N, T);

	// Project H into that local plane to get UVs
	vec3 H = normalize(L + V);
	vec2 tex_uv = vec2(dot(H, T), dot(H, B)) * stencil_scale + 0.5;
	
	// cutout stencil to prevent wrapping
	float tex_bounds = step(0.0, tex_uv.x) * step(tex_uv.x, 1.0) * 
		step(0.0, tex_uv.y) * step(tex_uv.y, 1.0);
	
	vec3 tex_color = texture(stencil_tex, tex_uv).rgb;
	return tex_color.r * tex_bounds;
}