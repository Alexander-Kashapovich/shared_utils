extends Resource
class_name StatCalcQuery

@export var _base:float = 0.1
var _add_f:float = 0.0
#linear
#!!!!! (ax+b)/(cx+d)
var _add_p:float = 0.0
#linear
var _mul_p:float = 1.0

var _override:float = INF
var _cur_override_priority:int = 0

var _lg:PackedStringArray

func add_flat(val:float) -> void: 
	_add_f += val
func add_percent(val:float) -> void: 
	_add_p += val
func multiply(val:float) -> void: 
	_mul_p *= val
func add_override(val:float,prior:float) -> void: 
	if prior > _cur_override_priority:
		_override = val
		_cur_override_priority = prior

func add_log(s:String) -> void:
	_lg.append(s)

func reload() -> void:
	_add_f = 0
	_add_p = 0
	_mul_p = 1
	_override = INF
	_cur_override_priority = 0
	_lg.clear()

func result() -> float:
	if is_finite(_override):
		return _override
	else:
		return _base_expr()

func lg() -> PackedStringArray:
	return _lg

func _base_expr() -> float:
	return (_base + _add_f) * (1.0 + _add_p) * _mul_p
