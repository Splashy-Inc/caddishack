extends PanelContainer

class_name RunInfoScreen

var quota_info_panel_scene := preload("uid://ddfdiq1eujtcx")

@onready var run_info_tabs: TabContainer = $ScreenRows/RunInfoTabs

@onready var day_number: Label = $"ScreenRows/RunInfoTabs/Run Summary/SummaryInfo/Numbers/DayNumber"
@onready var quota_number: Label = $"ScreenRows/RunInfoTabs/Run Summary/SummaryInfo/Numbers/QuotaNumber"
@onready var score_number: Label = $"ScreenRows/RunInfoTabs/Run Summary/SummaryInfo/Numbers/ScoreNumber"
@onready var vouchers_number: Label = $"ScreenRows/RunInfoTabs/Run Summary/SummaryInfo/Numbers/VouchersNumber"
@onready var best_number: Label = $"ScreenRows/RunInfoTabs/Run Summary/SummaryInfo/Numbers/BestNumber"
@onready var abilities_number: Label = $"ScreenRows/RunInfoTabs/Run Summary/SummaryInfo/Numbers/AbilitiesNumber"

@onready var deck_view: DeckView = $"ScreenRows/RunInfoTabs/Run Summary/DeckView"
@onready var run_progress_panel: RunProgressPanel = $"ScreenRows/RunInfoTabs/Run Summary/SummaryInfo/RunProgressPanel"


func  _ready() -> void:
	if get_parent().get_path() == NodePath("/root"):
		RunEvents.load_run_info(RunEvents.test_run_info)
	
	deck_view.load_deck(RunEvents.run_info.deck)
	load_run_info(RunEvents.run_info)
	run_progress_panel.load_run_info(RunEvents.run_info)

func load_run_info(new_run_info: RunInfo):
	day_number.text = str(new_run_info.quotas.size())
	quota_number.text = str(new_run_info.get_current_quota_number())
	score_number.text = str(new_run_info.get_current_quota_score())
	vouchers_number.text = str(new_run_info.vouchers)
	var best_round := new_run_info.get_best_round()
	if best_round.bracelet == null:
		best_number.text = "0"
	else:
		best_number.text = str(best_round.bracelet.calculate_value(best_round.customer))
	abilities_number.text = str(new_run_info.get_abilities_count())
	
	
	for child in run_info_tabs.get_children():
		if child is QuotaInfoPanel:
			child.queue_free()
	
	for i in new_run_info.quotas.size():
		var new_quota_info_panel := quota_info_panel_scene.instantiate() as QuotaInfoPanel
		new_quota_info_panel.info_only = true
		new_quota_info_panel.is_silent = true
		run_info_tabs.add_child(new_quota_info_panel)
		new_quota_info_panel.load_quota_info(new_run_info.quotas[i])
		new_quota_info_panel.name = "Day " + str(i + 1)
