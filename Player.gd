extends CharacterBody2D

var speed = 300
var is_attacking = false
var punches = 0
var invincible = false
var dead = false

@export var punch_cooldown: float = 0.1
@export var punch_wait: float = 0.1
@export var health = 100

var ultra_timer = 0

@onready var fight_zone: Area2D = $Fight_Zone
@onready var other_fight_zone: Area2D = $Other_Fight_Zone
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var cooldown_timer: Timer = $Cooldown_Timer
@onready var punch_timer: Timer = $Punch_Timer
@onready var next_punch_timer: Timer = $NextPunch_Timer
@onready var invinc_timer: Timer = $Invinc_Timer
@onready var punch_sfx: AudioStreamPlayer2D = $Punch_SFX
@onready var hurt_sfx: AudioStreamPlayer2D = $Hurt_SFX
@onready var slap_sfx: AudioStreamPlayer2D = $Slap_SFX

var meter_node = null
var fade_rect = null
var game_timer = null
var game_over_screen = null

func _ready() -> void:
	meter_node = get_tree().get_first_node_in_group("Meter")
	fade_rect = get_tree().get_first_node_in_group("Fade")
	game_timer = get_tree().get_first_node_in_group("Timer")
	game_over_screen = get_tree().get_first_node_in_group("GameOver")
	cooldown_timer.wait_time = punch_cooldown
	punch_wait = punch_cooldown + 1
	next_punch_timer.wait_time = punch_wait

func _physics_process(delta: float) -> void:
	if dead == false:
		var input_direction = Input.get_vector("left_move", "right_move", "up_move", "down_move")
		if input_direction.x > 0:
			fight_zone.position.x = 81
			other_fight_zone.position.x = 93
			animated_sprite_2d.flip_h = 1
		elif input_direction.x < 0:
			fight_zone.position.x = -81
			other_fight_zone.position.x = -93
			animated_sprite_2d.flip_h = 0
		
		if is_attacking == false:
			velocity = input_direction * speed * meter_node.meter_bonus(0.5)
		else:
			velocity = Vector2(0, 0)
		
		if is_attacking == false:
			if velocity.length() > 0:
				animated_sprite_2d.play("Walk")
			else:
				animated_sprite_2d.play("Idle")
		
		if Input.is_action_just_pressed("punch_move"):
			if next_punch_timer.is_stopped():
				punches = 0
			if cooldown_timer.is_stopped():
				if is_attacking == false:
					start_punch()
					cooldown_timer.start()
		
		if invincible == true:
			modulate.a = 1.0
			var tween := create_tween()
			tween.tween_property(self, "modulate:a", 0.5, 0.1)
			tween.tween_property(self, "modulate:a", 1.0, 0.1)
		else:
			modulate.a = 1.0

		move_and_slide()
		
		if meter_node.meter > 100:
			ultra_timer -= delta
			if ultra_timer <= 0:
				ultra_mode()
				ultra_timer = 0.05
		else:
			ultra_timer = 0
	
func ultra_mode():
	var after = Sprite2D.new()
	after.texture = animated_sprite_2d.sprite_frames.get_frame_texture(animated_sprite_2d.animation, animated_sprite_2d.frame)
	after.flip_h = animated_sprite_2d.flip_h
	after.modulate = Color(1, 0.4, 0.4, 0.6)
	after.z_index = z_index - 1
	get_parent().add_child(after)
	after.global_position = animated_sprite_2d.global_position
	after.scale = animated_sprite_2d.global_scale
	
	var fade = create_tween()
	fade.tween_property(after, "modulate:a", 0.0, 0.3)
	fade.tween_callback(after.queue_free)

func start_punch():
	is_attacking = true
	if punches <= 1:
		animated_sprite_2d.play("Attack")
		punch_sfx.play()
		await get_tree().create_timer(0.1).timeout
		for body in fight_zone.get_overlapping_bodies():
			if body.is_in_group("Enemy"):
				if body.has_method("deal_damage"):
					body.deal_damage(10 * meter_node.meter_bonus(1), 400, global_position)
					meter_node.pop()
					meter_node.meter += 10
		punches += 1
		next_punch_timer.start()
	else:
		animated_sprite_2d.play("Big_Attack")
		await get_tree().create_timer(0.3).timeout
		slap_sfx.play()
		for body in other_fight_zone.get_overlapping_bodies():
			if body.is_in_group("Enemy"):
				if body.has_method("deal_damage"):
					body.deal_damage(20 * meter_node.meter_bonus(1), 800, global_position)
					meter_node.pop()
					meter_node.meter += 20
		punches = 0

func _on_animated_sprite_2d_animation_finished():
	if animated_sprite_2d.animation == "Attack" or animated_sprite_2d.animation == "Big_Attack":
		is_attacking = false
		
func take_damage(dmg):
	if invincible == false and dead == false:
		health -= dmg
		hurt_sfx.play()
		if health <= 0:
			game_over()
		else:
			invincible = true
			invinc_timer.start()

func _on_invinc_timer_timeout() -> void:
	invincible = false

func game_over():
	dead = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	z_index = 10
	modulate.a = 1
	animated_sprite_2d.play("Death")
	game_timer.stop()
	
	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 0.6, 1)

	game_over_screen.show_game_over()
