extends Node

@export var enemy: PackedScene
@export var spawn_rate: float = 15
@export var max_enemies: int = 15
@export var wait_randomness: float = 0.2
@export var arena = Rect2(0, 0, 1150, 645)
@export var spawn_margin: float = 60
@export var min_player_distance: float = 200

@export var enemy_container: Node

@onready var enemy_spawn_break: Timer = $Enemy_spawn_break

var player = null
var meter_node = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	meter_node = get_tree().get_first_node_in_group("Meter")
	if enemy_container == null:
		enemy_container = get_parent()
	update_timer()

func update_timer():
	if spawn_rate == 0:
		enemy_spawn_break.stop()
	else:
		hold_timer()
		
func hold_timer():
	var wait = 3 / meter_node.meter_bonus(2)
	enemy_spawn_break.start(wait)

func _on_enemy_spawn_break_timeout() -> void:
	if spawn_rate == 0:
		return
		
	var current_enemies = get_tree().get_nodes_in_group("Enemy").size()
	var new_max = roundi(max_enemies * meter_node.meter_bonus(2))
	if current_enemies < new_max:
		spawn_enemy()
	
	hold_timer()

func spawn_enemy():
	var spawned_enemy = enemy.instantiate()
	enemy_container.add_child(spawned_enemy)
	spawned_enemy.global_position = spawn_location()

func spawn_location() -> Vector2:
	var position = Vector2.ZERO
	for i in 10:
		position = random_edge()
		if position.distance_to(player.global_position) >= min_player_distance:
			return position
	return position

func random_edge():
	var area = arena.grow(spawn_margin)
	var edge = randi_range(1, 4)
	if edge == 1:
		return Vector2(randf_range(area.position.x, area.end.x), area.position.y)
	elif edge == 2:
		return Vector2(randf_range(area.position.x, area.end.x), area.end.y)
	elif edge == 3:
		return Vector2(area.position.x, randf_range(area.position.y, area.end.y))
	else:
		return Vector2(area.end.x, randf_range(area.position.y, area.end.y))
