extends UIButton

class_name VoucherButton

@export var cost := 1

func _button_ready() -> void:
	RunEvents.vouchers_updated.connect(_on_vouchers_updated)
	_on_vouchers_updated(RunEvents.get_vouchers())

func _on_vouchers_updated(new_vouchers: int, silent: bool = true):
	disabled = new_vouchers < cost
