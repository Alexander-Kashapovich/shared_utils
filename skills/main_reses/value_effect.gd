@abstract
@tool
extends Resource
class_name DiaSkillValueEffect

@export_group("Evaluting")
## Added to total value
@export var bonus_value:float = 0
var _base_value:float = -INF

## Must be called once in spawner
func base_evaluate() -> float:
	_base_value = _base_evaluate()
	_base_value += bonus_value
	return _base_value

@abstract 
func _base_evaluate() -> float

func get_value() -> float:
	assert(_base_value != -INF,"FORGOT SETUP")
	return _base_value
	
@abstract
func execute(c:DiaExecCtx) -> void
