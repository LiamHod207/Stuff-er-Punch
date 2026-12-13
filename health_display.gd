extends Label

var player = null

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")

func _process(_delta: float) -> void:
	text = "HP: %d" % max(player.health, 0)
