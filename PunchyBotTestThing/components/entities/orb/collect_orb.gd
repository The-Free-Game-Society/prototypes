extends RigidBody2D
class_name CollectableOrb

@export var wait_delay = 0.7
@export var despawn_enabled = true
@export var lifetime = 18.0
@export var stop_speed = 25.0
@export var stop_delay = 0.3

@onready var _pickup_area = $PickupArea

var can_pickup = false
var current_lifetime = 0.0
var stopped_timer = 0.0
var stopped = false


func _ready():
	add_to_group("dropped_orbs")


func _physics_process(delta):
	current_lifetime += delta

	if despawn_enabled:
		if current_lifetime >= lifetime:
			queue_free()
			return

	can_pickup = current_lifetime >= wait_delay

	if can_pickup:
		for area in _pickup_area.get_overlapping_areas():
			_on_pickup_area_area_entered(area)
			if is_queued_for_deletion():
				return

	modulate.a = 1.0

	if despawn_enabled:
		if current_lifetime > lifetime - 2.0:
			var blink_step = int(current_lifetime * 12.0)
			if blink_step % 2 == 0:
				modulate.a = 0.3


func _apply_force(state):
	if stopped:
		return

	var is_resting = false

	if state.get_contact_count() > 0:
		if state.linear_velocity.length() <= stop_speed:
			is_resting = true

	if is_resting:
		stopped_timer += state.step
	else:
		stopped_timer = 0.0

	if stopped_timer >= max(stop_delay, 0.01):
		stopped = true
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
		set_deferred("freeze", true)


func _on_pickup_area_area_entered(area):
	if not can_pickup:
		return

	if is_queued_for_deletion():
		return

	if not is_instance_valid(area):
		return

	if not area is DamageReceiverZone:
		return

	can_pickup = false
	Eventbus.orb_collected.emit(area.team == 0)
	queue_free()
