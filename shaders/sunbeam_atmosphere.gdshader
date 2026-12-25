shader_type canvas_item;

uniform float beam_intensity : hint_range(0.0, 0.4) = 0.12;
uniform float night_tint : hint_range(0.0, 1.0) = 0.0;
uniform float warmth : hint_range(0.0, 0.25) = 0.06;

void fragment() {
	// Soft angled golden sunbeams streaming from top-right / top-left
	float diag = UV.x * 0.85 + UV.y * 0.45;
	float wave1 = sin(diag * 11.0 - TIME * 0.45) * 0.5 + 0.5;
	float wave2 = sin(diag * 19.0 + TIME * 0.28 + 1.3) * 0.5 + 0.5;
	float beam = pow(wave1 * 0.65 + wave2 * 0.35, 2.6);
	float top_fade = clamp(1.0 - UV.y * 1.15, 0.0, 1.0);
	float rays = beam * top_fade * beam_intensity * (1.0 - night_tint * 0.8);

	// Soft cozy diorama vignette around edges
	vec2 d = UV - vec2(0.5);
	float vig = smoothstep(0.42, 0.92, length(d));

	vec3 sun_col = vec3(1.0, 0.95, 0.78);
	vec3 vig_col = mix(vec3(0.32, 0.22, 0.16), vec3(0.10, 0.12, 0.28), night_tint);

	vec4 out_col = vec4(sun_col, rays + warmth * top_fade * (1.0 - night_tint));
	// Blend cozy vignette or sleepy twilight tint
	float dark_a = vig * 0.14 + night_tint * 0.26;
	out_col.rgb = mix(out_col.rgb, vig_col, clamp(dark_a / max(0.001, out_col.a + dark_a), 0.0, 1.0));
	out_col.a = clamp(out_col.a + dark_a, 0.0, 0.55);
	COLOR = out_col;
}
