shader_type canvas_item;

uniform float border_px : hint_range(0.0, 12.0) = 5.0;
uniform float hint_glow : hint_range(0.0, 1.0) = 0.0;
uniform float felt_grain : hint_range(0.0, 0.2) = 0.065;
uniform vec4 backing_color : source_color = vec4(1.0, 0.968, 0.915, 1.0);
uniform vec4 thread_color : source_color = vec4(0.37, 0.24, 0.19, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.28, 0.19, 0.14, 0.24);
uniform vec4 glow_color : source_color = vec4(1.0, 0.80, 0.22, 1.0);

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float wool_noise(vec2 uv) {
	vec2 p = uv * 95.0;
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	float n1 = mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
	float fiber = hash21(floor(uv * 210.0));
	return mix(n1, fiber, 0.38) - 0.5;
}

void fragment() {
	vec2 ps = TEXTURE_PIXEL_SIZE;
	vec4 src = texture(TEXTURE, UV);

	// 8-direction ring sample for cream die-cut stuffed felt backing & golden hint glow
	float max_a = src.a;
	float glow_a = src.a;
	float r_border = border_px;
	float r_glow = border_px + 5.5 + 2.5 * sin(TIME * 6.0);

	for (int i = 0; i < 8; i++) {
		float ang = float(i) * 0.78539816;
		vec2 dir = vec2(cos(ang), sin(ang));
		max_a = max(max_a, texture(TEXTURE, UV + dir * ps * r_border).a);
		max_a = max(max_a, texture(TEXTURE, UV + dir * ps * (r_border * 0.55)).a);
		if (hint_glow > 0.01) {
			glow_a = max(glow_a, texture(TEXTURE, UV + dir * ps * r_glow).a);
		}
	}

	// Soft drop shadow beneath die-cut stuffed felt patch
	float sh_a = texture(TEXTURE, UV - vec2(2.0, 4.6) * ps).a;
	sh_a = max(sh_a, texture(TEXTURE, UV - vec2(2.0, 4.6) * ps + vec2(r_border * 0.75, 0.0) * ps).a);

	float grain = wool_noise(UV);

	// Soften harsh pure-black SVG strokes into warm cocoa wool (#463128) + plush wool dome
	vec3 fg = src.rgb;
	float luma = dot(fg, vec3(0.299, 0.587, 0.114));
	float dark_mask = 1.0 - smoothstep(0.04, 0.36, luma);
	vec3 warm_cocoa = mix(vec3(0.275, 0.192, 0.157), thread_color.rgb, 0.45);
	fg = mix(fg, warm_cocoa, dark_mask * 0.90);

	// Pillowy 3D studio dome lighting on foreground applique
	float top_puff = clamp(1.0 - length((UV - vec2(0.35, 0.30)) * 1.38), 0.0, 1.0);
	float bot_shade = clamp(1.0 - length((UV - vec2(0.68, 0.76)) * 1.45), 0.0, 1.0);
	fg = mix(fg, fg * 1.10 + vec3(0.055, 0.042, 0.020), top_puff * mix(0.62, 0.34, dark_mask));
	fg = mix(fg, fg * 0.89, bot_shade * 0.32 * (1.0 - dark_mask));
	fg += vec3(grain * (felt_grain * mix(1.08, 1.40, dark_mask)));

	// Compose layers: shadow -> golden hint aura -> stuffed cream felt backing -> felt icon
	vec4 out_col = vec4(0.0);

	if (sh_a > 0.05) {
		out_col = vec4(shadow_color.rgb, shadow_color.a * sh_a);
	}

	if (hint_glow > 0.01 && glow_a > 0.05) {
		float pulse = 0.65 + 0.35 * sin(TIME * 6.0);
		vec4 gc = vec4(glow_color.rgb, glow_a * hint_glow * pulse * 0.88);
		out_col.rgb = mix(out_col.rgb, gc.rgb, gc.a);
		out_col.a = max(out_col.a, gc.a);
	}

	if (max_a > 0.05) {
		// Subtle warm cream cushion bevel along lower edge of the backing pad
		float upper_sample = texture(TEXTURE, UV - vec2(0.0, -r_border * 0.48) * ps).a;
		float lip_shade = clamp(max_a - upper_sample, 0.0, 1.0) * 0.14;
		vec3 back_rgb = backing_color.rgb + vec3(grain * (felt_grain * 0.82)) - vec3(lip_shade * 0.55, lip_shade * 0.68, lip_shade * 0.85);
		float ba = smoothstep(0.08, 0.52, max_a);
		out_col.rgb = mix(out_col.rgb, back_rgb, ba);
		out_col.a = max(out_col.a, ba);
	}

	if (src.a > 0.01) {
		out_col.rgb = mix(out_col.rgb, fg, src.a);
		out_col.a = max(out_col.a, src.a);
	}

	COLOR = out_col * v_modulate;
}
