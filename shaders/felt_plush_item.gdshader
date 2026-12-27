shader_type canvas_item;

// Lightweight Shader for Real Needle-Felted Wool Plush PNGs
// Keeps 100% of the real photographic merino wool look untouched normally,
// and wraps the plush silhouette in a warm pulsing golden magic halo when hint_glow > 0.

uniform float hint_glow : hint_range(0.0, 1.0) = 0.0;
uniform vec4 glow_color : source_color = vec4(1.0, 0.82, 0.24, 1.0);

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 src = texture(TEXTURE, UV);
	if (hint_glow <= 0.01) {
		COLOR = src * v_modulate;
	} else {
		vec2 ps = TEXTURE_PIXEL_SIZE;
		float pulse = 0.65 + 0.35 * sin(TIME * 6.0);
		float r = 7.0 + 3.0 * sin(TIME * 6.0);
		float max_a = src.a;
		for (int i = 0; i < 8; i++) {
			float ang = float(i) * 0.78539816;
			vec2 dir = vec2(cos(ang), sin(ang));
			max_a = max(max_a, texture(TEXTURE, UV + dir * ps * r).a);
			max_a = max(max_a, texture(TEXTURE, UV + dir * ps * (r * 0.52)).a);
		}
		float halo_a = clamp(max_a - src.a, 0.0, 1.0) * hint_glow * pulse * 0.92;
		vec3 rgb = mix(glow_color.rgb, src.rgb + vec3(0.06, 0.04, 0.01) * hint_glow * pulse, src.a);
		float out_a = max(src.a, halo_a);
		COLOR = vec4(clamp(rgb, 0.0, 1.0), out_a) * v_modulate;
	}
}
