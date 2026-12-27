extends VoucherButton

class_name MaterialRarityButton

@export var material_info : MaterialInfo
@export var weight_effect : int

func _button_ready() -> void:
	RunEvents.vouchers_updated.connect(_on_vouchers_updated)
	_on_vouchers_updated(RunEvents.get_vouchers())
	RunEvents.material_weight_updated.connect(check_material_weights)

func _on_pressed() -> void:
	if RunEvents.run_info.check_material_weight_change(material_info, weight_effect):
		if spend_vouchers():
			RunEvents.run_info.change_material_weight(material_info, weight_effect)

func check_material_weights(check_material_info: MaterialInfo, new_weight: int):
	var is_match := false
	if material_info is SandMaterialInfo and check_material_info is SandMaterialInfo:
		if material_info.colors.front() == check_material_info.colors.front():
			is_match = true
	elif material_info is SpecialMaterialInfo and check_material_info is SpecialMaterialInfo:
		if material_info.type == check_material_info.type:
			is_match = true
	
	if is_match:
		if weight_effect > 0 and new_weight >= RunInfo.MAX_WEIGHT:
			disabled = true
		elif weight_effect < 0 and new_weight <= RunInfo.MIN_WEIGHT:
			disabled = true
		else:
			disabled = false
	
	_on_vouchers_updated(RunEvents.get_vouchers())
