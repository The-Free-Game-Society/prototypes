extends Area2D
class_name DamageZone

@export var knockback_strength = 240.0

@onready var _shape = $CollisionShape2D


func _ready():
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	monitorable = false


func attack(attacker, amount, team):
	if _shape.disabled:
		return

	if amount <= 0:
		return

	var attack_zone = PhysicsShapeQueryParameters2D.new()
	attack_zone.shape = _shape.shape
	attack_zone.transform = _shape.global_transform
	attack_zone.collision_mask = DamageReceiverZone.COLLISION_LAYER
	attack_zone.collide_with_areas = true
	attack_zone.collide_with_bodies = false

	var space = get_world_2d().direct_space_state
	var hits = space.intersect_shape(attack_zone)

	for hit in hits:
		var receiver = hit["collider"]
		if not is_instance_valid(receiver):
			continue

		if not receiver is DamageReceiverZone:
			continue

		if receiver.get_parent() == attacker:
			continue

		if receiver.team == team:
			continue

		var push_direction = sign(receiver.global_position.x - attacker.global_position.x)
		var knockback = push_direction * max(knockback_strength, 0.0)

		receiver.damage_invoked(amount, knockback)
