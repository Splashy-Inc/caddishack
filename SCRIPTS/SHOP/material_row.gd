extends HBoxContainer

@export var material_type : MaterialInfo

@onready var minus: VoucherButton = $Minus
@onready var plus: VoucherButton = $Plus
@onready var texture_progress_bar: TextureProgressBar = $AspectRatioContainer/TextureProgressBar

func _ready() -> void:
	RunEvents.material_weight_updated.connect(_on_material_weight_updated)
	if material_type is SandMaterialInfo:
		texture_progress_bar.value = RunEvents.run_info.sand_weights[material_type.colors.front()]
	elif material_type is SpecialMaterialInfo:
		texture_progress_bar.value = RunEvents.run_info.charm_weights[material_type.type]

func _on_material_weight_updated(material_info: MaterialInfo, new_weight: int):
	if material_type is SandMaterialInfo:
		texture_progress_bar.value = RunEvents.run_info.sand_weights[material_type.colors.front()]
	elif material_type is SpecialMaterialInfo:
		texture_progress_bar.value = RunEvents.run_info.charm_weights[material_type.type]
