extends TestCastEvaluator
class_name HPEvaluator
## value if full/0

@export var is_greater:bool = 1
@export var quad:bool = 0

func exec(ctx:DiaExecCtx) -> float:
	var sign:int = (2 * int(is_greater) - 1)
	var val:float = (
		# 1 / -1
		ctx.target.get_hp_percentage() * sign + 
		# 0 / 1
		1.0 * (1 - int(is_greater))
		)
	return (val ** (1 + int(quad))) * value
