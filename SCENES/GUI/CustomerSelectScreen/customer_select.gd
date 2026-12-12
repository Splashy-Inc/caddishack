extends PanelContainer

class_name CustomerSelect

signal selected(customer_info: CustomerInfo)

@onready var customer_display: CustomerDisplay = $HBoxContainer/CustomerDisplay
@onready var name_label: Label = $HBoxContainer/Name
@onready var description: Label = $HBoxContainer/Description
@onready var select_button: UIButton = $HBoxContainer/SelectButton

var is_selected := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_customer_info(customer_display.customer_info)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func load_customer_info(new_info: CustomerInfo):
	customer_display.set_info(new_info)
	name_label.text = new_info.name
	description.text = new_info.get_description()

func _on_select_button_pressed() -> void:
	is_selected = true
	selected.emit(customer_display.customer_info)

func disable():
	if not is_selected:
		modulate.a = .5
	select_button.hide()
