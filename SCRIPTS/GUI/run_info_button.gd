extends UIButton

func _on_pressed() -> void:
	HUDEvents.run_info_requested.emit()
