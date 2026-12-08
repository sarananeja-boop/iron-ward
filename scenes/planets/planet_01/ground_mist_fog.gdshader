shader_type fog;

uniform float base_density : hint_range(0.0, 1.0) = 0.28;
uniform vec3 fog_albedo : source_color = vec3(0.50, 0.56, 0.64);
uniform vec3 fog_emission : source_color = vec3(0.020, 0.024, 0.032);
uniform vec3 wind_velocity = vec3(0.65, 0.0, 0.20);
uniform float noise_scale = 0.26;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));

	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);
	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.56;
	for (int i = 0; i < 3; i++) {
		v += a * value_noise(p);
		p = p * 2.04 + vec3(17.1, 31.7, 11.3);
		a *= 0.48;
	}
	return v;
}

void fog() {
	// Subtle ~20% rolling ground mist: visible drifting wisps across the cobblestones without washing out the world
	float height_fade = pow(smoothstep(1.0, 0.08, UVW.y), 1.35) * smoothstep(0.0, 0.05, UVW.y);
	vec2 horiz = UVW.xz * 2.0 - 1.0;
	float edge_fade = smoothstep(1.0, 0.42, length(horiz));

	vec3 sample_pos = WORLD_POSITION * noise_scale - wind_velocity * TIME * 0.28;
	float wisps = fbm(sample_pos);
	float mist_shape = smoothstep(0.28, 0.74, wisps);
	float mask = height_fade * edge_fade * (0.24 + 0.76 * mist_shape);

	DENSITY = base_density * mask;
	ALBEDO = fog_albedo;
	EMISSION = fog_emission * mask;
}
