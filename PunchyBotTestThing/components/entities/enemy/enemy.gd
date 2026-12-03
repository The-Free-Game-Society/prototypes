extends CharacterBody2D
class_name EnemyNPC

@export var move_speed = 145.0
@export var enemy_health = 100
@export var enemy_damage = 20

@export var target: Player

@export var attack_wait_delay = 0.3
@export var attack_distance = 48.0

@onready var damage_zone = $DamageZone
@onready var damage_receiver = $DamageRecieverZone
@onready var range_detection = $RangeDetection
@onready var damage_pos = abs(damage_zone.position.x)

var _attack_timer = 0.0


func _ready():
	damage_receiver.reset_health(enemy_health)
	damage_receiver.team = 1
	_attack_timer = max(attack_wait_delay, 0.0)


func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

	velocity.x = 0.0

	if not is_instance_valid(target):
		var player = get_tree().get_first_node_in_group("player")
		if player is Player:
			target = player
		else:
			target = null

	_follow_target(delta)

	damage_receiver.apply_knockback(self, delta)
	move_and_slide()


func _follow_target(delta):
	if not is_instance_valid(target):
		_attack_timer = max(attack_wait_delay, 0.0)
		return

	if target.is_queued_for_deletion():
		_attack_timer = max(attack_wait_delay, 0.0)
		return

	var distance_to_target = target.global_position.x - global_position.x
	var direction = sign(distance_to_target)

	if direction != 0:
		damage_zone.position.x = damage_pos * direction

	var can_attack = false

	if range_detection.overlaps_body(target):
		if abs(distance_to_target) <= attack_distance:
			can_attack = true

	if can_attack:
		_attack_timer = max(_attack_timer - delta, 0.0)

		if is_zero_approx(_attack_timer):
			damage_zone.attack(self, enemy_damage, damage_receiver.team)
			_attack_timer = max(attack_wait_delay, 0.0)
	else:
		velocity.x = direction * move_speed
		_attack_timer = max(attack_wait_delay, 0.0)


func get_current_health():
	return $DamageRecieverZone.health


func get_max_health():
	return enemy_health
