class_name Vehicle
extends RigidBody2D

@export var acceleration := 100.0
@export var turn_speed := 1.0


func _physics_process(_delta: float) -> void:
	var throttle_input := Input.get_axis("ui_down", "ui_up")
	var turn_input := Input.get_axis("ui_left", "ui_right")
	
	apply_central_force(global_transform.x * throttle_input * acceleration)
	angular_velocity= turn_input * turn_speed
	
	
