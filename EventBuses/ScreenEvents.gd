extends Node

signal screen_requested(screen_scene: PackedScene)
signal pause_toggled(is_paused: bool, mouse_mode: Input.MouseMode)

enum Screen {
	SHOP,
	DECK,
	TERRARIUM,
	QUOTA,
	CUSTOMER_SELECT,
	RUN_INFO,
}

var screen_scenes := {
	Screen.SHOP: preload("uid://b4x5r54x0yddx"),
	Screen.DECK: preload("uid://dtqncf6ynnxln"),
	Screen.TERRARIUM: preload("uid://2tvle0b4ckdc"),
	Screen.QUOTA: preload("uid://cnqifj8hy44qk"),
	Screen.CUSTOMER_SELECT: preload("uid://10xhbpq8pg24"),
	Screen.RUN_INFO: preload("uid://o4fmqp7jh3el"),
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func request_screen(screen_id: Screen, info = null):
	screen_requested.emit(screen_scenes[screen_id], info)
