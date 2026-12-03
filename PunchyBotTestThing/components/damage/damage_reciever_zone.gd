extends Area2D
class_name DamageReceiverZone

@export var knockback_decay = 1000.0

@onready var _body = get_parent()
@onready var _normal_color = _body.modulate

const COLLISION_LAYER = 2

var health = 100
var team = 0
var max_health = 100
var flashing_tween = null
var knockback_vel = 0.0


func _ready():
	collision_layer = COLLISION_LAYER
	collision_mask = 0
	monitoring = false


func reset_health(value):
	max_health = max(value, 1)
	health = max_health


func apply_knockback(body, delta):
	body.velocity.x += knockback_vel
	var slowdown = max(knockback_decay, 1.0) * delta
	knockback_vel = move_toward(knockback_vel, 0.0, slowdown)


func damage_invoked(amount = 20, knockback = 0.0):
	if amount <= 0:
		return

	health = max(health - amount, 0)
	var health_depleted = health == 0

	if health_depleted:
		health = max_health

	var drop_pos = $CollisionShape2D.global_position
	Eventbus.character_hit.emit(team == 0, health_depleted, drop_pos, knockback)
	knockback_vel = knockback

	if flashing_tween != null:
		if flashing_tween.is_valid():
			flashing_tween.kill()

	_body.modulate = Color(1.0, 0.25, 0.25, _normal_color.a)
	flashing_tween = create_tween()
	flashing_tween.tween_property(_body, "modulate", _normal_color, 0.12)
