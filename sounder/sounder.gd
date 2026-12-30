extends Node2D
class_name Sounder

@export var r:float = 2048
@export_flags_2d_physics var mask:int
@export_flags_2d_physics var mask_exclude:int
@export var _rays:int = 24

@onready var timer: Timer = $Timer

var _query:PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.new()
var _pts:PackedVector2Array
var _marked:PackedByteArray

signal new_echo(pts:PackedVector2Array)
signal r_modyfied(val:float)

func _ready() -> void:
	timer.timeout.connect(_upd)
	_query.collision_mask = mask
	_query.collide_with_bodies = 1
	_query.collide_with_areas = 0 
	_query.hit_from_inside = 1
	_pts.resize(get_pts_count())
	_marked.resize(get_pts_count())
	
	_order = Utils.shuffle(range(_rays),randi())

func get_pts_count() -> int:
	#ray * 2 if n-planes
	return _rays

func _upd() -> void:
	#_calc_echo_pts()
	_calc_echo_pts_phased()
	#_calc_echo_pts_planes()
	new_echo.emit(_pts,_marked)

func _calc_echo_pts() -> void:
	var s := get_world_2d().direct_space_state
	_marked.fill(0)
	
	for i in _rays:
		_query.from = global_position
		_query.exclude = []
		_query.to = _query.from + _n_target(i)
		
		var res:Dictionary = s.intersect_ray(_query)
		
		if res:
			if res.collider.collision_layer & mask_exclude:
				_marked[i] = 1
				_query.exclude = [res.rid]
				_query.from = res.position
				res = s.intersect_ray(_query)
		
		var p:Vector2 = res.position if res else _query.to
			
		_pts[i] = p

var phase:int = 0
var count_per_phase:int = 16
var _order:PackedInt32Array

func _calc_echo_pts_phased() -> void:
	var s := get_world_2d().direct_space_state
	_marked.fill(0)
	
	for ii in count_per_phase:
		var i:int = _order[phase + ii]
		_query.from = global_position
		_query.exclude = []
		_query.to = _query.from + _n_target(i)
			
		var res:Dictionary = s.intersect_ray(_query)
			
		if res:
			if res.collider.collision_layer & mask_exclude:
				_marked[i] = 1
				_query.exclude = [res.rid]
				_query.from = res.position
				res = s.intersect_ray(_query)
			
		_pts[i] = res.position if res else _query.to

	phase = wrapi(phase + count_per_phase,0, _rays)

func _n_target(n:int) -> Vector2:
	return Vector2.RIGHT.rotated(float(n) /(_rays) *  TAU) * r

##!!!!if n-planes
func _calc_echo_pts_planes() -> void:
	var s := get_world_2d().direct_space_state
	_marked.fill(0)
	
	for i in _rays:
		_query.from = global_position
		_query.exclude = []
		_query.to = _query.from + Vector2.RIGHT.rotated(float(i) /(_rays - 1) *  TAU) * r
		
		var res:Dictionary = s.intersect_ray(_query)
		
		if res:
			if res.collider.collision_layer & mask_exclude:
				_marked[i*2] = 1
				_marked[i*2 + 1] = 1
				_query.exclude = [res.rid]
				_query.from = res.position
				res = s.intersect_ray(_query)
			
		var p:Vector2 = _query.to
		var dir:Vector2 = (_query.to - global_position).normalized()
		var n:Vector2 = -dir
		var dist:float = r
		var cosinus:float = 1.0
		
		if res:
			p = res.position
			n = res.normal
			dist = (global_position - p).length()
			cosinus = abs(dir.dot(n))
			cosinus = clampf(cosinus,0.1,0.9)
		
		var l := 2 * dist * sin(PI / float(_rays)) / cosinus * 0.8
		var tng := Vector2(-n.y, n.x)
			
			
		_pts[i*2] = p + tng * l * 0.5
		_pts[i*2 + 1] = p - tng * l * 0.5
