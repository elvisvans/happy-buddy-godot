shader_type canvas_item;

uniform float grain_strength : hint_range(0.0, 0.15) = 0.048;
uniform float sheen_amount : hint_range(0.0, 0.3) = 0.09;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.12);
	return fract(p.x * p.y);
}

void fragment() {
	// Preserve TEXTURE sampling and alpha via Godot 4's pre-populated COLOR.
	// Use FRAGCOORD-only wool-fiber grain (no UV.y gradients) so StyleBoxTexture 9-patch
	// cushions, button text glyphs, and button icons stay crisp and uncorrupted.
	vec4 base = COLOR;
	if (base.a < 0.01) {
		discard;
	}

	vec2 p1 = floor(FRAGCOORD.xy * 0.62);
	vec2 p2 = floor(FRAGCOORD.xy * 1.48);
	float n1 = hash21(p1);
	float n2 = hash21(p2);
	float weave = sin(FRAGCOORD.x * 0.85 + FRAGCOORD.y * 0.85) * 0.5 + 0.5;
	float fiber = (n1 * 0.48 + n2 * 0.36 + weave * 0.16) - 0.5;

	// Guard dark cocoa ink text/glyphs from noisy grain while giving pastel/cream wool rich fiber
	float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	float wool_mask = smoothstep(0.18, 0.46, luma);
	float grain = fiber * grain_strength * mix(0.22, 1.0, wool_mask);
	vec3 warm_sheen = vec3(0.018, 0.013, 0.005) * (sheen_amount * 1.1) * wool_mask;

	vec3 col = base.rgb + vec3(grain) + warm_sheen;
	COLOR = vec4(clamp(col, 0.0, 1.0), base.a);
}
