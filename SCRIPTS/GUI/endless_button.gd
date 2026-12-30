extends UIButton

func _on_pressed() -> void:
	HUDEvents.endless_pressed.emit()
