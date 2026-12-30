@tool
extends GusoBBItemUtil
class_name GusoBBFloat

@export var data:float

func get_item() -> Variant:
	return data

func _to_string() -> String:
	return str(data).pad_decimals(2)
