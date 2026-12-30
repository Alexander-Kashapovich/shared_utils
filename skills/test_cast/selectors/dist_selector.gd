extends TestCastSelector
class_name DistSelector

@export var threshold:float = 100.0
@export var is_greater:bool

func exec(ctx:DiaExecCtx) -> bool:
	var a: = ctx.caster.get_current_cast_point()
	var b: = ctx.target.get_current_apply_point()
	var dist: = a.distance_squared_to(b)
	var k:float = -1.0 + 2 * int(is_greater)
	return dist * k > threshold * threshold * k
