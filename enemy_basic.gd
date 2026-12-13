extends CharacterBody2D

@export var health = 60
@export var speed = randi_range(50, 150)
@export var stop_distance = 50
@export var knockback_slowdown = 1500
var dead = false
var knockback_velocity = Vector2.ZERO
var random_hurt = 0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var escape_timer: Timer = $Escape_Timer
@onready var hurt_1_sfx: AudioStreamPlayer2D = $Hurt1_SFX
@onready var hurt_2_sfx: AudioStreamPlayer2D = $Hurt2_SFX


var player = null
var meter_node = null
var game_over = null

func _ready() -> void:
	meter_node = get_tree().get_first_node_in_group("Meter")
	player = get_tree().get_first_node_in_group("Player")
	game_over = get_tree().get_first_node_in_group("GameOver")
	health = health * meter_node.meter_bonus(0.5)
	

func _physics_process(delta: float) -> void:
	if knockback_velocity.length() > 0:
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_slowdown * delta)
		move_and_slide()
		return
		
	var to_player = player.global_position - global_position
	if escape_timer.is_stopped() and dead == false:
		if to_player.length() > stop_distance:
			velocity = to_player.normalized() * speed * meter_node.meter_bonus(0.3)
			animated_sprite_2d.play("walk")
		else:
			velocity = Vector2.ZERO
			if player and player.has_method("take_damage"):
				animated_sprite_2d.play("Attack")
				player.take_damage(10)
				escape_timer.start()
		
	if velocity.x < 0:
		animated_sprite_2d.flip_h = 0
	elif velocity.x > 0:
		animated_sprite_2d.flip_h = 1
		
	move_and_slide()

func deal_damage(dmg, knockback = 0.0, from_position = Vector2.ZERO):
	health -= dmg
	if health <= 0:
		meter_node.meter += 10
		game_over.kill_count += 1
		dead = true
		animated_sprite_2d.play("Dead")
		deal_knockback(knockback, from_position)
		await get_tree().create_timer(1).timeout
		var random_death = randi_range(1, 2)
		if random_death == 1:
			animated_sprite_2d.play("Death1")
		elif random_death == 2:
			animated_sprite_2d.play("Death2")
		return
	var random_hurt_sfx = randi_range(1, 2)
	if random_hurt_sfx == 1:
		hurt_1_sfx.play()
	else:
		hurt_2_sfx.play()
	var random_hurt = randi_range(1, 3)
	if random_hurt == 1:
		animated_sprite_2d.play("Hurt1")
	elif random_hurt == 2:
		animated_sprite_2d.play("Hurt2")
	else:
		animated_sprite_2d.play("Hurt3")
	deal_knockback(knockback, from_position)

func deal_knockback(knockback = 0.0, from_position = Vector2.ZERO):
	var direction = (global_position - from_position).normalized()
	knockback_velocity = direction * knockback


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation == "Death1" or animated_sprite_2d.animation == "Death2":
		await get_tree().create_timer(0.7).timeout
		queue_free()
