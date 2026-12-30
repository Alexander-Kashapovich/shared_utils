@tool
extends Resource
class_name GusoBB

@export var _data:Dictionary[String,Variant]

func try_get(s:String) -> Variant:
	return _data.get(s)

func _get(s: StringName) -> Variant:
	if s == "editor_bb":
		return _data
	if _data.has(s):
		return _data[s]
	return null

func _set(s: StringName, v: Variant) -> bool:
	if s == "editor_bb":
		for k:String in (v as Dictionary).keys():
			var i:Variant = v[k]
			if i is GusoBBItemUtil:
				_data[k] = i.get_item()
		return true
	elif has(s):
		_data[s] = v
		return true
	else:
		return false

func set_or_add(s: StringName, v: Variant) -> void:
	_data[s] = v

func has(k:String) -> bool:
	return _data.has(k)

func erase(k:String) -> void:
	_data.erase(k)

func merge(rhs:GusoBB) -> void:
	_data.merge(rhs._data,1)

func clear() -> void:
	_data.clear()

func is_empty() -> bool:
	return _data.is_empty()

func formator() -> Dictionary:
	return _data

func _to_string() -> String:
	return UtilsStr.str_dict(_data)

func _get_property_list() -> Array[Dictionary]:
	var prop:Dictionary
	prop.name = "editor_bb"
	prop.type = TYPE_DICTIONARY
	prop.hint = PROPERTY_HINT_DICTIONARY_TYPE
	prop.hint_string = "String;GusoBBItemUtil"
	return [prop]
	
