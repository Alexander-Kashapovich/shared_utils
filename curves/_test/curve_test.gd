@tool
extends Node2D

@export var bezier:BezieCurve

var p:float
var mx:float = 0.4

func _process(delta: float) -> void:
	if bezier:
		p += delta
		p = wrapf(p + delta,0,mx)
		bezier.upd_target($P.position)
		queue_redraw()

func _draw() -> void:
	var pt = bezier.sample(p/mx)
	draw_circle(pt,10,Color.WHITE)
	for p in bezier.get_inters():
		draw_circle(p,5,Color.RED)
