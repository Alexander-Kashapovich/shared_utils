@tool
extends Control
class_name GUIRadarMinimap

var units:Array[Unit]
var platforms:Array[StaticBody2D]
var pass_platforms:Array[PassPlatform]

var hero:Hero

var _scale_factor: float = -1.0
var r:float
@onready
var _timer:Timer = $Timer

func _ready() -> void:
	set_notify_transform(1)
	_upd()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		_upd()

func _upd() -> void:
	queue_redraw()

func init(_hero:Hero,radar:Radar) -> void:
	r = min(size.x,size.y) * 0.5
	_scale_factor = radar.get_r() / r
	hero = _hero
	radar.observed.connect(on_observed)
	radar.exited.connect(on_exited)
	_timer.timeout.connect(queue_redraw)

func on_observed(b:PhysicsBody2D) -> void:
	if b is PassPlatform: pass_platforms.append(b)
	elif b is Unit: 		units.append(b)
	elif b is StaticBody2D:		platforms.append(b)

func on_exited(b:PhysicsBody2D) -> void:
	if b is PassPlatform: pass_platforms.erase(b)
	elif b is Unit: 		units.erase(b)
	elif b is StaticBody2D:		platforms.erase(b)

func _draw() -> void:
	#center
	var c := size * 0.5
	var height:Vector2 = Vector2(0,-10)
	
	var rect := get_rect()
	rect.position *= 0
	draw_rect(rect.grow(2),Color.BLACK)
	draw_rect(rect,Color.GRAY)
	draw_circle(c,r,Color.WHITE,0,2)
		
	for pl:StaticBody2D in platforms:
		_draw_common_shapes(pl)
		
	for ppl in pass_platforms:
		var start:Vector2 = (hero.to_local(ppl.global_position) + ppl.shape.a) / _scale_factor
		var end:Vector2 = (hero.to_local(ppl.global_position) + ppl.shape.b) / _scale_factor
		
		start = SupaGeometry.clamp_in_rect(start,rect) + c
		end = SupaGeometry.clamp_in_rect(end,rect) + c
		
		draw_dashed_line(start,end,Color.BLUE,3)

	for u in units:
		var p := hero.to_local(u.global_position) / _scale_factor
		draw_circle(p + c,4,Color.RED)
	
	#hero
	draw_circle(c + height,3,Color.DEEP_SKY_BLUE)

func _draw_common_shapes(pl:StaticBody2D) -> void:
	var c := size * 0.5
	var rid := pl.get_rid()
	var rect := get_rect()
	rect.position *= 0
	var n := PhysicsServer2D.body_get_shape_count(rid)

	for i in range(n):
		var srid := PhysicsServer2D.body_get_shape(rid, i)
		var xf := pl.global_transform * PhysicsServer2D.body_get_shape_transform(rid, i)
		var center := hero.to_local(xf.origin) / _scale_factor

		match PhysicsServer2D.shape_get_type(srid):
			PhysicsServer2D.SHAPE_RECTANGLE:
				var half: Vector2 = PhysicsServer2D.shape_get_data(srid)
				var pts := PackedVector2Array([
					Vector2(-half.x, -half.y),
					Vector2( half.x, -half.y),
					Vector2( half.x,  half.y),
					Vector2(-half.x,  half.y),
				])

				for j in pts.size():
					var p := hero.to_local(xf * pts[j]) / _scale_factor + c
					pts[j] = SupaGeometry.clamp_in_rect(p,rect)
					
				SupaGeometry.lock_polyline(pts)
				draw_polyline(pts, Color.BLACK, 2.0)

			PhysicsServer2D.SHAPE_CIRCLE:
				if center.distance_squared_to(Vector2.ZERO) < r * r:
					var radius: float = PhysicsServer2D.shape_get_data(srid) / _scale_factor
					draw_circle(center + c, radius, Color.BLACK,0,2)
