extends PanelContainer

class_name RunProgressPanel

@onready var day_label: Label = $RunProgressGrid/Day
@onready var day_checkboxes_container: HBoxContainer = $RunProgressGrid/DayCheckboxes
@onready var number_label: Label = $RunProgressGrid/Number
@onready var customer_label: Label = $RunProgressGrid/Customer
@onready var customer_checkboxes_container: HBoxContainer = $RunProgressGrid/CustomerCheckboxes

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_run_info(preload("uid://b58t7gjanwb6w"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func load_run_info(new_run_info: RunInfo = null):
	if new_run_info == null:
		new_run_info = RunEvents.run_info
	
	for child in day_checkboxes_container.get_children():
		child.free()
	
	if new_run_info.max_quotas <= 0:
		number_label.text = str(new_run_info.quotas.size())
		day_checkboxes_container.hide()
		number_label.show()
	else:
		day_checkboxes_container.show()
		number_label.hide()
		for i in new_run_info.max_quotas:
			var checkbox = CheckBox.new()
			checkbox.disabled = true
			checkbox.button_group = ButtonGroup.new()
			checkbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
			day_checkboxes_container.add_child(checkbox)
		
		var day_checkboxes = day_checkboxes_container.get_children()
		for i in new_run_info.quotas.size():
			if day_checkboxes[i] is CheckBox:
				day_checkboxes[i].disabled = false
				day_checkboxes[i].button_pressed = true
				if new_run_info.quotas[i].rounds.size() == new_run_info.quotas[i].max_rounds:
					if new_run_info.quotas[i].rounds.back().bracelet != null:
						day_checkboxes[i].button_group = null
	
	for child in customer_checkboxes_container.get_children():
		child.free()
	
	for i in new_run_info.get_current_quota_info().max_rounds:
		var checkbox = CheckBox.new()
		checkbox.disabled = true
		checkbox.button_group = ButtonGroup.new()
		checkbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		customer_checkboxes_container.add_child(checkbox)
	
	var customer_checkboxes = customer_checkboxes_container.get_children()
	for i in new_run_info.get_current_quota_info().rounds.size():
		if customer_checkboxes[i] is CheckBox:
			customer_checkboxes[i].disabled = false
			customer_checkboxes[i].button_pressed = true
			if new_run_info.get_current_quota_info().rounds[i].bracelet != null:
				customer_checkboxes[i].button_group = null
