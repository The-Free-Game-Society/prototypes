class_name Game
extends Node2D

@export var size := 200

@export var cave_noise: FastNoiseLite
@export var gravel_noise: FastNoiseLite

@export_category("unused")
@export var dirt_noise: FastNoiseLite
@export var coal_noise: FastNoiseLite
@export var iron_noise: FastNoiseLite

@onready var world: World = $World


func _ready() -> void:
	world.init(size)
	var spawn_radius := 0
	for x in size:
		for y in size:
			var tile := Vector2i(x,y)
			if tile.length() < spawn_radius or cave_noise.get_noise_2dv(tile) > 0.3:
				world.add_tile(tile, 0)
				continue
				
			var tile_type := 0
			#if dirt_noise.get_noise_2dv(tile) > 0.4:
			tile_type = 2
			if gravel_noise.get_noise_2dv(tile) > 0.4:
				tile_type = 1
			world.add_tile(tile, tile_type)
			
	world.build()
