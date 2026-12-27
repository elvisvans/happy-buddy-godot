shader_type canvas_item;

// Soft Warm Wool-Felt Contact Shadow Shader
// Dual-zone radial falloff: tight cocoa occlusion core + wide honey-amber penumbra
// with subtle felt-fiber stipple so shadows melt warmly into wool grass, wood, and rugs.

uniform vec4 core_color : source_color = vec4(0.32, 0.19, 0.11, 0.42);
uniform vec4 penumbra_color : source_color = vec4(0.48, 0.30, 0.17, 0.22);
uniform float lift_amount : hint_range(0.0, 1.0) = 0.0;
uniform float softness : hint_range(0.5, 2.5) = 1.15;
uniform float fiber_grain : hint_range(0.0, 0.15) = 0.045;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.12);
	return fract(p.x * p.y);
}

void fragment() {
	// Normalized elliptical space centered at (0.5, 0.5)
	vec2 d = (UV - vec2(0.5, 0.5)) * 2.0;
	float r2 = dot(d, d);
	if (r2 >= 1.15) {
		discard;
	}

	// Lift widens penumbra softly and relaxes the tight contact core
	float core_spread = mix(4.8, 2.2, lift_amount) / softness;
	float pen_spread = mix(2.1, 1.45, lift_amount) / softness;

	float core_w = exp(-r2 * core_spread) * (1.0 - lift_amount * 0.62);
	float pen_w = exp(-r2 * pen_spread) * (1.0 - lift_amount * 0.36);

	// Smooth outer edge mask so the quad bounds are 100% invisible
	float edge_mask = 1.0 - smoothstep(0.62, 1.0, sqrt(r2));

	// Subtle wool-felt fiber grain inside penumbra
	float grain = (hash21(floor(FRAGCOORD.xy * 0.85)) - 0.5) * fiber_grain;

	float a_core = core_w * core_color.a * edge_mask;
	float a_pen = pen_w * penumbra_color.a * edge_mask;
	float total_a = clamp(a_core + a_pen * (1.0 - a_core * 0.55) + grain * edge_mask * 0.4, 0.0, 0.72);

	vec3 rgb = mix(penumbra_color.rgb, core_color.rgb, clamp(core_w * 1.15, 0.0, 1.0));
	rgb += vec3(grain * 0.65);

	COLOR = vec4(clamp(rgb, 0.0, 1.0), total_a) * v_modulate;
}
