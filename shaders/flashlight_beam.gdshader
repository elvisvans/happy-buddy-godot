shader_type canvas_item;

// Cozy Starry Night Magic Flashlight Shader for Toddlers (Ultra-light GPU, 60 FPS on WebGL/iPad!)
// Keeps room softly visible in warm twilight navy while carving a honey-gold circular beam under finger/cursor.

uniform vec2 beam_uv = vec2(0.5, 0.5);
uniform float radius_px = 170.0;
uniform vec2 rect_size = vec2(1024.0, 560.0);
uniform float darkness : hint_range(0.0, 0.95) = 0.85;
uniform float reveal_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec2 hint_uv = vec2(-2.0, -2.0);
uniform float hint_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 px_diff = (UV - beam_uv) * rect_size;
	float d = length(px_diff);

	// Soft feathered circular cutout: 0 inside beam -> 1 in cozy twilight night
	float hole = smoothstep(radius_px * 0.56, radius_px * 1.12, d);

	// Optional golden firefly hint glow around target toy after 2 gentle misses
	float hint_glow = 0.0;
	if (hint_strength > 0.01) {
		float hd = length((UV - hint_uv) * rect_size);
		float h_pulse = 0.78 + 0.22 * sin(TIME * 5.2);
		float h_norm = hd / (64.0 * h_pulse);
		hint_glow = exp(-(h_norm * h_norm)) * hint_strength;
		hole = min(hole, 1.0 - hint_glow * 0.72);
	}

	// Warm honey-gold flashlight halo ring right around the beam perimeter
	float rim_dist = (d - radius_px * 0.78) / max(12.0, radius_px * 0.28);
	float warm_rim = exp(-rim_dist * rim_dist) * 0.26 * (1.0 - reveal_flash);

	// Subtle cozy twilight storybook sky gradient (never harsh pitch-black!)
	vec3 night_col = mix(vec3(0.08, 0.11, 0.24), vec3(0.14, 0.15, 0.28), UV.y);

	// Tiny gentle twinkling golden wool firefly specks in the dark background (isotropic pixel space)
	vec2 star_px = UV * max(rect_size, vec2(1.0));
	float cell_size = 56.0;
	vec2 cell = floor(star_px / cell_size);
	float h = fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
	vec2 f = (fract(star_px / cell_size) - vec2(0.5)) * cell_size;
	float star_d = length(f);
	float twinkle = (0.45 + 0.55 * sin(TIME * (1.8 + h * 2.5) + h * 6.283)) * step(0.84, h);
	float star_dot = smoothstep(7.6, 1.6, star_d) * twinkle * hole * 0.55;

	vec3 glow_col = vec3(1.0, 0.90, 0.56);
	float night_a = hole * darkness * (1.0 - reveal_flash);
	float out_a = clamp(night_a + warm_rim + hint_glow * 0.35 * (1.0 - reveal_flash), 0.0, 0.94);

	float warm_mix = clamp((warm_rim + hint_glow * 0.5 + star_dot) / max(0.001, out_a), 0.0, 1.0);
	vec3 rgb = mix(night_col, glow_col, warm_mix);
	COLOR = vec4(rgb, out_a);
}
