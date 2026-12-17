extends VoucherButton

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _button_ready() -> void:
	RunEvents.vouchers_updated.connect(_on_vouchers_updated)
	# TODO: Make voucher icon/symbol
	text = "Reroll - " + str(cost) + "V"
	_on_vouchers_updated(RunEvents.get_vouchers())

func _on_vouchers_updated(new_vouchers: int, silent: bool = true):
	disabled = new_vouchers < cost
	if disabled:
		animation_player.play("RESET")
	else:
		animation_player.play("wiggle")
