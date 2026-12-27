shader_type canvas_item;

// Living Wool-Felt Diorama Depth & Sunlight Shader
// Adds gentle dappled sunlight breathing, aerial depth warmth, and cozy shadowbox framing
// while preserving the handcrafted needle-felt photography texture.

uniform float dapple_strength : hint_range(0.0, 0.25) = 0.075;
uniform float warmth_boost : hint_range(0.0, 0.2) = 0.055;
uniform float vignette_strength : hint_range(0.0, 0.35) = 0.11;
uniform float night_tint : hint_range(0.0, 1.0) = 0.0;
uniform vec2 light_origin = vec2(0.78, 0.14);

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 col = tex.rgb;

	// 1. Living dappled sunlight drift (soft clouds/leaves breathing across the craft stage)
	float t = TIME * 0.32;
	float wave_a = sin(UV.x * 5.2 + UV.y * 3.1 - t) * 0.5 + 0.5;
	float wave_b = sin(UV.x * 8.4 - UV.y * 4.6 + t * 0.72 + 1.4) * 0.5 + 0.5;
	float dapple = smoothstep(0.28, 0.88, wave_a * 0.6 + wave_b * 0.4);
	float dist_light = length((UV - light_origin) * vec2(0.95, 1.15));
	float sun_reach = clamp(1.15 - dist_light * 0.85, 0.0, 1.0);
	float sun_lift = dapple * sun_reach * dapple_strength * (1.0 - night_tint * 0.85);
	col += vec3(1.0, 0.94, 0.78) * sun_lift;

	// 2. Soft aerial depth & warm foreground floor bounce (top airy, bottom cozy honey warmth)
	float sky_air = clamp(1.0 - UV.y * 1.45, 0.0, 1.0) * (warmth_boost * 0.45) * (1.0 - night_tint);
	float floor_bounce = smoothstep(0.58, 0.98, UV.y) * (warmth_boost * 0.55) * (1.0 - night_tint * 0.7);
	col += vec3(0.98, 0.96, 0.88) * sky_air;
	col += vec3(0.95, 0.78, 0.55) * floor_bounce;

	// 3. Soft miniature-shadowbox depth vignette in warm cocoa (never muddy black)
	vec2 centered = UV - vec2(0.5, 0.52);
	float vig = smoothstep(0.46, 0.96, length(centered * vec2(0.96, 1.04)));
	vec3 vig_col = mix(vec3(0.42, 0.28, 0.19), vec3(0.14, 0.16, 0.34), night_tint);
	col = mix(col, col * (0.82 + vig_col * 0.35), vig * vignette_strength);

	// 4. Gentle lullaby twilight warmth when sleepy
	if (night_tint > 0.005) {
		col = mix(col, col * vec3(0.66, 0.70, 0.92), night_tint * 0.55);
	}

	COLOR = vec4(clamp(col, 0.0, 1.0), tex.a) * v_modulate;
}
