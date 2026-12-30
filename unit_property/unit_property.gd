extends Resource
class_name UnitProperty

@export var _max:float = 100
var _val:float

signal modified(val:float)
signal max_modified(val:float)
signal out
signal full

##CONST-----------
func has(amount:float) -> bool:
	return 1 if (_val - amount) >= 0 else 0

func shall_overload(amount:float) -> bool:
	return 1 if (_val + amount) > _max else 0
	
func is_empty() -> bool:
	return _val == 0

func is_full() -> bool:
	return _val == _max
 
func percentage() -> float:
	return _val/_max

func left() -> float:
	return _val
func capacity() -> float:
	return _max

func missing() -> float:
	return _max - _val

##MUTABLE-----------
func fill() -> void:
	_val = _max
	modified.emit(_val)
	full.emit()

func fill_p(p:float) -> void:
	_val = _max * p
	modified.emit(_val)
	if p == 1.0:
		full.emit()

func drain() -> float:
	var was := _val
	_val = 0.0
	modified.emit(_val)
	out.emit()
	return was

func process(amount:float) -> void:
	_val += amount
	if _val >= _max:
		_val = _max
		full.emit()
	elif _val <= 0:
		_val = 0
		out.emit()
	modified.emit(_val)

func process_by_cur_part(part:float) -> void:
	process(_val * part)
func process_by_max_part(part:float) -> void:
	process(_max * part)

func process_get_overflow(amount:float) -> float:
	var res:float = 0
	_val += amount
	if _val >= _max:
		res = _val - _max
		_val = _max
		full.emit()
	elif _val <= 0:
		res = _val
		_val = 0
		out.emit()
	modified.emit(_val)
	return res

func process_get_over_by_cur_part(part:float) -> float:
	return process_get_overflow(_val * part)
func process_get_over_by_max_part(part:float) -> float:
	return process_get_overflow(_max * part)

func process_get_applied(amount:float) -> float:
	return amount - process_get_overflow(amount)
func process_get_applied_by_cur_part(part:float) -> float:
	return process_get_applied(_val * part)
func process_get_applied_by_max_part(part:float) -> float:
	return process_get_applied(_max * part)

func set_max(val:float) -> void:
	if val < _max:
		_max = val
		_val = _max
		modified.emit(_val)
	else:
		_max = val
	max_modified.emit(_max)

func expand_max(val:float) -> void:
	var p = percentage()
	_max = val
	_val = _max * p
	modified.emit(_val)
	max_modified.emit(_max)

func expand_max_p(val:float) -> void:
	var p = percentage()
	_max *= val
	_val = _max * p
	modified.emit(_val)
	max_modified.emit(_max)
