@tool
extends Node2D
class_name ArcDrawer

@export var size:float = 40
@export var wide:float = 10

@export var p:float = 0.3

@export var start:float = 0 * PI

var _pts:int = 32
func set_val(val:float) -> void:
	p = val
	queue_redraw()

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	draw_arc(Vector2.ZERO,size,start,(start + TAU),_pts,Color.ANTIQUE_WHITE,wide + 1)
	draw_arc(Vector2.ZERO,size,start,(start + TAU) * p,_pts,Color.REBECCA_PURPLE,wide)
	
