extends Timer
class_name Navo_Comp

#one for all pawns
var _tsq:float = 25 * 25

@export var unit:Node2D
@export_flags_2d_navigation var layers:int
var _target:Vector2

var _params:NavigationPathQueryParameters2D = NavigationPathQueryParameters2D.new()
var _res: NavigationPathQueryResult2D = NavigationPathQueryResult2D.new()

signal target_reached
signal new_path

func _ready() -> void:
	_params.map = NavigationServer2D.get_maps().front()
	timeout.connect(_upd)
	_params.navigation_layers = layers

func set_target_manual(v:Vector2) -> void:
	_target = v
	#_upd()

func move_target(u:Node2D) -> void:
	_target = u.global_position
	
func set_new_target(u:Node2D) -> void:
	_target = u.global_position
	_upd()

var is_calc:bool = 0
func _upd() -> void:
	is_calc = 0
	_params.start_position = unit.global_position
	_params.target_position = _target
	NavigationServer2D.query_path(
		_params,
		_res,
		_path_calculated
	)

func _path_calculated() -> void:
	is_calc = 1
	#assert(_res.path_length > 0.0)
	new_path.emit()

##path size always >= 2 [pos,...,dest]
func get_next_point() -> Vector2:
	#rework to NV.map_get_path
	
	var next = _res.path[1]
	if _res.path.size() == 2:
		if (next.distance_squared_to(unit.global_position) < _tsq):
			target_reached.emit()
	else:
		if (
			(unit.global_position - next).length_squared() < _tsq
			):
			var tmp = _res.path.duplicate()
			tmp.remove_at(1)
			_res.path = tmp
			return _res.path[1]
	return next

func get_next_point_dir() -> Vector2:
	return (get_next_point() - unit.global_position).normalized()

func off() -> void:
	stop()

func on() -> void:
	assert(layers != 0)
	_upd()
	start()

func is_active() -> bool:return !is_stopped()
