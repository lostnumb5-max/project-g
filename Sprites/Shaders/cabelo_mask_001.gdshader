shader_type canvas_item;

uniform sampler2D mask_texture : source_color;
uniform bool use_mask = false;

void fragment() {
    // Pega a cor original da textura do cabelo
    vec4 tex_color = texture(TEXTURE, UV);
    
    // MULTIPLICAÇÃO CRUCIAL:
    // tex_color (pixels da imagem) * COLOR (valor do modulate vindo do script)
    vec4 final_color = tex_color * COLOR;
    
    if (use_mask) {
        vec4 mask_data = texture(mask_texture, UV);
        // Aplica a transparência da máscara ao resultado final
        final_color.a *= mask_data.a;
    }
    
    COLOR = final_color;
}