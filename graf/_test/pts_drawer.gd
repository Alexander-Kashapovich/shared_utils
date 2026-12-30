@tool
extends Node2D
class_name DBGPtsDrawer

var pts:PackedVector2Array
func draw(_pts:PackedVector2Array) -> void:
	pts = _pts
	queue_redraw()

func _draw() -> void:
	for p in pts:
		draw_circle(p,4,Color.BLACK)
		draw_circle(p,2,Color.RED)
