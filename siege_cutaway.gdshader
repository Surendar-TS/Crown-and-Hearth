shader_type spatial;
render_mode specular_disabled;

// Fighters are projected in orthographic view space (centimetres). Remove
// foreground fragments only, retaining the wall behind a visible fighter.
uniform vec3 fighters[40];
uniform int count;
uniform float half_height;

void fragment() {
	for (int i = 0; i < count; i++) {
		vec3 d = VERTEX - fighters[i];
		if (d.z <= 0.0) { continue; }
		d.y = max(0.0, abs(d.y) - half_height);
		float radius = length(d.xy);
		// A stippled margin keeps the shape of the foreground readable.
		if (radius < 85.0) {
			float noise = fract(52.982 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711, 0.00584))));
			if (radius < 49.0 + 36.0 * noise) { discard; }
		}
	}
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.91;
}
