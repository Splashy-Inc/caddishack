extends Sprite2D

class_name BeadSlot

@onready var slot_center: Marker2D = $SlotCenter
@onready var value_info: VBoxContainer = $Value
@onready var points_label: Label = $Value/HBoxContainer/Points
@onready var mult_label: Label = $Value/HBoxContainer/Mult
@onready var vouchers_label: Label = $Value/Vouchers
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var fail_sound: AudioStreamPlayer = $FailSound

@onready var ability_info: VBoxContainer = $AbilityIcons
@export var ability_icons : Array[AbilityIcon]
@export var sand_slot : Marker2D
@export var charm_slot : Marker2D

@export var highlight_timeout := .25

var points := 0
var mult := 0
var vouchers := 0

var scoring_sound : AudioStreamPlayer

@export var hide_scoring := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset_value()
	reset_icons()
	toggle_scoring_visibility(hide_scoring)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func load_abilities(abilities: Array[BeadAbilityInfo], base_abilities: Array[BaseAbilityInfo] = []):
	reset_icons()
	for i in ability_icons.size():
		if i < abilities.size():
			ability_icons[i].load_icons(abilities[i])
			ability_icons[i].show()
		else:
			ability_icons[i].reset_icon()
			ability_icons[i].hide()
	
	for ability in base_abilities:
		if ability is WomboComboBaseAbilityInfo:
			var color_material_info = SandMaterialInfo.new()
			color_material_info.add_color(ability.color)
			var color = Globals.generate_material(color_material_info)
			color.disable()
			sand_slot.add_child(color)
			
			var charm_material_info = SpecialMaterialInfo.new()
			charm_material_info.type = ability.charm
			var charm = Globals.generate_material(charm_material_info)
			charm.disable()
			charm_slot.add_child(charm)

func reset_icons():
	for icon in ability_icons:
		icon.reset_icon()
		icon.hide()
	
	for child in sand_slot.get_children():
		child.queue_free()
	for child in charm_slot.get_children():
		child.queue_free()

func reset_value():
	set_points(0)
	set_mult(0)
	set_vouchers(0)

func has_bead():
	return slot_center.get_child_count() > 0

func add_bead(new_bead: Bead):
	if not has_bead():
		if new_bead.get_parent():
			new_bead.reparent(slot_center)
		else:
			slot_center.add_child(new_bead)
		
		load_abilities(new_bead.info.abilities, new_bead.info.base_abilities)
		return true
	return false

func get_bead() -> Bead:
	if slot_center.get_child_count() > 0:
		return slot_center.get_children().front()
	return null

func set_points(new_points: int):
	if is_instance_valid(scoring_sound):
		scoring_sound.play()
	points = new_points
	points_label.text = str(points)

func set_mult(new_mult: int):
	if is_instance_valid(scoring_sound):
		scoring_sound.play()
	mult = new_mult
	mult_label.text = str(mult)

func set_vouchers(new_vouchers: int):
	if is_instance_valid(scoring_sound):
		scoring_sound.play()
	vouchers = new_vouchers
	vouchers_label.text = str(vouchers)

func check_wombo() -> bool:
	var has_wombo = true
	
	var bead = get_bead()
	var sand = sand_slot.get_children().front()
	var charm = charm_slot.get_children().front()
	if sand is BeadMaterial:
		if sand.info.colors.front() in bead.info.sand.colors:
			sand_slot.modulate.a = 1
		else:
			sand_slot.modulate.a = .5
			has_wombo = false
	if charm is BeadMaterial:
		if charm.info.type == bead.info.special.type:
			charm_slot.modulate.a = 1
		else:
			sand_slot.modulate.a = .5
			has_wombo = false
	return has_wombo

