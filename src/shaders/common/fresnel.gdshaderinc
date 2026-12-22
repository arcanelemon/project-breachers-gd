// See also: "res://src/shaders/fresnel.png

#include "falloff.gdshaderinc"

float fresnel_weight(vec3 N, vec3 V, vec3 L, float power, float size, float falloff) {
	float d = dot(N, V);
	float p = pow(1.0 - d, power);
	float rim = falloff_weight(size, falloff, p);
	float lit = smoothstep(0.0, 0.2, dot(N, L));
	return rim * lit;
}