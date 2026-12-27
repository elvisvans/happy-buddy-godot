shader_type canvas_item;

uniform float beam_intensity : hint_range(0.0, 0.4) = 0.105;
uniform float night_tint : hint_range(0.0, 1.0) = 0.0;
uniform float warmth : hint_range(0.0, 0.25) = 0.05;
uniform vec2 beam_origin = vec2(0.76, 0.06);

void fragment() {
	// Feathered organic diagonal sunbeams radiating softly from window / sun origin
	vec2 rel = UV - beam_origin;
	float angle = atan(rel.y + 0.35, rel.x * 0.85 - 0.15);
	float wave1 = sin(angle * 7.5 - TIME * 0.26) * 0.5 + 0.5;
	float wave2 = sin(angle * 13.0 + TIME * 0.18 + 1.1) * 0.5 + 0.5;
	float beam = pow(wave1 * 0.62 + wave2 * 0.38, 2.2);

	float dist_fade = clamp(1.0 - length(rel * vec2(0.85, 1.05)) * 0.92, 0.0, 1.0);
	float top_fade = smoothstep(0.95, 0.08, UV.y);
	float rays = beam * dist_fade * top_fade * beam_intensity * (1.0 - night_tint * 0.85);

	// Warm golden tabletop glow + gentle twilight cozy vignette
	vec2 d = UV - vec2(0.5, 0.52);
	float vig = smoothstep(0.46, 0.96, length(d));

	vec3 sun_col = vec3(1.0, 0.95, 0.80);
	vec3 vig_col = mix(vec3(0.36, 0.24, 0.17), vec3(0.11, 0.14, 0.32), night_tint);

	float sun_a = rays + warmth * top_fade * dist_fade * (1.0 - night_tint);
	float dark_a = vig * 0.11 + night_tint * 0.24;
	vec3 rgb = mix(sun_col, vig_col, clamp(dark_a / max(0.001, sun_a + dark_a), 0.0, 1.0));
	float out_a = clamp(sun_a + dark_a, 0.0, 0.48);
	COLOR = vec4(rgb, out_a);
}
