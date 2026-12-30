extends DiaProjectile
class_name DiaCurveProjectile

@export var speed:float = 500

@export var curve:BezieCurve

@export var time:float = 1.0
var _acc:float = 0
var _factor:float = -1

func _ready() -> void:
	set_physics_process(0)
	visible = 0

func start(c:DiaExecCtx) -> void:
	ctx = c
	assert(ctx)
	c.dia_get_target().died.connect(on_target_died,CONNECT_ONE_SHOT)
	
	var v0 = c.get_start_cast()
	var v2 = c.get_start_aim()
	
	curve = BezieCurve.new()
	curve.height = 400 * randf_range(1.0,0.2)
	curve.setup_quad(v0,v2)
	curve.little_bit_randomize()
	_factor = speed / v0.distance_to(v2) * randfn(1.0,0.1)
	set_physics_process(1)
	visible = 1

func _physics_process(delta: float) -> void:
	assert(ctx)
	_acc += delta * _factor

	if _acc > time:
		finish()
		return
	
	curve.upd_target(ctx.dia_get_target().get_current_apply_point())
	
	var next := curve.sample_quad_castel(_acc/time)
	rotation = (next - global_position).angle()
	global_position = next

func on_target_died() -> void:
	queue_free()

func finish() -> void:
	assert(ctx)
	set_physics_process(0)
	target_reached.emit(ctx)
	queue_free()
