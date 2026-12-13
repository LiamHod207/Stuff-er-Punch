extends Label

var elapsed = 0
var run = true

func _process(delta: float) -> void:
	if run == true:
		elapsed += delta
		text = "TIME: %d" % elapsed

func stop() -> void:
	run = false
