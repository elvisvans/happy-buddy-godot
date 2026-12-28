shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 iris_center = vec2(0.5, 0.5);
uniform vec2 aspect_scale = vec2(1.333, 1.0);
uniform vec4 curtain_color : source_color = vec4(0.99, 0.95, 0.88, 1.0);
uniform vec4 stitch_color : source_color = vec4(0.95, 0.71, 0.55, 1.0);

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.12);
	return fract(p.x * p.y);
}

void fragment() {
	if (progress <= 0.001) {
		discard;
	}
	vec2 delta = (UV - iris_center) * aspect_scale;
	float dist = length(delta);
	float ang = atan(delta.y, delta.x);
	// Smooth scallop fades cleanly to 0 when fully open or closed (zero pinhole leak!)
	float mid_env = sin(clamp(progress, 0.0, 1.0) * 3.14159265);
	float scallop = 0.024 * mid_env * sin(ang * 12.0 + progress * 2.5);
	float max_r = length(aspect_scale) * 0.98;
	float radius = max(0.0, (1.0 - smoothstep(0.0, 0.96, progress)) * max_r + scallop);

	float mask = smoothstep(radius - 0.018, radius + 0.018, dist);
	if (progress >= 0.96) {
		mask = 1.0;
	}
	if (mask < 0.01) {
		discard;
	}

	// Cozy stitched felt ring right along the opening border
	float ring = smoothstep(0.045, 0.022, abs(dist - (radius + 0.028))) * mid_env;
	float dash = step(0.45, fract(ang * 14.0 / 6.2831853));
	float grain = (hash21(floor(FRAGCOORD.xy * 0.7)) - 0.5) * 0.04;

	vec3 col = curtain_color.rgb + vec3(grain);
	col = mix(col, stitch_color.rgb, ring * dash * 0.85);
	COLOR = vec4(col, mask);
}
