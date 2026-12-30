extends Node
class_name ReloadTimer

var _prop:UnitProperty

signal timeout
signal modified

var _done:bool = 1

func _ready() -> void:
	set_process(0)
	_prop = UnitProperty.new()
	_prop.full.connect(_timeout)

func start(val:float) -> void:
	_prop.drain()
	_prop.set_max(val)
	set_process(1)
	_done = 0

func stop() -> void:
	set_process(0)

func _timeout() -> void:
	stop()
	_done = 1
	timeout.emit()
	
func add_time(val:float) -> void:
	_prop.max_val += val
	if not is_active():
		set_process(1)

func is_done() -> bool:
	return _done

func is_active() -> bool:
	return is_processing()

func percentage() -> float:
	return _prop.percentage()

func _process(delta: float) -> void:
	_prop.process(delta)
	modified.emit()
