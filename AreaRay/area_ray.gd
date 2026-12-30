@tool
extends Node2D
class_name AreaRay2D
##Only with one closest body

@export var _r:float
@export_flags_2d_physics var _mask:int
@export_flags_2d_physics var _mask_to_find:int

signal entered(who:PhysicsBody2D)
signal exited(who:PhysicsBody2D)

var _ps:Dictionary[Vector2,bool]

var _area:Area2D
var _query := PhysicsRayQueryParameters2D.new()

var _candidates:Dictionary[PhysicsBody2D,bool]

func set_mask(mask:int,find:int) -> void:
	_mask = mask
	_mask_to_find = find
	_area.collision_mask = mask | find
	_query.collision_mask = mask | find

func set_r(r:float) -> void:
	_r = r
	_area.get_child(0).shape.radius = r
	queue_redraw()

func _ready() -> void:
	_area = Area2D.new()
	_area.monitorable = 0
	_area.collision_layer = 0
	var shape := CircleShape2D.new()
	var col := CollisionShape2D.new()
	col.shape = shape
	_area.add_child(col)
	add_child(_area)
	
	set_physics_process(0)
	
	_query.hit_from_inside = 1
	
	_area.body_entered.connect(_in_area_enter)
	_area.body_exited.connect(_in_area_exit)
	set_r(_r)
	set_mask(_mask,_mask_to_find)

func _physics_process(_delta: float) -> void:
	_ps.clear()
	_query.from = global_position
	for cand in _candidates:
		_check_coll(cand)
	queue_redraw()


func _check_coll(with:PhysicsBody2D) -> void:
	var s: = get_world_2d().direct_space_state
	#!!!!!!!!!!!!1height
	_query.to = with.global_position + Vector2(0,-25)
	var res := s.intersect_ray(_query)
	if res and res.collider.collision_layer & _mask_to_find:
		_ps[to_local(res.position)] = 1
		if not _candidates[with]:
			entered.emit(with)
			_candidates[with] = 1
	else:
		_ps[to_local(with.global_position + Vector2(0,-25))] = 0
		if _candidates[with]:
			exited.emit(with)
			_candidates[with] = 0
		
func _in_area_enter(who:PhysicsBody2D) -> void:
	if _candidates.is_empty():
		set_physics_process(1)
	_candidates[who] = 0

func _in_area_exit(who:PhysicsBody2D) -> void:
	if _candidates[who]:
		exited.emit(who)
	_candidates.erase(who)

	if _candidates.is_empty():
		set_physics_process(0)

func _draw() -> void:
	draw_circle(Vector2.ZERO,_r,Color.DARK_BLUE,0,)
	draw_circle(Vector2.ZERO,_r,Color(Color.DARK_BLUE,0.3))
	for p in _ps:
		draw_line(
			Vector2.ZERO,
			p,
			Color.RED if _ps[p] else Color.CYAN,
			2
			)
