shader_type canvas_item;

uniform float wool_grain : hint_range(0.0, 0.2) = 0.085;
uniform float fuzz_rim : hint_range(0.0, 0.35) = 0.14;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.12);
	return fract(p.x * p.y);
}

float smooth_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec4 base = COLOR;
	if (base.a < 0.01) {
		discard;
	}

	// Multi-scale needle-felted merino wool tufts & criss-cross fiber curls
	float tuft = smooth_noise(FRAGCOORD.xy * 0.19);
	float lock_n = smooth_noise(FRAGCOORD.xy * 0.45 + vec2(tuft * 1.8));
	float micro = hash21(floor(FRAGCOORD.xy * 1.35));
	float curl = sin(FRAGCOORD.x * 0.62 + tuft * 5.4) * cos(FRAGCOORD.y * 0.62 + lock_n * 5.4) * 0.5 + 0.5;
	float fiber = (tuft * 0.28 + lock_n * 0.30 + micro * 0.22 + curl * 0.20) - 0.5;

	float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	float dark_guard = smoothstep(0.12, 0.38, luma);

	vec3 col = base.rgb + vec3(fiber * wool_grain * mix(0.45, 1.0, dark_guard));
	// Warm studio wool bloom (softest on mid/light wool, subtle on dark thread)
	col += vec3(0.022, 0.015, 0.005) * (fuzz_rim * 3.8) * mix(0.35, 1.0, dark_guard);
	COLOR = vec4(clamp(col, 0.0, 1.0), base.a);
}
