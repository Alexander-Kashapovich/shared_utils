@tool
extends GusoBBItemUtil
class_name GusoBBInt

@export var data:int

func get_item() -> Variant:
	return data

func _to_string() -> String:
	return str(data)
