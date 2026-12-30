@tool
extends RefCounted
class_name StepHashCache

var hashes:PackedInt64Array
var step:int

func start() -> void:
	step = 0

func is_step_valide(obj) -> bool:
	var hsh = hash(_var_to_str(obj))
	step += 1
	
	if step > hashes.size():
		hashes.append(hsh)
		return false
	
	var hit:bool = hashes[step - 1] == hsh
	
	if not hit:
		hashes[step - 1] = hsh
		hashes.resize(step)
	return hit

func _var_to_str(v) -> String:
	if v is Object:return _o_str(v)
	elif v is Array:return _ar_str(v)
	elif v is Dictionary:return _dict_str(v)
	else:return str(v)

func _ar_str(ar:Array) -> String:
	var res:String = ""
	for v in ar:
		res += _var_to_str(v) + "."
	return res

func _dict_str(dict:Dictionary) -> String:
	var res:String = ""
	for k in dict:
		res += _var_to_str(k) + "'"
		var v = dict[k]
		res += _var_to_str(v)
	return res

func _o_str(v:Object) -> String:
	var res:String = v.get_script().get_global_name()
	for f in v.get_property_list():
		if (f.usage & PROPERTY_USAGE_EDITOR and 
			f.usage & PROPERTY_USAGE_SCRIPT_VARIABLE
			):
			res += str(v.get(f.name)) + "-"
	return res
