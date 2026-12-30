@abstract
@tool
extends Node
class_name GusoEventFrame

signal finished(result:int)

static func get_required_keys() -> PackedStringArray:
	return []

static func get_results() -> PackedStringArray:
	return ["FORGOT RESULT KEYS"]

@abstract
func setup(bb:GusoBB,map:Dictionary[String,String]) -> void

@abstract
func start() -> void

func _finish(result:int) -> void:
	finished.emit(result)
	queue_free()
