extends PanelContainer

class_name CustomerSelectScreen

@export var customer_selects : Array[CustomerSelect]
@onready var run_progress_grid: RunProgressGrid = $PanelContainer/VBoxContainer/HBoxContainer/PanelContainer/RunProgressGrid

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for customer_select in customer_selects:
		if not customer_select.selected.is_connected(_on_customer_selected):
			customer_select.selected.connect(_on_customer_selected)
	generate_customers()
	run_progress_grid.load_run_info()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func generate_customers():
	var possible_customers := RunEvents.run_info.unlocked_customers.duplicate() as Array[CustomerInfo]
	var current_customers : Array[CustomerInfo]
	for customer_select in customer_selects:
		var customer : CustomerInfo
		while customer == null and not possible_customers.is_empty():
			customer = possible_customers.pick_random() as CustomerInfo
			possible_customers.erase(customer)
			for current in current_customers:
				if current.sand_material == customer.sand_material and current.special_material == customer.special_material:
					customer = null
					break
		current_customers.append(customer)
		customer_select.load_customer_info(customer)

func _on_customer_selected(customer_info: CustomerInfo):
	for customer_select in customer_selects:
		customer_select.disable()
	RunEvents.run_info.get_current_round_info().customer = customer_info
	run_progress_grid.load_run_info()
	ScreenEvents.request_screen(ScreenEvents.Screen.SHOP)
	
