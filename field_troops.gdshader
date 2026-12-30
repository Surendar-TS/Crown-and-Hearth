shader_type spatial;
render_mode specular_disabled;

void vertex() {
	float part = COLOR.a;
	float angle = 0.0;
	vec2 pivot = vec2(79.0, 0.0);
	if (part < 0.4) {
		angle = (INSTANCE_CUSTOM.r - 0.5) * (part < 0.2 ? 0.68 : -0.68);
	} else if (part < 0.8) {
		pivot = vec2(128.0, 0.0);
		angle = part < 0.6 ? (INSTANCE_CUSTOM.g - 0.5) * 2.5 : -INSTANCE_CUSTOM.a * 0.48;
	}
	mat2 swing = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
	VERTEX.yz = pivot + swing * (VERTEX.yz - pivot);
	NORMAL.yz = swing * NORMAL.yz;
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0,0.57,0.27), INSTANCE_CUSTOM.b);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.9;
}
