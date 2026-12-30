extends Resource

class_name RunInfo

@export var score := 0
@export var vouchers := 0
@export var deck : DeckInfo
@export var default_names := ["James","Jimbo","J.J.","Jay","Jamie","Jim","Jim Jim","Jim Jam","Slim Jim","Jimothy","Jiminy ","Jimmy-John","Jimmy-Jane","Jimmy-Joe","Jimmy-Lee","Jimmy-Rose","Jimmy-Jean","Jimmy-Dean","Jimmy-Ellie-May","Donald",]
@export var available_shop_abilities := [preload("uid://cjcvtvdc83kbk"),
										preload("uid://cr1v4818qsbg4"),
										preload("uid://d24uyn8orn65n"),
										preload("uid://cxuu8ukrpbpy7"),
										preload("uid://b68ptgvp5mhj3"),
										preload("uid://b717al2bimweq"),
										preload("uid://dw4nxo1xjbug4"),
										preload("uid://csk0mcs73aud0"),
										preload("uid://dq85imxfshxej"),
										preload("uid://cu2a7esxr4q2v"),
										preload("uid://blcrvgu1rxyv4"),
										preload("uid://bacpw2uu31kbt"),
										preload("uid://5yo28sf7i477"),
										preload("uid://b7ntscw1laowj"),
										preload("uid://fdyjr813lja0"),
										preload("uid://mtbiv4n3xnhn"),
										preload("uid://spc2a2io8q1e"),
										preload("uid://ct5lc8wf0jp1d"),
										preload("uid://o06g7xaxwj5h"),
										preload("uid://6a3gv2y8vhvt"),
										preload("uid://i06yjt8rmfwl"),
										preload("uid://cwvxb068efqqx"),
										preload("uid://do1xney8sl50n"),
										preload("uid://n711ds1o2vde"), 
										preload("uid://bqgvf3xcdqhtl"), 
										preload("uid://c5c5r2pxvl66l"), 
										preload("uid://dld8tayv5f1ki"), 
										preload("uid://8teidxtsbf18"),
										preload("uid://dnjlppxggw1ge"),
										preload("uid://dfog0206isydh"), 
										preload("uid://b1jk7j6nefy7u"), 
										preload("uid://b5ys4k572bhad"), 
										preload("uid://cymlsq4gi3s1c"),] as Array[ShopAbilityInfo]
@export var unlocked_abilities := [preload("uid://bh14q3x27s0si"),
									preload("uid://dcynpenj2s130"),
									preload("uid://8cdcook8lkoo"),
									preload("uid://bbuq5n0pob56i"),
									preload("uid://dwmp14ku03fm"),
									preload("uid://co053gn62jucq"),
									preload("uid://31shunna6n1a"),
									preload("uid://dtprlafpcjuvc"),
									preload("uid://dygxageaewodg"),
									preload("uid://5bx2xh3vbjqi"),
									preload("uid://c2b24aqm8ksg6"),
									preload("uid://c4hv0ggmu1bwy"),
									preload("uid://c7u24lvgdwck"),
									preload("uid://5878tyywqm83"),
									preload("uid://oiu4b8v21yhr"),
									preload("uid://dfnqv318f6dtl"),
									preload("uid://b6mil5n48aoqh"),
									preload("uid://cdojupsya5lif"),
									preload("uid://cbtroclmkmpv1"),
									preload("uid://bsbxutibgv8an"),
									preload("uid://b463boxq3xrdn"),
									preload("uid://de3nn0plx0syl"),
									preload("uid://djiv3v3hjuphj"),
									preload("uid://cvppbqpryl06u"), 
									preload("uid://bf27ltnpiwk1n"), 
									preload("uid://ocey6md8iow5"), 
									preload("uid://baad6pxuiwhxs"), 
									preload("uid://dtuxdbyjjf6pg"),
									preload("uid://dyg81p4pa4gla"),
									preload("uid://dm7x4flieu6r6"), 
									preload("uid://delk3mfckbdh5"), 
									preload("uid://d3k2847karyb5"), 
									preload("uid://cicaa6td8pnq"),] as Array[AbilityInfo]
@export var wombo_combo_base := preload("uid://2nv6ye62w0df") as WomboComboBaseAbilityInfo
@export var unlocked_customers := [preload("uid://bs141hf4npn7k"),
									preload("uid://wiyxns6722ku"),
									preload("uid://dxion03rhi3bp"), 
									preload("uid://dm7mupwaal2xt"), 
									preload("uid://d27of2se835m0"), 
									preload("uid://dhhvdkm0g4j3"),
									preload("uid://ddbrqoydushvl"), 
									preload("uid://dsamphaolk2ur"), 
									preload("uid://dcg14pv3ii5uj"), 
									preload("uid://dv7rkf4r74yqs"), 
									preload("uid://ys1t0ehi5crp"), 
									preload("uid://dyv4xq1sg5t5u"),
									preload("uid://bmtgj3prs6i6p"), 
									preload("uid://cnvwfutydpowa"), 
									preload("uid://3osvy2wcrwwb"), 
									preload("uid://y86l01exxd56")] as Array[CustomerInfo]
