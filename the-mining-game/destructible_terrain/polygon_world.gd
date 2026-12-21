# Adapted from Godot-Destructable-Terrain
# Source: https://github.com
#
# MIT License
#
# Copyright (c) 2021 Miles Turin
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
extends Node2D

const CHUNK_SIZE := 8
const SQUARE_SIZE := 16

@export var chunk_scene: PackedScene
@export var height := 64
@export var width := 64

var v_chunks: int = ceil(float(height) / float(CHUNK_SIZE))
var h_chunks: int = ceil(float(width) / float(CHUNK_SIZE))
var chunks := []
var altered_chunks := {}

@onready var chunks_node: Node = %Chunks


func _ready() -> void:
	#get_tree().debug_collisions_hint = true
	randomize()
	generate_world(_get_noise(randi()))

func _process(_delta: float) -> void:
	if(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		explosion(get_global_mouse_position(), 50.0, 1.0)


func _get_noise(noise_seed: int) -> Array:  #priv mark?
	var noise := FastNoiseLite.new()
	noise.seed = noise_seed
	var n_max := -0.5
	var n_avg := 0.0
	for i in range(height):
		for j in range(width):
			var n = abs(noise.get_noise_2d(j,i))
			n_avg += n
			if n > n_max:
				n_max = n
	n_avg /= height * width
	
	var data = []
	for i in range(v_chunks * CHUNK_SIZE + 1): #debug
		data.append([])
		for j in range(h_chunks * CHUNK_SIZE + 1):
			data[i].append(clamp(noise.get_noise_2d(j, i) / n_avg + 1.0, 0.0, 2.0) / 2.0)
	
	return data

func generate_world(terrain_data: Array) -> void:
	chunks.resize(v_chunks)
	for i in range(v_chunks):
		chunks[i] = []
		chunks[i].resize(h_chunks)
		for j in range(h_chunks):
			chunks[i][j] = chunk_scene.instantiate()
			chunks[i][j].set_size(CHUNK_SIZE, SQUARE_SIZE)
			chunks[i][j].position = Vector2(j, i) * CHUNK_SIZE * SQUARE_SIZE
			for k in range(CHUNK_SIZE + 1):
				for l in range(CHUNK_SIZE + 1):
					chunks[i][j].vertices[k][l] = terrain_data[i * CHUNK_SIZE + k][j * CHUNK_SIZE + l]
			chunks_node.add_child(chunks[i][j])
	for chunk in chunks_node.get_children():
		chunk.initalize_mesh()

func set_vertex(row: int, col: int, value: float, add: bool = false) -> void:
	if row < 0 or col < 0 or row > height or col > width:
		return
	
	@warning_ignore_start("integer_division")
	var chunk_row: int = (row - 1) / (CHUNK_SIZE)
	var chunk_col: int = (col - 1) / (CHUNK_SIZE)
	@warning_ignore_restore("integer_division")
	
	var vertex_row := (row - chunk_row * CHUNK_SIZE) % (CHUNK_SIZE + 1)
	var vertex_col := (col - chunk_col * CHUNK_SIZE) % (CHUNK_SIZE + 1)
	
	if add:
		value += chunks[chunk_row][chunk_col].vertices[vertex_row][vertex_col]
	
	value = clamp(value, 0.0, 1.0)
	
	var chunk = chunks[chunk_row][chunk_col]
	chunk.vertices[vertex_row][vertex_col] = value
	altered_chunks[chunk] = true
	
	var v_edge := vertex_row == CHUNK_SIZE
	var v_bound := chunk_row < v_chunks - 1
	var h_edge := vertex_col == CHUNK_SIZE
	var h_bound := chunk_col < h_chunks - 1
	if v_bound and v_edge:
		chunk = chunks[chunk_row + 1][chunk_col] 
		chunk.vertices[0][vertex_col] = value
		altered_chunks[chunk] = true
	if h_bound and h_edge:
		chunk = chunks[chunk_row][chunk_col + 1] 
		chunk.vertices[vertex_row][0] = value
		altered_chunks[chunk] = true
	if v_bound and v_edge and h_bound and h_edge:
		chunk = chunks[chunk_row + 1][chunk_col + 1]
		chunk.vertices[0][0] = value
		altered_chunks[chunk] = true

func update_chunks(): #unoptimized debug function
	for chunk in altered_chunks.keys():
		chunk.initalize_mesh()
	altered_chunks.clear()
	

func explosion(location: Vector2, radius: float, intensity: float) -> void:
	radius /= SQUARE_SIZE
	location /= SQUARE_SIZE
	var cell_radius = ceil(radius) + 1
	var current := location.round() - Vector2(cell_radius, cell_radius)
	for i in range(cell_radius * 2):
		for j in range(cell_radius * 2):
			@warning_ignore("narrowing_conversion")
			set_vertex(current.y + i, current.x + j, max(0.0, 1.0 - min(1.0, Vector2(current.x + j, current.y + i).distance_to(location) / radius)) * -intensity, true)
	update_chunks()
