extends Button

var max_toggled : bool = false

func _on_pressed() -> void:
	if max_toggled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		max_toggled = false
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		max_toggled = true
