shader_type canvas_item;

uniform sampler2D mask_texture : filter_nearest;
uniform bool invert_mask = false;

void fragment() {
    vec4 tile_color = texture(TEXTURE, UV);
    float mask_alpha = texture(mask_texture, UV).a;

    if (invert_mask) {
        mask_alpha = 1.0 - mask_alpha;
    }

    COLOR = vec4(tile_color.rgb, tile_color.a * mask_alpha);
}
