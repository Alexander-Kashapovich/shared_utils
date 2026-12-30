@icon("res://assets/guso_icons/diagram(4).svg")
@tool
extends GusoAction
class_name GusoActionList
##Resultes is rewrited.

@export var list:Array[GusoAction]

var _cur:int = 0
var _result:int = -1

var _bb:GusoBB

func setup(bb:GusoBB) -> void:
	_bb = bb
	_cur = 0
	_result = -1
	assert(!list.is_empty())

func execute() -> int:
	while _cur < list.size():
		var act: GusoAction = list[_cur]
		act.setup(_bb)
		_result = await act.execute()
		_cur += 1
	return _result

func is_with_choise() -> bool:
	return list.back().is_with_choise()

func get_results() -> PackedStringArray:
	return list.back().get_results() if !list.is_empty() else []

func _to_string() -> String:
	return "".join(list)
