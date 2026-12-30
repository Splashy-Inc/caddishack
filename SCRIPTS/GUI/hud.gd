extends CanvasLayer

class_name HUD

signal play_pressed
signal restart_pressed
signal main_menu_pressed

var run_info_screen_scene := preload("uid://o4fmqp7jh3el")
var win_screen_scene := preload("uid://v65h1k4msxhb")
var loss_screen_scene := preload("uid://temjlvcxcb3r")

@onready var menu_screens: Control = $MenuScreens
@onready var menu_back_ground: ColorRect = $MenuScreens/MenuBackGround
@onready var main_menu: Control = $MenuScreens/MainMenu
@onready var controls_screen: Control = $MenuScreens/ControlsScreen
@onready var win_screen: Control = $MenuScreens/WinScreen
@onready var loss_screen: Control = $MenuScreens/LossScreen
@onready var pause_menu: Control = $MenuScreens/PauseMenu
@onready var run_info_screen: RunInfoScreen = $MenuScreens/RunInfoScreen

enum Menus {
	NONE,
	MAIN,
	CONTROLS,
	WIN,
	LOSS,
	PAUSE,
	RUN_INFO,
}

var cur_menu := Menus.NONE
var prev_menu := Menus.NONE

func _ready():
	HUDEvents.hide_menus_requested.connect(hide_menus)
	HUDEvents.main_menu_requested.connect(show_main_menu)
	HUDEvents.pause_menu_requested.connect(show_pause_menu)
	HUDEvents.how_to_requested.connect(_show_controls)
	HUDEvents.run_info_requested.connect(_show_run_info)
	HUDEvents.win_screen_requested.connect(show_win_screen)
	HUDEvents.loss_screen_requested.connect(show_loss_screen)
	HUDEvents.resume_pressed.connect(hide_menus)
	HUDEvents.back_pressed.connect(_go_back_screen)

func _process(delta):
	pass

func hide_menus():
	hide_menu_screens()

func _clear_menu():
	if is_instance_valid(run_info_screen):
		run_info_screen.queue_free()
	if is_instance_valid(win_screen):
		win_screen.queue_free()
	if is_instance_valid(loss_screen):
		loss_screen.queue_free()
	for child in menu_screens.get_children():
		if child != menu_back_ground:
			child.hide()

func show_menu_screens():
	menu_screens.show()
	ScreenEvents.pause_toggled.emit(true, Input.MOUSE_MODE_VISIBLE)

func hide_menu_screens():
	cur_menu = Menus.NONE
	_clear_menu()
	menu_screens.hide()
	ScreenEvents.pause_toggled.emit(false, Input.MOUSE_MODE_VISIBLE)

func _on_controls_screen_exited():
	_go_back_screen()

func _go_back_screen():
	match prev_menu:
		Menus.PAUSE:
			show_pause_menu()
		Menus.NONE:
			if cur_menu == Menus.RUN_INFO:
				hide_menus()
			else:
				play_pressed.emit()
		_:
			show_main_menu()

func _show_controls():
	prev_menu = cur_menu
	cur_menu = Menus.CONTROLS
	_clear_menu()
	show_menu_screens()
	controls_screen.show()

func _show_run_info():
	prev_menu = cur_menu
	cur_menu = Menus.RUN_INFO
	_clear_menu()
	if not is_instance_valid(run_info_screen):
		run_info_screen = run_info_screen_scene.instantiate()
		menu_screens.add_child(run_info_screen)
	show_menu_screens()
	run_info_screen.show()

func show_main_menu():
	AudioServer.set_bus_effect_enabled(1, 0, false)
	cur_menu = Menus.MAIN
	_clear_menu()
	show_menu_screens()
	main_menu.show()

func show_pause_menu():
	cur_menu = Menus.PAUSE
	_clear_menu()
	show_menu_screens()
	pause_menu.show()

func show_win_screen():
	prev_menu = cur_menu
	cur_menu = Menus.WIN
	_clear_menu()
	if not is_instance_valid(win_screen):
		win_screen = win_screen_scene.instantiate()
		menu_screens.add_child(win_screen)
	show_menu_screens()
	win_screen.show()

func show_loss_screen():
	prev_menu = cur_menu
	cur_menu = Menus.LOSS
	_clear_menu()
	if not is_instance_valid(loss_screen):
		loss_screen = loss_screen_scene.instantiate()
		menu_screens.add_child(loss_screen)
	show_menu_screens()
	loss_screen.show()
