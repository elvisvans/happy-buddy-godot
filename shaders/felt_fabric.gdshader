shader_type canvas_item;

uniform float grain_strength : hint_range(0.0, 0.15) = 0.048;
uniform float sheen_amount : hint_range(0.0, 0.3) = 0.09;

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
	// Screen-space consistent soft wool-felt fibers
	vec2 p1 = floor(FRAGCOORD.xy * 0.65);
	vec2 p2 = floor(FRAGCOORD.xy * 1.45);
	float n1 = hash21(p1);
	float n2 = hash21(p2);
	// Subtle diagonal cross-stitch micro weave
	float weave = sin(FRAGCOORD.x * 0.85 + FRAGCOORD.y * 0.85) * 0.5 + 0.5;
	float fiber = (n1 * 0.5 + n2 * 0.35 + weave * 0.15) - 0.5;

	// Warm top-left plush light pillow falloff
	float top_glow = clamp(1.0 - UV.y * 1.25, 0.0, 1.0) * sheen_amount;
	float bot_shade = clamp((UV.y - 0.55) * 1.4, 0.0, 1.0) * (sheen_amount * 0.75);

	vec3 col = base.rgb + vec3(fiber * grain_strength) + vec3(top_glow, top_glow * 0.92, top_glow * 0.75) - vec3(bot_shade * 0.7, bot_shade * 0.8, bot_shade * 0.9);
	COLOR = vec4(clamp(col, 0.0, 1.0), base.a);
}
