extends Button
class_name EventDialogVisibleButton

@export var d:GusoTextBlock

func _ready() -> void:
	toggled.connect(func(x:bool) -> void:d.visible = x)
