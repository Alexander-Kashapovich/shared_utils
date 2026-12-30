@icon("res://assets/guso_icons/diagram(2).svg")
@tool
extends Resource
class_name GusoAnswer

##Fabriques
static func create_next(from:GusoMultiPage) -> GusoAnswer:
	var ans = GusoAnswer.new()
	ans._formatted_text = "Next GENERIC"
	ans._results[0] = ResourceUID.path_to_uid(from.resource_path)
	return ans

static func create_empty() -> GusoAnswer:
	var ans = GusoAnswer.new()
	ans._formatted_text = "Exit GENERIC"
	return ans

static var show_action:bool = 0

@export_multiline var _text:String =  "[s]FORGOT[/s]"

@export var action:GusoAction:
	set(val):
		action = val
		notify_property_list_changed()

@export_group("utils")
@export_custom(
	PROPERTY_HINT_TYPE_STRING,
	"int;4/13:*.tres"

) var _results_str:Dictionary[int,String]
@export var _results_res:Dictionary[int,GusoPage]
@export_group("")

var _formatted_text:String

func setup(bb:GusoBB) -> void:
	_formatted_text = _text.format(bb.formator())

func is_valid() -> bool:
	return 1

func able_to_show() -> bool:
	return 1

func get_result(i:int) -> GusoPage:
	if _results_res.has(i):
		return _results_res[i]
	elif _results_str.has(i):
		return load(_results_str[i])
	else:
		return null

func Template_add_result(id:int,value:GusoPage) -> void:
	var path = (value as GusoPage).resource_path
	var uid:String = ResourceUID.path_to_uid(path)
	if uid == path:
		_results_res[id] = value
		_results_str.erase(id)
	else:
		_results_str[id] = uid
		_results_res.erase(id)
	
func get_text() -> String:
	if show_action:
		return _formatted_text + (
		UtilsStr.bb_color(Color.STEEL_BLUE,str(action)) if action
		else " [i](exit)[/i]" if (
			_results_res.is_empty() and _results_str.is_empty()
			)
			else ""
		)
	else:
		return _formatted_text


#region utils
var _p:String = "result "
func _set(property: StringName, value: Variant) -> bool:
	if not Engine.is_editor_hint():return 0
	if property.begins_with(_p):
		var id:int = int(String(property)[_p.length()])
		
		if value == null:
			_results_str.erase(id)
			_results_res.erase(id)
		else:
			Template_add_result(id,value)
		notify_property_list_changed()
		return 1
	return 0

func _get(property: StringName) -> Variant:
	if not Engine.is_editor_hint():return 0
	if property.begins_with(_p):
		var id:int = int(String(property)[_p.length()])
		if _results_res.has(id):
			return _results_res[id]
		elif _results_str.has(id):
			return load(_results_str[id])
	return null

func _get_property_list() -> Array[Dictionary]:
	var properties:Array[Dictionary]
	
	var keys:Array
	if action:
		keys = action.get_results()
	else:
		keys = ["next"]
		##old pages
		var n = _results_res.size() + _results_str.size()
		if n > 1:
			for i in n - 1:
				keys.append("BAD_" + str(i+1))

	for i in keys.size():
		properties.append({
			"name": _p + str(i) + " " + keys[i],
			"type": TYPE_OBJECT,
			"hint": PROPERTY_HINT_RESOURCE_TYPE,
			"hint_string": "GusoPage",
			"usage": PROPERTY_USAGE_EDITOR})
	return properties
#endregion
