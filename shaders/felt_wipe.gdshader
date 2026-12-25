shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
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
	vec2 aspect_uv = (UV - vec2(0.5)) * vec2(1.333, 1.0);
	float dist = length(aspect_uv);
	float ang = atan(aspect_uv.y, aspect_uv.x);
	// Scalloped playful cloud-petal iris radius
	float scallop = 0.028 * sin(ang * 12.0 + progress * 3.0);
	float radius = (1.0 - progress) * 0.95 + scallop;

	float mask = smoothstep(radius - 0.015, radius + 0.015, dist);
	if (mask < 0.01) {
		discard;
	}

	// Cozy stitched felt ring right along the opening border
	float ring = smoothstep(0.045, 0.025, abs(dist - (radius + 0.03)));
	float dash = step(0.45, fract(ang * 14.0 / 6.28318));
	float grain = (hash21(floor(FRAGCOORD.xy * 0.7)) - 0.5) * 0.05;

	vec3 col = curtain_color.rgb + vec3(grain);
	col = mix(col, stitch_color.rgb, ring * dash * 0.85);
	COLOR = vec4(col, mask);
}
