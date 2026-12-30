extends Resource
class_name DiaExecCtx

var _c:DiaUnitAdapt
var _t:DiaUnitAdapt

var _start:Vector2
var _aim:Vector2

func _init(c:DiaUnitAdapt,t:DiaUnitAdapt = null,p:Vector2 = Vector2.ZERO) -> void:
	setup(c,t,p)

func setup(c:DiaUnitAdapt,t:DiaUnitAdapt,p:Vector2 = Vector2.ZERO) -> void:
	_c = c
	_t = t
	_start = c.get_current_cast_point()
	_aim = t.get_current_apply_point() if t else p

func with_target(t:DiaUnitAdapt) -> DiaExecCtx:
	return DiaExecCtx.new(_c,t)

func get_start_cast() -> Vector2:return _start
func get_start_aim() -> Vector2:return _aim

func dia_get_caster() -> DiaUnitAdapt:return _c
func dia_get_target() -> DiaUnitAdapt:return _t
