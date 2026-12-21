shader_type canvas_item;

// Your terrain textures packed into a Texture2DArray (ordered by ID)
uniform sampler2DArray terrain_textures : source_color, filter_linear_mipmap, repeat_enable;

// 1-pixel-per-cell ImageTexture storing block IDs in the Red channel (0 to 255)
uniform sampler2D grid_map : filter_nearest, repeat_disable;

uniform vec2 grid_size = vec2(100.0, 100.0);
uniform float cell_pixel_size = 10.0;
uniform float texture_pixel_size = 128.0;

// Helper to fetch exact integer ID from the grid texture
int get_cell_id(ivec2 coord) {
	coord = clamp(coord, ivec2(0), ivec2(grid_size) - ivec2(1));
	// Convert normalized 0.0..1.0 float back to 0..255 integer ID
	float raw = texelFetch(grid_map, coord, 0).r;
	return int(round(raw * 255.0));
}

void fragment() {
	// 1. World position in pixels across the whole map
	vec2 map_pixel_pos = UV * grid_size * cell_pixel_size;
	
	// 2. Seamless world-space UVs for the 128x128 textures (so they don't repeat every 10px)
	vec2 world_uv = map_pixel_pos / texture_pixel_size;

	// 3. Find position in grid coordinates (offset by 0.5 so centers align with cell centers)
	vec2 grid_pos = (UV * grid_size) - 0.5;

	// 5. Get the 4 surrounding cell coordinates and fractional blend weights
	ivec2 cell_00 = ivec2(floor(grid_pos));
	vec2 f = fract(grid_pos);
	// Smoothstep makes transitions tighter and less "muddy" than pure linear blending
	f = smoothstep(0.15, 0.85, f);

	int id_00 = get_cell_id(cell_00);
	int id_10 = get_cell_id(cell_00 + ivec2(1, 0));
	int id_01 = get_cell_id(cell_00 + ivec2(0, 1));
	int id_11 = get_cell_id(cell_00 + ivec2(1, 1));

	// 6. Sample the Texture2DArray for each of the 4 corners using their ID as the layer
	vec4 col_00 = texture(terrain_textures, vec3(world_uv, float(id_00)));
	vec4 col_10 = texture(terrain_textures, vec3(world_uv, float(id_10)));
	vec4 col_01 = texture(terrain_textures, vec3(world_uv, float(id_01)));
	vec4 col_11 = texture(terrain_textures, vec3(world_uv, float(id_11)));

	// 7. Bilinearly blend the 4 samples
	vec4 top = mix(col_00, col_10, f.x);
	vec4 bottom = mix(col_01, col_11, f.x);
	COLOR = mix(top, bottom, f.y);
}
