@tool
extends DiaProjectile
class_name DiaChainProjectile
## Physic projectile. Collect targets in area

@export var speed:float = 500
@export var max_radius:float = 200
@export var jumps:int = 3
@export var time:float = 0.2

@export var only_unique:bool = 0
@export var random:bool = 1
var _hashes:PackedInt64Array

var target_point:Vector2
var _timer:Timer

@onready var rect:ColorRect = $R

var _cur_point:Vector2

func _ready() -> void:
	set_process(0)
	_timer = Timer.new()
	_timer.timeout.connect(timeout)
	add_child(_timer)

func start(c:DiaExecCtx) -> void:
	ctx = c
	_cur_point = c.get_start_cast()
	_start()

func _start() -> void:
	ctx.target.died.connect(on_target_died,CONNECT_ONE_SHOT)
	
	target_point = ctx.target.get_current_apply_point()
	
	global_position = _cur_point
	var vec:Vector2 = target_point - global_position
	var l:float = vec.length()
	var angle:float = vec.angle()
	rect.rotation = angle
	rect.size.x = l
	
	_timer.wait_time = time
	_timer.start()

func timeout() -> void:
	ctx.target.died.disconnect(on_target_died)
	target_reached.emit(ctx)
	_find_next()

func on_target_died() -> void:
	_find_next()

func finish() -> void:
	queue_free()

func _find_next() -> void:
	if jumps == 0:
		finish()
		return
	
	var cands := get_targets(ctx)

	var cl = null
	var l:float = INF
	
	if random:
		var cands_i := range(cands.size())
		cands_i.shuffle()
		while not cands_i.is_empty():
			var id = cands_i.pop_back()
			var cand = cands[id]
			if not hash(cand) in _hashes:
				cl = cand
				break
	else:
		for c in cands:
			if hash(c) in _hashes:
				continue
			var le = c.get_current_apply_point()
			var dist = le.distance_squared_to(_cur_point)
			if dist < l:
				l = dist
				cl = c
	
	if not cl:
		finish()
		return
	if only_unique:
		_hashes.append(hash(cl))
	_cur_point = target_point
	ctx = ctx.with_target(cl)
	_start()
	jumps -= 1
	
func get_targets(ctx:DiaExecCtx) -> Array[DiaUnitAdapt]:
	var q := PhysicsShapeQueryParameters2D.new()
	q.collide_with_areas = 1
	q.collide_with_bodies = 0
	q.transform = Transform2D(0,ctx.get_start_aim())
	
	var c = CircleShape2D.new()
	c.radius = max_radius
	q.shape = c
	
	var res:Array[DiaUnitAdapt]
	var bds = ctx.target.get_fx_root().get_world_2d().direct_space_state.intersect_shape(q)
	for b in bds:
		if b.collider is DiaAOECollider:
			res.append(b.collider.get_adapter())
		
	return res