@export var quotas := [QuotaInfo.new()] as Array[QuotaInfo]
## Max number of quotas that can be played. 0 or lower is infinite play.
@export var max_quotas := 0
const MIN_WEIGHT = 0
const MAX_WEIGHT = 100
@export var sand_weights : Dictionary[SandMaterialInfo.SandColor, int] = {
	SandMaterialInfo.SandColor.CYAN: 50,
	SandMaterialInfo.SandColor.MAGENTA: 50,
	SandMaterialInfo.SandColor.YELLOW: 50,
}
@export var charm_weights : Dictionary[SpecialMaterialInfo.SpecialType, int] = {
	SpecialMaterialInfo.SpecialType.PEARL: 50,
	SpecialMaterialInfo.SpecialType.SHELL: 50,
	SpecialMaterialInfo.SpecialType.JIMMIE: 50,
	SpecialMaterialInfo.SpecialType.HEART: 30,
	SpecialMaterialInfo.SpecialType.SPADE: 30,
}

func get_current_round_number() -> int:
	if quotas.is_empty():
		return 0
	return quotas.back().get_current_round_number()

func get_current_round_info() -> RoundInfo:
	if quotas.is_empty():
		return null
	return quotas.back().get_current_round_info()

func get_current_quota_number() -> int:
	if quotas.is_empty():
		return 0
	return quotas.back().quota

func get_current_quota_info() -> QuotaInfo:
	if quotas.is_empty():
		return null
	return quotas.back()

func get_current_quota_score() -> int:
	var score = 0
	for round in get_current_quota_info().rounds:
		if round.bracelet != null:
			score += round.bracelet.calculate_value(round.customer)
	return score

func set_new_quota(new_quota: QuotaInfo) -> bool:
	if max_quotas <= 0 or quotas.size() < max_quotas:
		quotas.append(new_quota)
		return true
	return false

func get_current_max_rounds() -> int:
	if quotas.is_empty():
		return 0
	return quotas.back().max_rounds

func get_current_customer() -> CustomerInfo:
	if get_current_round_info():
		return get_current_round_info().customer
	return null

func get_best_round() -> RoundInfo:
	var best_round := RoundInfo.new()
	for quota in quotas:
		for round in quota.rounds:
			if round.bracelet != null:
				if best_round.bracelet == null or best_round.bracelet.calculate_value(best_round.customer) < round.bracelet.calculate_value(round.customer):
					best_round = round
	return best_round

func get_abilities_count() -> int:
	var num_abilities = 0
	for larva in deck.larvae:
		num_abilities += larva.abilities.size()
	return num_abilities

func change_material_weight(material_info: MaterialInfo, weight_effect: int) -> int:
	var new_weight = null
	if check_material_weight_change(material_info, weight_effect):
		if material_info is SandMaterialInfo:
			sand_weights[material_info.colors.front()] = clamp(sand_weights[material_info.colors.front()] + weight_effect, MIN_WEIGHT, MAX_WEIGHT)
			new_weight = sand_weights[material_info.colors.front()]
		elif material_info is SpecialMaterialInfo:
			charm_weights[material_info.type] = clamp(charm_weights[material_info.type] + weight_effect, MIN_WEIGHT, MAX_WEIGHT)
			new_weight = charm_weights[material_info.type]
	
	if new_weight != null:
		RunEvents.material_weight_updated.emit(material_info, new_weight)
	
	return new_weight

## Checks if a weight effect is allowed on a material. There are a few cases where it is not.
## With a positive [param weight_effect], if that material already has a weight of 100.
## With a negative [param weight_effect], if that material already has a weight of 0.
## With a negative [param weight_effect], if that would make all sand or all charm have a weight of 0.
func check_material_weight_change(material_info, weight_effect) -> bool:
	var is_valid := false
	var weight = null
	var weights_above_zero := 0
	if material_info is SandMaterialInfo:
		weight = sand_weights[material_info.colors.front()]
		for sand_weight in sand_weights.values():
			if sand_weight > 0:
				weights_above_zero += 1
	elif material_info is SpecialMaterialInfo:
		weight = charm_weights[material_info.type]
		for charm_weight in charm_weights.values():
			if charm_weight > 0:
				weights_above_zero += 1
	
	if weight_effect > 0 and weight < 100:
		is_valid = true
	elif weight_effect < 0 and weight > 0:
		if weight + weight_effect > 0 or weights_above_zero > 1:
			is_valid = true
	
	return is_valid
