

vec2 refract_uv(sampler2D normal, vec2 normal_scale, vec2 normal_offset, vec2 uv, vec2 screen_uv) {
	vec2 normal_uv = uv * normal_scale + normal_offset;
	vec3 normal_col = texture(normal, normal_uv).rgb;
	normal_col = normal_col * 2.0 - 1.0; // 0-1 -> -1-1 todo: make util method
	return screen_uv +  normal_col.rg;
}