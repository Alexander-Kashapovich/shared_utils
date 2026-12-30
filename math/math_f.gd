@tool
extends Resource
class_name MathFunc

var _pref:String = "param_"
@export_multiline var expr:String:
	set(val):
		expr = val
		_setup()
		_setup_test()

@export_group("Test")
@export var from:float = 0:
	set(val):
		from = val
		_setup_test()

@export var to:float = 10.0:
	set(val):
		to = val
		_setup_test()
@export var _curve:Curve
@export_group("")

@export var _params:Dictionary[String,float]
var _exp:Expression

func _setup() -> void:
	_exp = Expression.new()
	var line := expr
	for key in _params.keys():
		line = line.replace(key,str(_params[key]))
	var err = _exp.parse(line,["x"])
	if err != 0:
		print(_exp.get_error_text())
	else:
		print("upd")
		notify_property_list_changed()
		property_list_changed.emit()

func _setup_test() -> void:
	if not _curve:_curve = Curve.new()
	_curve.clear_points()
	_curve.min_domain = from
	_curve.max_domain = to
	_curve.max_value = -INF
	_curve.min_value = INF

	var step:float = abs(from - to) / 20.0
	for i in 20:
		var x:float = from + i * step
		var y:float = at(x)
		_curve.max_value = max(_curve.max_value,y)
		_curve.min_value = min(_curve.min_value,y)
		_curve.add_point(Vector2(x,y))
	print("test_upd")

func at(x:float) -> float:
	return _exp.execute([x])
	
func _set(property: StringName, value: Variant) -> bool:
	if property.begins_with(_pref):
		var key = property.trim_prefix(_pref)
		_params[key] = value
		_setup()
		_setup_test()
		return 1
	return 0

func _get(property: StringName) -> Variant:
	if property.begins_with(_pref):
		var key = property.trim_prefix(_pref)
		return _params[key]
	return null

func _get_property_list() -> Array[Dictionary]:
	var props:Array[Dictionary]
	
	var params := _get_params()
	Utils.dict_refresh_keys(_params,params)
	for param:String in params:
		var prop:Dictionary
		prop.name = _pref + param
		prop.type = TYPE_FLOAT
		props.append(prop)
	print("exec")
	return props

func _get_params() -> PackedStringArray:
	var res:PackedStringArray
	var token:String = ""
	for char in expr:
		if is_char(char):
			token += char
		else:
			if token and token != "x":
				res.append(token)
			token = ""
	return res

func is_char(c:String) -> bool:
	return (c >= "A" and c <= "Z") or (c >= "a" and c <= "z")