func calculate_value(info: BeadArrayInfo, customer_info: CustomerInfo):
	var bead := get_bead()
	if is_instance_valid(bead):
		for bead_info in info.beads:
			if bead.info == bead_info:
				set_points(bead_info.calculate_points(info) * bead_info.calculate_base_multiplier(info) + customer_info.calculate_bonus(bead_info, CustomerInfo.EffectType.POINTS))
				set_mult(bead_info.calculate_mult(info) * bead_info.calculate_base_multiplier(info) + customer_info.calculate_bonus(bead_info, CustomerInfo.EffectType.MULT))
				set_vouchers(bead_info.calculate_vouchers(info) + customer_info.calculate_bonus(bead_info, CustomerInfo.EffectType.VOUCHERS))
				check_wombo()

func calculate_value_animated(bead_array_info: BeadArrayInfo, customer_display: CustomerDisplay, new_scoring_sound: AudioStreamPlayer = null):
	var bead := get_bead()
	if is_instance_valid(bead):
		for bead_info in bead_array_info.beads:
			if bead.info == bead_info:
				scoring_sound = new_scoring_sound
				lift_bead()
				
				# Score base points, mult, and vouchers
				var value_breakdown := bead_info.get_value_breakdown(bead_array_info)
				var bead_points = value_breakdown["color_points"]
				var bead_mult = value_breakdown["charm_mult"]
				var bead_vouchers = value_breakdown["base_vouchers"]
				
				if bead_points > 0:
					set_points(bead_points)
					bead.toggle_color_highlight(true)
					await get_tree().create_timer(highlight_timeout).timeout
					bead.toggle_color_highlight(false)
				
				if bead_mult > 0:
					set_mult(bead_mult)
					bead.toggle_charm_highlight(true)
					await get_tree().create_timer(highlight_timeout).timeout
					bead.toggle_charm_highlight(false)
				
				if bead_vouchers > 0:
					set_vouchers(bead_vouchers)
					bead.toggle_charm_highlight(true)
					bead.toggle_color_highlight(true)
					await get_tree().create_timer(highlight_timeout).timeout
					bead.toggle_charm_highlight(false)
					bead.toggle_color_highlight(false)
				
				# Score ability effects and wombo combo, as applicable
				for ability_info in bead_info.abilities + bead_info.base_abilities:
					for icon in ability_icons:
						if icon.info == ability_info:
							var ability_value = 0
							if ability_info is BeadColorAbilityInfo:
								ability_value += value_breakdown["abilities"][ability_info]["value"]
								if ability_value > 0:
									icon.toggle_active(true)
									for affected_bead_info in value_breakdown["abilities"][ability_info]["affected_beads"]:
										BeadEvents.bead_color_highlight_toggle_requested.emit(affected_bead_info, true)
									set_points(points + ability_value)
								#else:
									#fail_sound.play()
							elif ability_info is BeadCharmAbilityInfo:
								ability_value += value_breakdown["abilities"][ability_info]["value"]
								if ability_value > 0:
									icon.toggle_active(true)
									for affected_bead_info in value_breakdown["abilities"][ability_info]["affected_beads"]:
										BeadEvents.bead_charm_highlight_toggle_requested.emit(affected_bead_info, true)
									set_mult(mult + ability_value)
								#else:
									#fail_sound.play()
							elif ability_info is BeadVoucherAbilityInfo:
								ability_value += value_breakdown["abilities"][ability_info]["value"]
								if ability_value > 0:
									icon.toggle_active(true)
									for affected_bead_info in value_breakdown["abilities"][ability_info]["affected_beads"]:
										BeadEvents.bead_charm_highlight_toggle_requested.emit(affected_bead_info, true)
									set_vouchers(vouchers + ability_value)
								#else:
									#fail_sound.play()
							else:
								continue
							if icon.is_active():
								await get_tree().create_timer(highlight_timeout*2).timeout
								for affected_bead_info in value_breakdown["abilities"][ability_info]["affected_beads"]:
									BeadEvents.bead_color_highlight_toggle_requested.emit(affected_bead_info, false)
									BeadEvents.bead_charm_highlight_toggle_requested.emit(affected_bead_info, false)
								icon.toggle_active(false)
					if ability_info is BaseAbilityInfo:
						var bonus_base_multiplier = 1 + value_breakdown["base_abilities"][ability_info]["value"]
						if bonus_base_multiplier > 1:
							set_points(points * bonus_base_multiplier)
							set_mult(mult * bonus_base_multiplier)
							if ability_info is WomboComboBaseAbilityInfo:
								set_vouchers(vouchers + 1)
							var sand = sand_slot.get_children().front()
							var charm = charm_slot.get_children().front()
							for affected_bead_info in value_breakdown["base_abilities"][ability_info]["affected_beads"]:
								BeadEvents.bead_color_highlight_toggle_requested.emit(affected_bead_info, true)
								BeadEvents.bead_charm_highlight_toggle_requested.emit(affected_bead_info, true)
								if sand is BeadMaterial:
									sand.toggle_highlight(true)
									if sand.info.colors.front() in bead_info.sand.colors:
										sand_slot.modulate.a = 1
								if charm is BeadMaterial:
									charm.toggle_highlight(true)
									if charm.info.type == bead_info.special.type:
										charm_slot.modulate.a = 1
							await get_tree().create_timer(highlight_timeout*2).timeout
							for affected_bead_info in value_breakdown["base_abilities"][ability_info]["affected_beads"]:
								BeadEvents.bead_color_highlight_toggle_requested.emit(affected_bead_info, false)
								BeadEvents.bead_charm_highlight_toggle_requested.emit(affected_bead_info, false)
								if sand is BeadMaterial:
									sand.toggle_highlight(false)
								if charm is BeadMaterial:
									charm.toggle_highlight(false)
						#else:
							#fail_sound.play()
						
				# Score customer effect(s), as applicable
				if customer_display.customer_info != null:
					for customer_effect in CustomerInfo.EffectType.values():
						var customer_bonus := customer_display.customer_info.calculate_bonus(bead_info, customer_effect)
						if customer_bonus > 0:
							if customer_display.customer_info.sand_material != SandMaterialInfo.SandColor.COLORLESS:
								bead.toggle_color_highlight(true)
							if customer_display.customer_info.special_material != SpecialMaterialInfo.SpecialType.BASIC:
								bead.toggle_charm_highlight(true)
							customer_display.toggle_highlight(true)
							customer_display.set_happy()
							match customer_effect:
								CustomerInfo.EffectType.POINTS:
									set_points(points + customer_bonus)
								CustomerInfo.EffectType.MULT:
									set_mult(mult + customer_bonus)
								CustomerInfo.EffectType.VOUCHERS:
									set_vouchers(vouchers + customer_bonus)
							await get_tree().create_timer(highlight_timeout*2).timeout
							bead.toggle_color_highlight(false)
							bead.toggle_charm_highlight(false)
							customer_display.toggle_highlight(false)
							customer_display.set_idle()
				
				scoring_sound = null
				set_points(bead_info.calculate_points(bead_array_info) * bead_info.calculate_base_multiplier(bead_array_info) + customer_display.customer_info.calculate_bonus(bead_info, CustomerInfo.EffectType.POINTS))
				set_mult(bead_info.calculate_mult(bead_array_info) * bead_info.calculate_base_multiplier(bead_array_info) + customer_display.customer_info.calculate_bonus(bead_info, CustomerInfo.EffectType.MULT))
				set_vouchers(bead_info.calculate_vouchers(bead_array_info) + customer_display.customer_info.calculate_bonus(bead_info, CustomerInfo.EffectType.VOUCHERS))
				check_wombo()
				complete_bead_scoring()
				unlift_bead()

func lift_bead():
	animation_player.play("lift_bead", -1, 6.0)

func unlift_bead():
	animation_player.play("lift_bead", -1, -6.0, true)

func complete_bead_scoring():
	ScoringEvents.bead_scored.emit(points, mult, vouchers)

func toggle_scoring_visibility(is_hidden: bool):
	hide_scoring = is_hidden
	value_info.visible = not hide_scoring
	ability_info.visible = not hide_scoring
