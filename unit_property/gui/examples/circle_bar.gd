@tool
extends UnitPropertyBarBase
class_name UnitCircleBar

@export var bg:Color = Color.WHEAT
@export var main:Color = Color.BURLYWOOD

var _p:float = 0.3
var _pts:int = 32

func _set_cur(new_val:float) -> void:
	_cur = new_val
	_p = new_val / _max_val
	queue_redraw()

func _ready() -> void:
	set_notify_local_transform(1)

func _notification(what: int) -> void:
	queue_redraw()

func _draw() -> void:
	var c = size * 0.5
	var r = min(size.x,size.y) * 0.5
	draw_circle(c,r,bg)
	draw_circle(c,r * _p,main)
	
