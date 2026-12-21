class_name Layer
extends ColorRect

@export var size_factor := 1.0

var grid_width: int
var grid_height: int

var grid_image: Image
var grid_texture: ImageTexture

var grid_data: Array = []

@onready var mat := material as ShaderMaterial


func init(_grid_width: int, _grid_height: int):
	grid_width = _grid_width
	grid_height = _grid_height
	grid_data.resize(grid_width * grid_height)
	grid_data.fill(0)
	mat.set_shader_parameter("grid_size", Vector2(grid_width, grid_height))
	mat.set_shader_parameter("cell_pixel_size", size_factor)


func build(cells: Dictionary) -> void:
	for cell in cells:
		grid_data[cell.y * grid_width + cell.x] = cells[cell] 

	size = Vector2(grid_width * size_factor, grid_height * size_factor)
	
	grid_image = Image.create(grid_width, grid_height, false, Image.FORMAT_R8)
	_sync_full_grid_to_shader()
	
	grid_texture = ImageTexture.create_from_image(grid_image)
	
	mat.set_shader_parameter("grid_map", grid_texture)
	mat.set_shader_parameter("grid_size", Vector2(grid_width, grid_height))


func _sync_full_grid_to_shader() -> void:
	for y in grid_height:
		for x in grid_width:
			var id: int = grid_data[y * grid_width + x]
			grid_image.set_pixel(x, y, Color8(id, 0, 0, 255))
	if grid_texture:
		grid_texture.update(grid_image)

# Call whenever a player mines a block at (x, y)
#func set_block(x: int, y: int, new_id: int) -> void:
	#grid_data[y][x] = new_id
	#grid_image.set_pixel(x, y, Color8(new_id, 0, 0, 255))
	#grid_texture.update(grid_image) # Fast GPU upload
