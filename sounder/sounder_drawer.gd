@tool
extends Control
class_name GUISounderDrawer

var r:float
@export var sounder: Sounder
@onready var timer: Timer = $Timer

var _scale:float
var pts:PackedVector2Array
var pts_draw:PackedVector2Array
var marks:PackedColorArray

func _ready() -> void:
	set_notify_transform(1)
	_upd()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		_upd()

func _upd() -> void:
	r = min(size.x,size.y) * 0.5
	queue_redraw()

func setup(rad:Sounder) -> void:
	r = min(size.x,size.y)

	sounder = rad
	sounder.new_echo.connect(_cl)
	
	sounder.r_modyfied.connect(set_r)
	set_r(sounder.r)
	
	pts.resize(sounder.get_pts_count())
	marks.resize(sounder.get_pts_count())
	
	pts_draw.resize(pts.size())
	
	timer.timeout.connect(_draw_upd)

func set_r(val:float) -> void:
	_scale = val / r + 1.0

func _cl(p:PackedVector2Array,m:PackedByteArray) -> void:
	if not visible:return
	for i in p.size():
		var p1 := sounder.to_local(p[i]) / _scale
		var l := p1.length_squared()
		p1 = SupaGeometry.cut_in_circle(p1,r)
		pts[i] = p1
		
		var c := Color.CRIMSON if m[i] else Color.CYAN
		var a := 0.2 + 0.8 * (1.0 - l / (r * r))
		marks[i] = Color(c,a)
	SupaGeometry.lock_polyline(pts)
	#SupaGeometry.smooth_polygon(pts,0.7,0.3,10)

func _draw_upd() -> void:
	if not visible:return
	for i in pts_draw.size():
		pts_draw[i] = pts_draw[i].lerp(pts[i],0.09)
	queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	#if in_corner
	draw_circle(c,r + 5,Color.SKY_BLUE)
	draw_circle(c,r,Color.BLACK)
	
	draw_circle(c + Vector2.RIGHT * 3,2,Color.ALICE_BLUE)
	draw_circle(c + Vector2.LEFT * 3,2,Color.ALICE_BLUE)
	#100 - radar height
	draw_circle(c + Vector2.DOWN * 100 / _scale,2,Color.RED)
	
	if Engine.is_editor_hint():return
	
	var respts := pts_draw.duplicate()
	var rescls := marks.duplicate()
	for i in pts_draw.size():
		draw_circle(pts_draw[i] + c,1,marks[i])
	
	#draw_polyline_colors(respts,rescls)
	#for i in 5:
		#var p := float(i)/5
		#SupaGeometry.grow_poly_relative(respts,-0.1)
		#for ci in rescls.size():
			#var a: = rescls[ci].a * 0.8 + 0.2 * (1.0 - p)
			#rescls[ci].a = a
		#draw_polyline_colors(respts,rescls)
		#draw_polyline(respts,Color(Color.CYAN,0.3 + 0.7 * p))
