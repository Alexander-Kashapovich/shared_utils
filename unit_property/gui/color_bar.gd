@tool
extends UnitPropertyBarBase
class_name UnitColoreBar

@export var grad:Gradient
@export var node:CanvasItem

var _p:float = 0.3

func _set_cur(new_val:float) -> void:
	_cur = new_val
	_p = new_val / _max_val
	node.modulate = grad.sample(_p)
