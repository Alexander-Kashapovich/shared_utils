extends Node2D

@export var navo:Navo_Comp

func _ready() -> void:
	navo.new_path.connect(queue_redraw)

func _draw() -> void:
	var pts = navo._res.path.duplicate()
	for i in pts.size():
		pts[i] = pts[i] - global_position
	if pts.size() > 2:
		draw_polyline(pts,Color.BLACK,4)
