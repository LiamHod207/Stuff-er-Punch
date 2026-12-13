extends Control

@onready var title_label: Label = $Title_Container/Title_Label
@onready var play_text: Label = $Title_Container/Play_Text
@onready var intro_sprite: AnimatedSprite2D = $Intro_Sprite
@onready var start_sfx: AudioStreamPlayer2D = $Start_SFX

var fade = null
var starting = false
var base_scale: Vector2

func _ready() -> void:
	fade = get_tree().get_first_node_in_group("Fade")
	if Engine.has_meta("title_shown"):
		queue_free()
	else:
		get_tree().paused = true
		fade.modulate.a = 0.6
		base_scale = intro_sprite.scale
		intro_sprite.visible = false
		starting = true

func _process(delta: float) -> void:
	if starting == true and Input.is_action_just_pressed("punch_move"):
		starting = false
		var tween = create_tween()
		tween.tween_property(title_label, "modulate:a", 0.0, 0.4)
		tween.tween_property(play_text, "modulate:a", 0.0, 0.4)
		tween.tween_property(fade, "modulate:a", 0.0, 1)
		await tween.finished

		intro_sprite.visible = true
		intro_sprite.play("Ready...")
		await get_tree().create_timer(1).timeout

		intro_sprite.play("GO!")
		start_sfx.play()
		var pop = create_tween()
		pop.tween_property(intro_sprite, "scale", base_scale * 1.2, 0.05)
		pop.tween_property(intro_sprite, "scale", base_scale, 0.1)
		await get_tree().create_timer(0.5).timeout

		intro_sprite.visible = false
		
		Engine.set_meta("title_shown", true)
		get_tree().paused = false
		queue_free()
