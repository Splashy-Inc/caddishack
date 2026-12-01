extends Resource

class_name CustomerInfo

@export var name : String
@export var sprite_frames : SpriteFrames
@export var sand_material : SandMaterialInfo.SandColor
@export var special_material : SpecialMaterialInfo.SpecialType
@export var effect := {
	EffectType.POINTS: 0,
	EffectType.MULT: 0,
	EffectType.VOUCHERS: 0,
} as Dictionary[EffectType, int]

enum EffectType {
	POINTS,
	MULT,
	VOUCHERS,
}

const DESCRIPTION_TEMPLATE := "Gives {effect_amount} {effect_type} to each bead with {effect_materials}. "

const STRING_VARIABLES := ["{effect_amount}", "{effect_type}", "{effect_materials}"]

func calculate_bonus(bead_info: BeadInfo, effect_type: EffectType) -> int:
	var bonus := 0
	var is_match := true
	if sand_material != SandMaterialInfo.SandColor.COLORLESS and not sand_material in bead_info.sand.colors:
		is_match = false
	if special_material != SpecialMaterialInfo.SpecialType.BASIC and not special_material == bead_info.special.type:
		is_match = false
	
	if is_match:
		bonus += effect[effect_type]
	return bonus

func get_description() -> String:
	var description := DESCRIPTION_TEMPLATE
	var regex = RegEx.new()
	
	for variable in STRING_VARIABLES:
		regex.compile(variable)
		var text := ""
		match variable:
			"{effect_amount}":
				for type in EffectType.values():
					if effect[type] > 0:
						text = "+" + str(effect[type])
					elif effect[type] < 0:
						text = "-" + str(effect[type])
			"{effect_type}":
				for type in EffectType.values():
					if effect[type] != 0:
						text = str(EffectType.keys()[type])
			"{effect_materials}":
				if sand_material != SandMaterialInfo.SandColor.COLORLESS:
					text = "a " + str(SandMaterialInfo.SandColor.keys()[sand_material]) + " sand"
				
				if text != "":
					text += ", and "
				
				if special_material != SpecialMaterialInfo.SpecialType.BASIC:
					text += "a " + str(SpecialMaterialInfo.SpecialType.keys()[special_material]) + " charm"
		description = regex.sub(description, text, true)
	
	return description
