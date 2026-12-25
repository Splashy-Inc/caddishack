extends Node

signal score_generated(score: int)
signal vouchers_generated(num_vouchers: int)
signal round_started
signal round_max_reached
signal quota_passed
signal quota_failed(old_run_info: RunInfo)

signal round_updated(new_current_round: int, new_max_rounds: int)
signal quota_updated(new_quota: int, silent: bool)
signal score_updated(new_score: int, silent: bool)
signal vouchers_updated(new_vouchers: int, silent: bool)

signal terrarium_info_updated(info: TerrariumInfo)

signal material_weight_updated(material_info: MaterialInfo, new_weight: int)

var run_info := RunInfo.new()
var cur_terrarium_info := preload("res://RESOURCES/new_terrarium.tres")

var new_run_info := preload("res://RESOURCES/new_run.tres")
var test_run_info := preload("res://RESOURCES/test_run.tres")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	score_generated.connect(change_score)
	vouchers_generated.connect(change_vouchers)
	round_started.connect(increment_round)
	load_run_info(new_run_info)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func get_max_rounds() -> int:
	return run_info.get_current_max_rounds()

func get_round() -> int:
	return run_info.get_current_round_number()

func increment_round() -> bool:
	if run_info.get_current_quota_info().increment_round():
		return true
	else:
		round_max_reached.emit()
		return false

func set_quota(new_quota_info: QuotaInfo, silent: bool = true):
	run_info.get_current_quota_info().load_from_info(new_quota_info)
	quota_updated.emit(run_info.get_current_quota_number(), silent)
	round_updated.emit(run_info.get_current_round_number(), run_info.get_current_max_rounds())

func get_quota() -> int:
	return run_info.get_current_quota_number()

func set_new_quota(new_quota: QuotaInfo, silent: bool = true):
	if run_info.set_new_quota(new_quota):
		increment_round()
		quota_updated.emit(run_info.get_current_quota_number(), silent)
		return true
	return false

func set_score(new_score: int, silent: bool = true):
	run_info.score = new_score
	score_updated.emit(run_info.score, silent)

func get_score() -> int:
	return run_info.score

func change_score(change: int, silent: bool = true):
	set_score(run_info.score + change, silent)

func set_vouchers(new_vouchers: int, silent: bool = true):
	run_info.vouchers = new_vouchers
	vouchers_updated.emit(run_info.vouchers, silent)

func get_vouchers() -> int:
	return run_info.vouchers

func change_vouchers(change: int, silent: bool = true):
	set_vouchers(run_info.vouchers + change, silent)

func reset_run():
	load_run_info(new_run_info.duplicate(true))
	if run_info.get_current_round_number() <= 0:
		RunEvents.increment_round()
		run_info.get_current_round_info().customer = run_info.unlocked_customers.pick_random()

func load_run_info(loaded_run_info: RunInfo):
	run_info = loaded_run_info.duplicate(true)
	set_quota(loaded_run_info.get_current_quota_info(), true)
	set_score(loaded_run_info.score, true)
	set_vouchers(loaded_run_info.vouchers, true)
	set_deck_info(loaded_run_info.deck)

func set_current_terrarium_info(new_info: TerrariumInfo):
	cur_terrarium_info = new_info
	terrarium_info_updated.emit(cur_terrarium_info)

func get_current_terrarium_info() -> TerrariumInfo:
	return cur_terrarium_info

func set_deck_info(new_deck: DeckInfo):
	run_info.deck = new_deck.duplicate(true)
	var default_names = get_names().duplicate(true)
	for larva in run_info.deck.larvae:
		if larva.name == "" and not default_names.is_empty():
			var new_name = default_names.pick_random()
			larva.name = new_name
			default_names.erase(new_name)
		if larva.base_abilities.is_empty():
			var new_base_ability = RunEvents.run_info.wombo_combo_base.duplicate()
			new_base_ability.randomize_combo()
			larva.add_ability(new_base_ability)

func get_current_deck_info() -> DeckInfo:
	return run_info.deck

func is_final_round() -> bool:
	return get_round() >= get_max_rounds()

func check_quota() -> bool:
	if run_info.get_current_quota_score() < run_info.get_current_quota_number():
		quota_failed.emit(run_info.duplicate(true))
		return false
	else:
		quota_passed.emit()
		return true

func get_names():
	return run_info.default_names

func get_abilities():
	return run_info.available_shop_abilities

func get_random_ability(weighted: bool = false):
	if weighted:
		var rng := RandomNumberGenerator.new()
		var ability_weights := get_ability_weights()
		return get_abilities()[rng.rand_weighted(ability_weights)]
	else:
		return get_abilities().pick_random()

func get_ability_weights() -> Array[int]:
	var weights : Array[int]
	for ability in get_abilities():
		weights.append(ability.weight)
	return weights

func get_unlocked_abilities():
	return run_info.unlocked_abilities

func change_material_weight(material_info: MaterialInfo, weight_effect: int):
	var new_weight := run_info.change_material_weight(material_info, weight_effect)
	material_weight_updated.emit(material_info, new_weight)
