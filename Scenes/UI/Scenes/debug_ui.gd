extends Control

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_ui"):
		self.visible = !self.visible
	
	var fps = "FPS: %.0f" % Engine.get_frames_per_second()
	var frame_ms = "Frame Time: %.2f ms" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	var total_calls = "Draw Calls: %.0f" % Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME
	$BackgroundPanel/Label.text = fps + "\n" + frame_ms + "\n" + total_calls
