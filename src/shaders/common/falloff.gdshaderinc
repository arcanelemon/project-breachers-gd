
float falloff_weight(float size, float falloff, float amount) {
	float cutoff = 1.0 - size;
	return smoothstep(cutoff - falloff, cutoff, amount);
}