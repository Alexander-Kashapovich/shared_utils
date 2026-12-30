@tool
extends Node
class_name UnitNavigator
## check X-dir and Y-stage(doors)
## off in default

const DOOR_RADIUS:float = 50.0

@export var unit:Node2D
@export var _target:Node2D
@export_flags_2d_navigation var nav:int:
	set(val):
		nav = val
		_params.navigation_layers = nav
		
var _params:NavigationPathQueryParameters2D = NavigationPathQueryParameters2D.new()
var _res: NavigationPathQueryResult2D = NavigationPathQueryResult2D.new()

var _timer:Timer

## -1 left, 0 door, 1 right
signal next_point(dir:float)

func _ready() -> void:
	assert(NavigationServer2D.get_maps(),"FORGOT NAV REGION")
	_params.map = NavigationServer2D.get_maps().front()
	
	_timer = Timer.new()
	_timer.wait_time = 0.25
	_timer.timeout.connect(_upd)
	add_child(_timer)

func set_target(u:Node2D) -> void:
	_target = u
	_upd()

func _upd() -> void:
	_params.start_position = unit.global_position
	_params.target_position = _target.global_position
	NavigationServer2D.query_path(_params,_res)
	
	if _res.path.size() < 2: return
	
	#path[0] is current pos
	var dir:float = (_res.path[1] - unit.global_position).x
	if (
		_res.path_types[1] == NavigationPathQueryResult2D.PATH_SEGMENT_TYPE_LINK and
		abs(dir) < DOOR_RADIUS
		):
		dir = 0.0

	next_point.emit(dir)

func off() -> void:
	_timer.stop()

func on() -> void:
	_upd()
	_timer.start()

func is_active() -> bool:
	return !_timer.is_stopped()
