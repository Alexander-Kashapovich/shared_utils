extends Resource
class_name UnitStat
##Reactive. Not lazy

@export var _query:StatCalcQuery
var _res:float = INF
var __count:int = 0

signal _calculation_required(ctx:StatCalcQuery)
signal modified(val:float)

func register_mutator(handler:Callable,modifier:Signal) -> void:
	_calculation_required.connect(handler)
	modifier.connect(_query_and_calc)
	_query_and_calc()
	__count += 1

func disconnect_mutator(handler:Callable,modifier:Signal) -> void:
	_calculation_required.disconnect(handler)
	modifier.disconnect(_query_and_calc)
	_query_and_calc()
	__count -= 1

func _query_and_calc() -> void:
	_query.reload()
	_calculation_required.emit(_query)
	_res = _query.result()
	modified.emit(_res)
	Lg.lg("\n".join(_query.lg()))

func init() -> void:
	assert(!__count)
	_res = _query.result()

func get_val() -> float:
	assert(is_finite(_res),"need init")
	return _res
