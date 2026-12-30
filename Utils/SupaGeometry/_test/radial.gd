@tool
extends Control
class_name DBGSupaRadialTest

@export var r:float = 128
@export var rmin:float = 64
@export var sectors:int = 12

@export var from:Node2D
@export var to:Node2D

#func _process(delta: float) -> void:
	#if Engine.get_frames_drawn() % 10 == 0:
		#queue_redraw()

func _draw() -> void:
	var dirs:PackedVector2Array
	dirs = SupaGeometry.circle_dirs(sectors,(TAU / sectors) / 2)
	var borders:PackedVector2Array
	borders = SupaGeometry.circle_dirs(sectors)
	
	var p = to.position
	var fro = from.position
	var sec = SupaGeometry.donut_sector(p,fro,sectors,r,rmin)
	
	draw_circle(fro,r,Color.BLACK,0)
	draw_circle(fro,rmin,Color.BLACK,0)
	for dir in dirs.size():
		var d = borders[dir]
		if dir == sec and sec != -1:
			draw_circle(fro + dirs[dir] * 50,5,Color.ANTIQUE_WHITE)
		draw_line(
			fro + d * rmin,
			fro + d * r,
			Color.ALICE_BLUE)
