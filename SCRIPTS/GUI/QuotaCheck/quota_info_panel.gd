extends PanelContainer

class_name QuotaInfoPanel

signal next_pressed

@export var customer_displays : Array[CustomerDisplay]
@export var bracelets : Array[Bracelet]
@export var scores_labels : Array[NumberLabel]

@export var info_only := false
@export var is_silent := false

@onready var next_button: UIButton = $VBoxContainer/BottomRow/NextButton
@onready var restart_button: UIButton = $VBoxContainer/BottomRow/RestartButton
@onready var quota_number_label: NumberLabel = $VBoxContainer/BottomRow/PanelContainer/HBoxContainer/VBoxContainer/QuotaNumber
@onready var total_score_label: NumberLabel = $VBoxContainer/BottomRow/PanelContainer/HBoxContainer/VBoxContainer2/TotalScore

func _ready() -> void:
	next_button.hide()
	restart_button.hide()

func load_quota_info(new_info: QuotaInfo):
	var total_score := 0
	for i in new_info.rounds.size():
		if i < customer_displays.size():
			if new_info.rounds[i].customer != null:
				customer_displays[i].set_info(new_info.rounds[i].customer)
		if i < bracelets.size():
			if new_info.rounds[i].bracelet != null:
				bracelets[i].set_beads(new_info.rounds[i].bracelet.bead_array_info)
				var bracelet_score = new_info.rounds[i].bracelet.calculate_value(new_info.rounds[i].customer)
				scores_labels[i].set_number(bracelet_score, 2.0)
				total_score += bracelet_score
	
	quota_number_label.set_number(new_info.quota, 0.0, true)
	total_score_label.set_number(total_score, 2.0, is_silent)
	await total_score_label.change_complete
	if not info_only:
		next_button.show()

func set_customers_happy():
	for customer_display in customer_displays:
		customer_display.set_happy()

func set_customers_angry():
	for customer_display in customer_displays:
		customer_display.set_angry()
	next_button.text = "Run Summary"

func _on_next_button_pressed() -> void:
	next_button.hide()
	quota_number_label.set_number(clamp(quota_number_label.number - total_score_label.number, 0, quota_number_label.number), 1.0)
	total_score_label.set_number(clamp(total_score_label.number - quota_number_label.number, 0, total_score_label.number), 1.0)
	await quota_number_label.change_complete
	next_button.show()
	next_pressed.emit()

func show_restart():
	next_button.hide()
	restart_button.show()

func set_quota(new_quota: int):
	quota_number_label.set_number(new_quota, 1.0, false)
	await quota_number_label.change_complete
	await get_tree().create_timer(.5).timeout
