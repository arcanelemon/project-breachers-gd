#include "clip.gdshaderinc"

// See also: "res://src/shaders/normal_tangent_binnormal.png"

vec2 parallax_uv(vec3 T, vec3 N, vec3 B, vec3 V, vec2 U, float depth) {
	mat3 ortho_mat = mat3(T, N, -B);
	vec3 ortho_view = V * ortho_mat;
	return  U +  ortho_view.xz * -depth;
}