

vec3 clip(vec3 a, vec3 b, float threshold, float weight) {
 		float mask = step(threshold, weight);
		return mix(a, b, mask);
}

vec3 clip(vec3 a, vec4 b, float threshold, float weight) {
 		float mask = step(threshold, weight) * b.a;
		return mix(a, b.rgb, mask);
}

float clip_mask(float threshold, sampler2D mask, vec2 U) {
	float w = texture(mask, U).r;
	return step(threshold, w);
}