@icon("res://assets/guso_icons/diagram(4).svg")
@tool
extends GusoAction
class_name GusoFrameAction

@export var scene:PackedScene:
	set(value):
		scene = value
		notify_property_list_changed()
@export var frame_name:String = "FORGOT"

##For good editing
@export_custom(PROPERTY_HINT_NONE,"",PROPERTY_USAGE_STORAGE) 
var key_mappings:Dictionary[String,String]

var frame:GusoEventFrame

func setup(bb:GusoBB) -> void:
	frame = scene.instantiate()
	bb.frame_root.add_child(frame)
	frame.setup(bb,key_mappings)

func get_results() -> PackedStringArray:
	if !scene:return ["NO SCENE"]
	return ScriptUtils.call_static_from_packed(scene,"get_results")

func execute() -> int:
	var result := -1

	frame.finished.connect(
		func(r):result = r, 
		CONNECT_ONE_SHOT)

	frame.start()

	if result == -1:
		await frame.finished

	return result

func _to_string() -> String:
	return str(frame_name)

#region EDITOR_HINTS

func _get_property_list() -> Array[Dictionary]:
	if not scene:
		return []
	var properties:Array[Dictionary] = []
	
	#via editor instantiation
	var req_keys = ScriptUtils.call_static_from_packed(scene,"get_required_keys")
	for key in req_keys:
		properties.append({
			"name": "key::%s" % key,
			"type": TYPE_STRING,
			"hint": PROPERTY_HINT_PLACEHOLDER_TEXT,
			"hint_string": "%s" % key,
			"usage": PROPERTY_USAGE_EDITOR,
			})
	
	return properties

func _get(property: StringName):
	if property.begins_with("key::"):
		var key_name = property.trim_prefix("key::")
		return key_mappings.get(key_name, "")
	return null

func _set(property: StringName, value:Variant) -> bool:
	if property.begins_with("key::"):
		var key_name = property.trim_prefix("key::")
		key_mappings[key_name] = value
		return true
	return false
#endregion
