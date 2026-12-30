@tool
extends GusoBBItemUtil
class_name GusoBBPicture

@export var data:Texture2D

func get_item() -> Variant:
	return data

func _to_string() -> String:
	return data.resource_path.get_basename().get_file()
