shader_type spatial;
render_mode diffuse_burley;
uniform int season = 0;
uniform bool building = false;
varying vec3 tint;

void vertex() {
	vec3 base = COLOR.rgb;
	if (!OUTPUT_IS_SRGB) {
		base = mix(pow((base + 0.055) / 1.055, vec3(2.4)), base / 12.92, lessThanEqual(base, vec3(0.04045)));
	}
	float value = dot(base, vec3(0.25, 0.6, 0.15));
	bool tree = VERTEX.y > 50.0;
	bool road = abs(VERTEX.x) < 285.0 && VERTEX.y == 0.0;
	tint = base;
	if (building) {
		if (season == 3 && VERTEX.y > 160.0 && NORMAL.y > 0.32) {
			float cover = smoothstep(165.0, 222.0, VERTEX.y);
			tint = mix(base, vec3(0.67, 0.76, 0.81), 0.91 * cover);
		}
	} else if (season == 0 && !road) {
		tint *= vec3(0.92, 1.19, 1.04);
	} else if (season == 1 && !road) {
		tint *= tree ? vec3(1.0, 1.08, 0.88) : vec3(1.38, 1.12, 0.9);
	} else if (season == 2 && !road) {
		// Keep a mix of evergreens and copper crowns.
		vec3 copper = vec3(1.74, 0.94, 0.41) * value;
		float warmth = tree ? smoothstep(0.92, 1.04, base.r / max(base.g, 0.001)) : 0.56 + 0.20 * sin(VERTEX.x * 0.005 + VERTEX.z * 0.009);
		tint = mix(base, copper, warmth);
	} else if (season == 3) {
		vec3 snow = vec3(0.70, 0.83, 0.95) * (0.68 + 0.55 * value);
		float cover = tree ? smoothstep(0.25, 0.47, NORMAL.y) * mix(0.33, 1.0, smoothstep(105.0, 315.0, VERTEX.y)) : (road ? 0.14 : 0.91);
		if (!tree && VERTEX.y > 0.0) cover = 0.34;
		tint = mix(base * vec3(0.8, 0.94, 1.15), snow, cover);
	}
}
void fragment() {
	ALBEDO = tint;
	ROUGHNESS = 0.91;
}
