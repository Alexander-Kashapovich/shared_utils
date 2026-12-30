@tool
extends Polygon2D
class_name DBGSupaPolyTest

@export_range(1e-2,1,1e-2) var dt:float = 1e-2
@export_range(1e-2,1,1e-2) var mu:float = 1e-2
@export_range(1,5,1) var iters:int = 1

#func _process(delta: float) -> void:
	#if Engine.get_frames_drawn() % 5 == 0:
		#queue_redraw()

func _draw() -> void:
	var pts = polygon.duplicate()
	SupaGeometry.smooth_polygon(pts,dt,mu,iters)
	pts = SupaGeometry.resample_polygon_length(pts,SupaGeometry.average_len(pts))
	SupaGeometry.lock_polyline(pts)
	draw_polyline(pts,Color.RED,5)
	for p in pts:draw_circle(p,5,Color.BLACK)
