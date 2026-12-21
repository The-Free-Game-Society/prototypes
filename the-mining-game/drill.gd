extends Node2D

@onready var shape_cast: ShapeCast2D = $ShapeCast2D



func _on_timer_timeout() -> void:
	var remove_list: Array[Node]

	var query := PhysicsShapeQueryParameters2D.new()
	query.transform = shape_cast.global_transform
	query.collision_mask = shape_cast.collision_mask
	query.shape = shape_cast.shape
	
	var result := get_world_2d().direct_space_state.intersect_shape(query)

	for item in result:
		var collider: StaticBody2D = item.collider
		#var shape_idx: int = item.shape
		#remove_list.append(collider.get_child(shape_idx))
		remove_list.append(collider)

	var game: Game = get_tree().current_scene
	
	while not remove_list.is_empty():
		game.world.delete_tile_via_object(remove_list.pop_front())
