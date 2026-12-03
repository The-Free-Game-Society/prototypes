class_name Player
extends CharacterBody2D

@export var move_speed = 198.0
@export var jump_height = 64.0
@export var max_health = 100
@export var punch_damage = 20
@export var punch_cooldown = 0.25
@export var dash_speed = 480.0
@export var dash_duration = 0.14
@export var dash_cooldown = 0.6

@onready var damage_zone = $DamageZone
@onready var damage_receiver = $DamageRecieverZone
@onready var damage_pos = abs(damage_zone.position.x)

var has_attacked = false
var attack_timer = 0.0
var dash_timer = 0.0
var dash_cooldown_timer = 0.0
var dash_direction = 1.0


func _ready():
	add_to_group("player")
	damage_receiver.reset_health(max_health)
	damage_receiver.team = 0


func _unhandled_input(event):
	if event.is_echo():
		return

	if event.is_action_pressed("punch"):
		has_attacked = true


func _physics_process(delta):
	attack_timer = max(attack_timer - delta, 0.0)
	dash_cooldown_timer = max(dash_cooldown_timer - delta, 0.0)

	var direction = Input.get_axis("left", "right")

	_update_facing(direction)
	_try_dash(direction)

	if dash_timer > 0.0:
		velocity.x = dash_direction * dash_speed
		dash_timer = max(dash_timer - delta, 0.0)
	else:
		velocity.x = direction * move_speed

	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("jump"):
		var gravity_strength = get_gravity().length()
		var height = max(jump_height, 0.0)
		velocity.y = -sqrt(2.0 * gravity_strength * height)

	damage_receiver.apply_knockback(self, delta)
	move_and_slide()

	if has_attacked:
		if is_zero_approx(attack_timer):
			damage_zone.attack(self, punch_damage, damage_receiver.team)
			attack_timer = max(punch_cooldown, 0.0)

	has_attacked = false

#flips the damage direction based on movement
func _update_facing(direction):
	if not is_zero_approx(dash_timer):
		return

	if is_zero_approx(direction):
		return

	if Input.is_action_pressed("lock direction"):
		return

	damage_zone.position.x = damage_pos * sign(direction)


func _try_dash(direction):
	if not Input.is_action_just_pressed("dash"):
		return

	if not is_zero_approx(dash_timer):
		return

	if not is_zero_approx(dash_cooldown_timer):
		return

	if not is_zero_approx(direction):
		dash_direction = sign(direction)
	else:
		if damage_zone.position.x < 0.0:
			dash_direction = -1.0
		else:
			dash_direction = 1.0

	dash_timer = max(dash_duration, 0.0)
	dash_cooldown_timer = max(dash_cooldown, 0.0)


func get_current_health():
	return $DamageRecieverZone.health


func get_max_health():
	return max_health
