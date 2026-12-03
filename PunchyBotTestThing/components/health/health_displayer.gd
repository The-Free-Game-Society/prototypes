extends Node2D
class_name HealthDisplayer

@export var health_holder: CharacterBody2D

var active = false


func _ready():
	if health_holder:
		active = true


func _process(_delta):
	_update_health_visual()


#handles temp setup for health visuals
func _update_health_visual():
	if not health_holder:
		return

	if not health_holder.has_method("get_current_health"):
		return

	if not health_holder.has_method("get_max_health"):
		return

	var current_health = health_holder.get_current_health()
	var max_health = health_holder.get_max_health()

	$Label.text = "Health: " + str(current_health) + " " + str(max_health)
