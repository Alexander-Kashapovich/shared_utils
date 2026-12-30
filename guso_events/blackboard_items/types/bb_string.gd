@tool
extends GusoBBItemUtil
class_name GusoBBString

@export var data:String

func get_item() -> Variant:
	return data

func _to_string() -> String:
	return data
