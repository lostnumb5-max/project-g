shader_type canvas_item;

uniform float hover        = 0.0; // 1.0 = hovering, 0.0 = normal
uniform float outline_px   : hint_range(1.0, 6.0) = 2.0;
uniform vec4  outline_color: source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	vec4 color = texture(TEXTURE, UV);

	if (hover < 0.5) {
		COLOR = color;
		return;
	}

	// Sample 8 neighbours to find the silhouette edge
	vec2 step = TEXTURE_PIXEL_SIZE * outline_px;
	float neighbour_alpha = 0.0;
	for (float dx = -1.0; dx <= 1.0; dx += 1.0) {
		for (float dy = -1.0; dy <= 1.0; dy += 1.0) {
			if (dx == 0.0 && dy == 0.0) { continue; }
			neighbour_alpha = max(neighbour_alpha,
				texture(TEXTURE, UV + vec2(dx, dy) * step).a);
		}
	}

	// Current pixel is transparent but a neighbour is opaque → draw outline
	if (color.a < 0.05 && neighbour_alpha > 0.05) {
		COLOR = outline_color;
	} else {
		COLOR = color;
	}
}
