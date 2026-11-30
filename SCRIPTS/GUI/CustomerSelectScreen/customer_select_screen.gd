extends PanelContainer

class_name CustomerSelectScreen

@export var customer_selects : Array[CustomerSelect]
@onready var run_progress_grid: RunProgressGrid = $PanelContainer/VBoxContainer/HBoxContainer/RunProgressGrid

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate_customers()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func generate_customers():
	var possible_customers := RunEvents.run_info.unlocked_customers.duplicate()
	for customer_select in customer_selects:
		var customer = possible_customers.pick_random()
		possible_customers.erase(customer)
		customer_select.load_customer_info(customer)
