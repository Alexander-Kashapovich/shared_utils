@tool
extends DiaSkill
class_name DiaAiSkill

@export_group("Evaluating")
@export var on_ally: bool = false
@export var on_self: bool = false
@export var _bonus_value: float = 0
@export var evaluators: Array[TestCastEvaluator]
@export var selectors: Array[TestCastSelector]

var _base_value: float = -INF

## Once. In spawner
func base_evaluate() -> float:
	#_base_value = DiaEvaluator.evaluate(_provider) + _bonus_value
	return _base_value

func get_value() -> float:
	assert(_base_value != -INF)
	return _base_value

func evaluate(ctx: DiaExecCtx) -> float:
	var res := get_value()
	for evaluator in evaluators:
		res += evaluator.exec(ctx)
	return res

func select(ctx: DiaExecCtx) -> bool:
	for selector in selectors:
		if not selector.exec(ctx):
			return false
	return true
