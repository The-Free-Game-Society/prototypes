class_name Game
extends Node2D

@export var cave_noise: FastNoiseLite
@export var coal_noise: FastNoiseLite
@export var iron_noise: FastNoiseLite

#@onready var world: World = $World
#
#
#func _ready() -> void:
	#var size := 200
	#var spawn_radius := 20
	#for x in size:
		#for y in size:
			#var tile := Vector2i(x,y) - Vector2i.ONE * size / 2
			#if tile.length() < spawn_radius:
				#continue
			#if cave_noise.get_noise_2dv(tile) > 0.3:
				#continue
				#
			#var tile_type := 0
			#if iron_noise.get_noise_2dv(tile) > 0.4:
				#tile_type = 2
			#elif coal_noise.get_noise_2dv(tile) > 0.4:
				#tile_type = 1
			#world.add_tile(tile, tile_type)
			#
	#
