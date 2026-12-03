extends Node2D


@export var game_time_limit = 80.0
@export var player_orbs = 30
@export var enemy_orbs = 30
@export var orbs_per_hit = 3
@export_range(0.0, 1.0) var depleted_drop_fraction = 0.6
@export var orb_min_speed = 220.0
@export var orb_max_speed = 600.0
@export_range(0.0, 180.0) var orb_spread_degrees = 85.0

const ORB_SCENE = preload("res://components/entities/orb/collect_orb.tscn")

var player_diamonds = 0
var enemy_diamonds = 0

var time_remaining = 80.0
var orb_generation_time = 1.0


func _ready():
	player_orbs = max(player_orbs, 0)
	enemy_orbs = max(enemy_orbs, 0)

	Eventbus.orb_collected.connect(_increase_score)
	Eventbus.orb_lost.connect(_decrease_score)
	Eventbus.character_hit.connect(_on_character_hit)

	_update_ui()
	_grant_orbs()


func _grant_orbs():
	while true:
		player_orbs += 3
		enemy_orbs += 3
		await get_tree().create_timer(orb_generation_time).timeout


func _process(delta):
	_update_ui()
	time_remaining -= delta
	$CanvasLayer/timer.text = "Time remaining: " + str(int(time_remaining))


func _update_ui():
	$CanvasLayer/PlayerVBox/PlayerHBox/Orbslbl.text = "ORBS: " + str(player_orbs)
	$CanvasLayer/EnemyVBox/EnemyHBox/Orbslbl.text = "ORBS: " + str(enemy_orbs)


func _increase_score(player_scored): #true = adds to player, false = adds to enemy
	if player_scored:
		player_orbs += 1
	else:
		enemy_orbs += 1


func _decrease_score(player_score): #true = removes from player, false = removes from enemy
	if player_score:
		player_orbs = max(player_orbs - 1, 0)
	else:
		enemy_orbs = max(enemy_orbs - 1, 0)


func _on_character_hit(player_hit, health_depleted, origin, knockback):
	var available = enemy_orbs

	if player_hit:
		available = player_orbs

	var drop_count = orbs_per_hit

	if health_depleted:
		var depleted_drop_count = int(ceil(available * depleted_drop_fraction))
		drop_count = max(drop_count, depleted_drop_count)

	drop_count = clamp(drop_count, 0, available)

	for i in range(drop_count):
		Eventbus.orb_lost.emit(player_hit)

	_spawn_orbs.call_deferred(drop_count, origin, knockback)


#creates orsb and gives them a random vel and speed on hits
func _spawn_orbs(amount, origin, knockback): #TODO:will isolate from game script later when we swap from phys
	for i in range(amount):
		var orb = ORB_SCENE.instantiate()
		add_child(orb)

		orb.global_position = origin + Vector2(randf_range(-5.0, 5.0), randf_range(-4.0, 4.0))
		orb.add_collision_exception_with($Player)
		orb.add_collision_exception_with($enemy)

		var angle = deg_to_rad(randf_range(-orb_spread_degrees, orb_spread_degrees))
		var speed = randf_range(orb_min_speed, orb_max_speed)

		orb.linear_velocity = Vector2.UP.rotated(angle) * speed
		orb.linear_velocity.x += knockback * 0.25
		orb.angular_velocity = randf_range(-18.0, 18.0)
