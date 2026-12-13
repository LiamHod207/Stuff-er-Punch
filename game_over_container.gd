extends VBoxContainer

@onready var title_display: Label = $Title_Display
@onready var final_time_display: Label = $Final_Time_Display
@onready var murder_count_display: Label = $Murder_Count_Display
@onready var restart_text_label: Label = $Restart_Text_Label
@onready var game_over_sfx: AudioStreamPlayer2D = $GameOver_SFX

var final_timer = null
var restart = false
var enemy = null
var kill_count = 0

func _ready() -> void:
	final_timer = get_tree().get_first_node_in_group("Timer")
	enemy = get_tree().get_first_node_in_group("Enemy")
	visible = false
	for label in [title_display, final_time_display, murder_count_display, restart_text_label]:
		label.modulate.a = 0.0

func _process(_delta: float) -> void:
	if restart == true and Input.is_action_just_pressed("punch_move"):
		restart = false
		get_tree().paused = false
		get_tree().reload_current_scene()

func show_game_over() -> void:
	game_over_sfx.play()
	visible = true
	final_time_display.text = "YOUR TIME: %d" % final_timer.elapsed
	murder_count_display.text = "RABBITS KILLED: %d" % kill_count

	await get_tree().create_timer(1.0).timeout
	title_display.modulate.a = 1.0
	await get_tree().create_timer(0.8).timeout
	final_time_display.modulate.a = 1.0
	await get_tree().create_timer(0.8).timeout
	murder_count_display.modulate.a = 1.0
	await get_tree().create_timer(0.8).timeout
	restart_text_label.modulate.a = 1.0
	restart = true
