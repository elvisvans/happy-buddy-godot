shader_type canvas_item;

uniform float wool_grain : hint_range(0.0, 0.2) = 0.085;
uniform float fuzz_rim : hint_range(0.0, 0.35) = 0.14;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.12);
	return fract(p.x * p.y);
}

void fragment() {
	vec4 base = COLOR;
	if (base.a < 0.01) {
		discard;
	}
	vec2 p1 = floor(FRAGCOORD.xy * 0.55);
	vec2 p2 = floor(FRAGCOORD.xy * 1.25);
	float n1 = hash21(p1);
	float n2 = hash21(p2);
	float curl = sin(FRAGCOORD.x * 0.7 + n1 * 6.28) * cos(FRAGCOORD.y * 0.7 + n2 * 6.28) * 0.5 + 0.5;
	float fiber = (n1 * 0.4 + n2 * 0.35 + curl * 0.25) - 0.5;

	vec3 col = base.rgb + vec3(fiber * wool_grain);
	// Warm studio plush tint
	col += vec3(0.018, 0.012, 0.004) * fuzz_rim * 4.0;
	COLOR = vec4(clamp(col, 0.0, 1.0), base.a);
}
