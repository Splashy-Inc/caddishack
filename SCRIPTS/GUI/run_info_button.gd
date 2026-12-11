extends UIButton

func _on_pressed() -> void:
	ScreenEvents.request_screen(ScreenEvents.Screen.RUN_INFO)
