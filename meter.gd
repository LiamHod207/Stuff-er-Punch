extends Node2D

@export var meter: float = 0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var meter_area: Vector2 = animated_sprite_2d.position
@onready var full_sfx: AudioStreamPlayer2D = $Full_SFX

var final = false
var transitioning_to_final = false

func _process(delta: float) -> void:
	meter = clamp(meter - 0.1, 0, 120)
	
	if meter > 100 and final == false:
		final = true
		full_sfx.play()
		transitioning_to_final = true
		animated_sprite_2d.play("final-transition")
	elif meter <= 100 and final == true:
		final = false
		transitioning_to_final = true
		animated_sprite_2d.play_backwards("final-transition")
	if transitioning_to_final == false:
		if meter == 0:
			animated_sprite_2d.play("reach-0")
		elif meter > 0 and meter <= 10:
			animated_sprite_2d.play("reach-1")
		elif meter > 10 and meter <= 20:
			animated_sprite_2d.play("reach-2")
		elif meter > 20 and meter <= 30:
			animated_sprite_2d.play("reach-3")
		elif meter > 30 and meter <= 40:
			animated_sprite_2d.play("reach-4")
		elif meter > 40 and meter <= 50:
			animated_sprite_2d.play("reach-5")
		elif meter > 50 and meter <= 60:
			animated_sprite_2d.play("reach-6")
		elif meter > 60 and meter <= 70:
			animated_sprite_2d.play("reach-7")
		elif meter > 70 and meter <= 80:
			animated_sprite_2d.play("reach-8")
		elif meter > 80 and meter <= 90:
			animated_sprite_2d.play("reach-9")
		elif meter > 90 and meter <= 100:
			animated_sprite_2d.play("reach-10")
		elif meter > 100 and final == true:
			animated_sprite_2d.play("final")
	
	shake()

func meter_bonus(max_bonus: float) -> float:
	return 1.0 + (meter / 110) * max_bonus

func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation == "final-transition":
		transitioning_to_final = false

func shake() -> void:
	var strength = pow(meter / 110.0, 2) * 6
	var offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
	animated_sprite_2d.position = meter_area + offset

func pop() -> void:
	var tween = create_tween()
	tween.tween_property(animated_sprite_2d, "scale", Vector2(0.7, 0.7), 0.05)
	tween.tween_property(animated_sprite_2d, "scale", Vector2(0.6, 0.6), 0.1)
