@tool
extends Node2D
class_name ParabolaDrawer

@export var parabola:ParabolaCast
@export var norm_col:Color = Color(Color.AQUA,0.8)
@export var coll_col:Color = Color(Color.CRIMSON,0.8)
@export_range(0,1,1e-4) var edge_alpha:float = 1.0

var col:Color
func _ready() -> void:
	parabola.enabled.connect(set_enabled.bind(1))
	parabola.disabled.connect(set_enabled.bind(0))
	
	col = coll_col if parabola.is_collide() else norm_col
	parabola.collided.connect(func():col = coll_col)
	parabola.uncollided.connect(func():col = norm_col)
	set_physics_process(parabola.is_enabled())

func set_enabled(val:bool) -> void:
	set_physics_process(val)
	set_visible(val)

func _physics_process(delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var pts:PackedVector2Array
	pts.resize(parabola._predict_pts.size())
	if pts.is_empty():return
	for i in parabola._predict_pts.size():
		pts[i] = to_local(parabola._predict_pts[i])
		
	draw_polyline_colors(
		pts,
		Utils.gradient(
			col,Color(col,edge_alpha),pts.size()),
		2)
	
	if not parabola.is_collide(): return
	#orthogonal plane
	var hit: Vector2 = parabola.get_colliding_point()
	var ort: Vector2 = parabola._target_n.orthogonal() * 50.0
	draw_line(to_local(hit + ort), to_local(hit - ort), col, 2)
