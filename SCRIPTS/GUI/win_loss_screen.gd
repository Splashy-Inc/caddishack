extends PanelContainer

@onready var title: Label = $MenuContent/Title

func _ready() -> void:
	title.text = "You only made it " + str(RunEvents.run_info.quotas.size()) + " days..."
