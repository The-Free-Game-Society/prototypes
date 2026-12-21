class_name World
extends Node2D

var grid_width: int
var grid_height: int

var terrain_grid: Dictionary

@onready var color_rect: Layer = $ColorRect


func init(size: int):
	grid_width = size
	grid_height = size
	
	color_rect.init(grid_width, grid_height)


func add_tile(cell: Vector2i, type: int):
	terrain_grid[cell] = type


func build():
	color_rect.build(terrain_grid)
