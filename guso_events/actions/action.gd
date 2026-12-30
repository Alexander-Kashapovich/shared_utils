@icon("res://assets/guso_icons/diagram(4).svg")
@abstract
extends Resource
class_name GusoAction
## Alone func execute. State = bb_keys

@abstract
func setup(bb:GusoBB) -> void

@abstract
func execute() -> int

@abstract
func _to_string() -> String

func get_results() -> PackedStringArray:
	return ["Next"]

func is_with_choise() -> bool:
	return 1
