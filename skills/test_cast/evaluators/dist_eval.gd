extends TestCastEvaluator
class_name DistanceEvaluator
## Per every 100px +- value

@export var is_greater:bool = 1

func exec(ctx:DiaExecCtx) -> float:
	var a: = ctx.caster.get_current_cast_point()
	var b: = ctx.target.get_current_apply_point()
	var dist: = a.distance_to(b)
	var sign:int = (2 * int(is_greater) - 1)
	return sign  *  dist/100 * value
