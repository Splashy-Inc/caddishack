extends PanelContainer

class_name RunProgressPanel

@onready var day_label: Label = $RunProgressGrid/Day
@onready var day_checkboxes: HBoxContainer = $RunProgressGrid/DayCheckboxes
@onready var customer_label: Label = $RunProgressGrid/Customer
@onready var customer_checkboxes: HBoxContainer = $RunProgressGrid/CustomerCheckboxes

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_run_info(preload("uid://b58t7gjanwb6w"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func load_run_info(new_run_info: RunInfo = null):
	if new_run_info == null:
		new_run_info = RunEvents.run_info
	
	for child in day_checkboxes.get_children():
		child.free()
	
	if new_run_info.max_quotas <= 0:
		for i in new_run_info.quotas.size():
			var checkbox = CheckBox.new()
			checkbox.disabled = true
			checkbox.button_group = ButtonGroup.new()
			checkbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
			day_checkboxes.add_child(checkbox)
	else:
		for i in new_run_info.max_quotas:
			var checkbox = CheckBox.new()
			checkbox.disabled = true
			checkbox.button_group = ButtonGroup.new()
			checkbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
			day_checkboxes.add_child(checkbox)
		
	var checkboxes = day_checkboxes.get_children()
	for i in new_run_info.quotas.size():
		if checkboxes[i] is CheckBox:
			checkboxes[i].disabled = false
			checkboxes[i].button_pressed = true
			if i < new_run_info.quotas.size() - 1:
				checkboxes[i].button_group = null
	
	for child in customer_checkboxes.get_children():
		child.free()
	
	for i in new_run_info.get_current_quota_info().max_rounds:
		var checkbox = CheckBox.new()
		checkbox.disabled = true
		checkbox.button_group = ButtonGroup.new()
		checkbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		customer_checkboxes.add_child(checkbox)
	
	checkboxes = customer_checkboxes.get_children()
	for i in new_run_info.get_current_quota_info().rounds.size():
		if checkboxes[i] is CheckBox:
			checkboxes[i].disabled = false
			checkboxes[i].button_pressed = true
			if new_run_info.get_current_quota_info().rounds[i].bracelet != null:
				checkboxes[i].button_group = null
