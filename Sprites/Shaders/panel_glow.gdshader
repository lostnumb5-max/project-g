shader_type canvas_item;

// Brilho interno suave nas bordas do painel — sempre ativo, sem hover
uniform float glow_strength : hint_range(0.0, 1.0) = 0.35;
uniform vec4  glow_color : source_color = vec4(1.0, 0.92, 0.6, 1.0); // dourado suave

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	if (color.a < 0.01) {
		COLOR = color;
		return;
	}

	// Detecta pixels de borda: vizinhos com alpha menor = borda interna
	vec2 px = TEXTURE_PIXEL_SIZE * 1.5;
	float min_neighbor = 1.0;
	for (float dx = -1.0; dx <= 1.0; dx += 1.0) {
		for (float dy = -1.0; dy <= 1.0; dy += 1.0) {
			if (dx == 0.0 && dy == 0.0) { continue; }
			min_neighbor = min(min_neighbor,
				texture(TEXTURE, UV + vec2(dx, dy) * px).a);
		}
	}

	// edge > 0 nos pixels de borda interna → aplica tint dourado
	float edge = clamp((color.a - min_neighbor) * 4.0, 0.0, 1.0);
	COLOR = mix(color, vec4(glow_color.rgb, color.a), edge * glow_strength);
}
