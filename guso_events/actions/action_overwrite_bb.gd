@tool
extends GusoAction
class_name GusoOverwriteAction

@export var bb_update:GusoBB

var _bb:GusoBB
func setup(bb:GusoBB) -> void:
	_bb = bb

func execute() -> int:
	_bb.merge(bb_update)
	return 0

func is_with_choise() -> bool:
	return 0

func _to_string() -> String:
	return "Overwrite: " + str(bb_update)
