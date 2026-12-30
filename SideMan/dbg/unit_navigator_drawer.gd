@tool
extends Node2D

@export var nav:UnitNavigator

func _ready() -> void:
	nav.next_point.connect(func(_x:Variant)->void:queue_redraw())

func _draw() -> void:
	var pts := nav._res.path.duplicate()
	if pts.is_empty():
		draw_circle(Vector2.ZERO,10,Color.RED)
	else:
		for i in pts.size():
			pts[i] = nav.unit.to_local(pts[i])
		draw_polyline(pts,Color.RED,2)
