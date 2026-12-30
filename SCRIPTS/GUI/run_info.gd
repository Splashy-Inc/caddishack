extends PanelContainer

class_name RunInfoPanel

signal number_change_complete

@export var bracelets : Array[Bracelet]

@onready var round_number: Label = $VBoxContainer/RoundNumber
@onready var score_number: NumberLabel = $VBoxContainer/Score/ScoreNumber
@onready var voucher_number: NumberLabel = $VBoxContainer/Vouchers/VoucherNumber
@onready var customer_display: CustomerDisplay = $VBoxContainer/CustomerDisplay
@onready var day_number: Label = $VBoxContainer/RotatingInfo/SlidingBox/DayNumber
@onready var quota_number: NumberLabel = $VBoxContainer/RotatingInfo/SlidingBox/QuotaTarget/QuotaNumber
@onready var sliding_box: VBoxContainer = $VBoxContainer/RotatingInfo/SlidingBox
@onready var rotating_info_animation_player: AnimationPlayer = $VBoxContainer/RotatingInfo/SlidingBox/AnimationPlayer

var awaiting_quota_change = false
var awaiting_score_change = false
var awaiting_voucher_change = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RunEvents.round_updated.connect(set_round)
	RunEvents.quota_updated.connect(set_quota)
	RunEvents.score_updated.connect(set_score)
	RunEvents.vouchers_updated.connect(set_vouchers)
	quota_number.change_complete.connect(_on_quota_change_complete)
	score_number.change_complete.connect(_on_score_change_complete)
	voucher_number.change_complete.connect(_on_voucher_change_complete)
	
	set_round(RunEvents.get_round(), RunEvents.get_max_rounds())
	set_quota(RunEvents.get_quota(), true, 0.0)
	set_score(RunEvents.get_score(), true, 0.0)
	set_vouchers(RunEvents.get_vouchers(), true, 0.0)
	
	day_number.text = "Day " + str(RunEvents.run_info.quotas.size())
	if RunEvents.run_info.max_quotas > 0:
		day_number.text += " of " + str(RunEvents.run_info.max_quotas)
	set_quota_info(RunEvents.run_info.get_current_quota_info())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_round(current_round: int, max_rounds: int):
	round_number.text = str(current_round) + "/" + str(max_rounds)

func set_quota(current_quota: int, silent: bool = false, time : float = 2.0):
	if time > 0:
		awaiting_quota_change = true
	quota_number.set_number(current_quota, time, silent)

func set_score(current_score: int, silent: bool = false, time : float = 2.0):
	if time > 0:
		awaiting_score_change = true
	score_number.set_number(current_score, time, silent)

func set_vouchers(current_vouchers: int, silent: bool = false, time : float = 2.0):
	if time > 0:
		awaiting_voucher_change = true
	voucher_number.set_number(current_vouchers, time, silent)

func set_customer_info(new_customer: CustomerInfo):
	customer_display.set_info(new_customer)

func set_quota_info(new_quota_info: QuotaInfo):
	if not new_quota_info.rounds.is_empty():
		set_customer_info(new_quota_info.get_current_round_info().customer)
	for i in new_quota_info.rounds.size():
		if i < bracelets.size():
			if new_quota_info.rounds[i].bracelet != null:
				bracelets[i].set_beads(new_quota_info.rounds[i].bracelet.bead_array_info)

func _on_quota_change_complete():
	awaiting_quota_change = false
	if not (awaiting_quota_change or awaiting_score_change or awaiting_voucher_change):
		number_change_complete.emit()

func _on_score_change_complete():
	awaiting_score_change = false
	if not (awaiting_quota_change or awaiting_score_change or awaiting_voucher_change):
		number_change_complete.emit()

func _on_voucher_change_complete():
	awaiting_voucher_change = false
	if not (awaiting_quota_change or awaiting_score_change or awaiting_voucher_change):
		number_change_complete.emit()

func _on_rotation_timer_timeout() -> void:
	if sliding_box.offset_transform_position.y == 0:
		rotating_info_animation_player.play("scroll_up")
	else:
		rotating_info_animation_player.play_backwards("scroll_up")
