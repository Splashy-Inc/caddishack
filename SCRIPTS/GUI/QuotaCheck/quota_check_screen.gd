extends PanelContainer

class_name QuotaCheck

@onready var title: Label = $PanelContainer/VBoxContainer/HBoxContainer2/Title
@onready var next_button: UIButton = $PanelContainer/VBoxContainer/QuotaSummary/PanelContainer/VBoxContainer/BottomRow/NextButton
@onready var restart_button: UIButton = $PanelContainer/VBoxContainer/QuotaSummary/PanelContainer/VBoxContainer/BottomRow/RestartButton
@onready var pass_particles: CPUParticles2D = $PassParticles
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var quota_info: QuotaInfoPanel = $PanelContainer/VBoxContainer/QuotaSummary/QuotaInfo

var quota_passed := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_parent().get_path() == NodePath("/root"):
		RunEvents.load_run_info(RunEvents.test_run_info)
		quota_info.load_quota_info(RunEvents.test_run_info.get_current_quota_info())
	else:
		quota_info.load_quota_info(RunEvents.run_info.get_current_quota_info())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func pass_quota():
	pass_particles.emitting = true
	title.text = "Quota Passed!"
	quota_passed = true
	quota_info.set_customers_happy()

func fail_quota():
	AudioServer.set_bus_effect_enabled(1, 0, true)
	title.text = "Quota Failed!"
	quota_passed = false
	quota_info.show_restart()
	animation_player.play("fail")
	quota_info.set_customers_angry()

func _on_next_button_pressed() -> void:
	if quota_passed:
		var new_quota = QuotaInfo.new()
		new_quota.quota = 2 * RunEvents.get_quota()
		if RunEvents.set_new_quota(new_quota, true):
			await quota_info.set_quota(new_quota.quota)
			ScreenEvents.request_screen(ScreenEvents.Screen.CUSTOMER_SELECT)
		else:
			print("Non-infinite game won!")
	elif RunEvents.check_quota():
		pass_quota()
	else:
		fail_quota()
