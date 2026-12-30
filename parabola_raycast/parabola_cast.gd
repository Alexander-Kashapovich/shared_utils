@tool
extends Node2D
class_name ParabolaCast

@export_flags_2d_physics var _collision_mask:int

##Speed along dir
@export_range(0,1e4,10) var a:float = 900

##Gravity along gravity dir
@export_range(0,1e4,10) var _gravity:float = 980

@export_range(0,360,1) var _gravity_dir:float = 0:
	set(val):
		_gravity_dir = val
		gravity_dir = Vector2.DOWN.rotated(deg_to_rad(val))

@export var seconds:float = 1.0

@export_group("utils")
@export var dir:Vector2
@export var gravity_dir:Vector2
@export var _sampling:int = 32

##Last point is collider if match
var _predict_pts:PackedVector2Array

var _target_n:Vector2 = Vector2.INF
var _collider:CollisionObject2D

var _query:PhysicsRayQueryParameters2D

signal enabled
signal disabled
signal collided
signal uncollided

func set_speed(val:float) -> void:a = val
func set_gravity(val:float) -> void:_gravity = val

func _ready() -> void:
	_query = PhysicsRayQueryParameters2D.new()
	set_mask(_collision_mask)
	on()

func off() -> void:
	set_physics_process(0)
	disabled.emit()

func on() -> void:
	set_physics_process(1)
	enabled.emit()

func is_enabled() -> bool:
	return is_physics_processing()

func is_collide() -> bool:
	return _target_n.is_finite()

func set_mask(val:int) -> void:
	_collision_mask = val
	_query.collision_mask = val

func get_collider() -> CollisionObject2D:
	return _collider

func get_colliding_point() -> Vector2:
	return _predict_pts[_predict_pts.size() - 1]

#global
func _sample(t: float) -> Vector2:
	var g_local := gravity_dir.rotated(-global_rotation) * _gravity
	var p := Vector2.RIGHT * a * t + 0.5 * g_local * t * t
	return global_transform * p

func _physics_process(delta: float) -> void:
	_upd_predict()

func _upd_predict() -> void:
	var s:PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	
	var is_prev_collided:= is_collide()
	
	_predict_pts.clear()
	_target_n = Vector2.INF
	_collider = null

	var prev:Vector2 = _sample(0)
	_predict_pts.append(prev)
	
	for i in int(_sampling * seconds):
		var cur:Vector2 = _sample(float(i + 1)/_sampling)
		_query.from = prev
		_query.to = cur
		var coll = s.intersect_ray(_query)
		#next
		if coll.is_empty():
			prev = cur
			_predict_pts.append(cur)
		#match
		else:
			_predict_pts.append(coll.position)
			_target_n = coll.normal
			if not is_prev_collided:
				collided.emit()
			return
	
	if is_prev_collided:
		uncollided.emit()
