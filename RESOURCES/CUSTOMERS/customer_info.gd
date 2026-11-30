extends Resource

class_name CustomerInfo

@export var name : String
@export var sprite_frames : SpriteFrames
@export var materials : Array[MaterialInfo]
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
	for material in materials:
		if material is SandMaterialInfo:
			for color in material.colors:
				if not color in bead_info.sand.colors:
					is_match = false
					break
		elif material is SpecialMaterialInfo:
			if material.type != bead_info.special.type:
				is_match = false
				break
	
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
				var bonus = 0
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
				for material in materials:
					var new_text = ""
					if material is SandMaterialInfo:
						new_text = "a " + str(SandMaterialInfo.SandColor.keys()[material.colors.front()]) + " sand"
					elif material is SpecialMaterialInfo:
						new_text = "a " + str(SpecialMaterialInfo.SpecialType.keys()[material.type]) + " charm"
					
					if text == "":
						text = new_text
					else:
						text += ", and " + new_text
		description = regex.sub(description, text, true)
	
	return description
