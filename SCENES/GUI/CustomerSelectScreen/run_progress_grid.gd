extends GridContainer

class_name RunProgressGrid

@onready var day_label: Label = $Day
@onready var day_checkboxes: HBoxContainer = $DayCheckboxes
@onready var customer_label: Label = $Customer
@onready var customer_checkboxes: HBoxContainer = $CustomerCheckboxes

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_run_info(preload("uid://lddhka87hyh8"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func load_run_info(new_run_info: RunInfo):
	for child in day_checkboxes.get_children():
		child.free()
	
	for i in new_run_info.max_quotas:
		var checkbox = CheckBox.new()
		checkbox.disabled = true
		day_checkboxes.add_child(checkbox)
	
	var checkboxes = day_checkboxes.get_children()
	for i in new_run_info.quotas.size():
		if checkboxes[i] is CheckBox:
			checkboxes[i].disabled = false
			if i < new_run_info.quotas.size() - 1:
				checkboxes[i].button_pressed = true
