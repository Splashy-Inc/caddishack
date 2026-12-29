extends Node

class_name ScreenManager

var cur_screen_scene: PackedScene

@onready var hud: HUD = $HUD

var screen: Node

# Called when the node enters the scene tree for the first time.
func _ready():
	HUDEvents.main_menu_requested.connect(_on_screen_requested)
	HUDEvents.main_menu_requested.emit()
	ScreenEvents.screen_requested.connect(_on_screen_requested)
	RunEvents.round_max_reached.connect(_on_round_max_reached)
	HUDEvents.restart_pressed.connect(_on_restart_pressed)
	HUDEvents.endless_pressed.connect(_on_endless_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_screen_requested(screen_scene: PackedScene = null, info = null):
	if screen:
		screen.queue_free()
	
	if screen_scene == null and is_instance_valid(cur_screen_scene):
		screen_scene = cur_screen_scene
	
	if is_instance_valid(screen_scene):
		var new_screen = screen_scene.instantiate()
		if new_screen is DeckScreen:
			if is_instance_valid(info):
				if info is DeckScreenInfo:
					if not is_instance_valid(info.deck):
						info.deck = RunEvents.get_current_deck_info()
					new_screen.initialize(info)
		elif new_screen is ShopStation:
			if is_instance_valid(info) and info is ShopInfo:
				new_screen.load_from_info(info)
		add_child(new_screen)
		
		screen = new_screen
		HUDEvents.hide_menus_requested.emit()

func _on_round_max_reached():
	print("Max round reached!")

func _on_restart_pressed():
	AudioServer.set_bus_effect_enabled(1, 0, false)
	RunEvents.reset_run()
	var random_terrarium = TerrariumInfo.new()
	random_terrarium.randomize_materials()
	RunEvents.set_current_terrarium_info(random_terrarium)
	ScreenEvents.request_screen(ScreenEvents.Screen.TERRARIUM)

func _on_endless_pressed():
	AudioServer.set_bus_effect_enabled(1, 0, false)
	RunEvents.run_info.max_quotas = 0
	ScreenEvents.request_screen(ScreenEvents.Screen.CUSTOMER_SELECT)
