@tool
extends Resource
class_name TextureMap

@export_group("utils")
@export var _texs:Array
@export var _map:PackedFloat32Array
@export_group("")

func get_texture(height:float) -> Texture2D:
	#assert(height > 0 and height < 1,"RANGE")
	var i:int
	for fi:int in _map.size():
		if height < _map[fi]:
			i = fi
			break
	return _texs[i].pick_random()

func _get_property_list():
	var properties = []

	for i in _texs.size():
		properties.append({
		"name": "Layer_%d" % i,
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0,1,0.001"

		})
	
	properties.append({
		"name": "Map",
		"type": TYPE_ARRAY,
		"hint": PROPERTY_HINT_TYPE_STRING,
		"hint_string": "%d:%d/%d:%s" % [
			TYPE_ARRAY, TYPE_OBJECT, PROPERTY_HINT_RESOURCE_TYPE, "CompressedTexture2D"
			],
	})
	return properties

func _get(property):
	if property == "Map":
		return _texs
	
	if property.begins_with("Layer_"):
		var index = property.get_slice("_", 1).to_int()
		if index == 0:
			return 0
		if index == _texs.size() - 1:
			return 1.0
		else:
			return _map[index]
	return null

func _set(property, value):
	match property:
		"Map":
			_texs = value
			_map.resize(_texs.size())
			notify_property_list_changed()
			return true
	if property.begins_with("Layer_"):
		var index = property.get_slice("_", 1).to_int()
		if index == 0:
			_map[index] = 0
		if index == _texs.size() - 1:
			_map[index] = 1.0
		else:
			var prev = _map[index]
			_map[index] = value
			if prev < value:
				_recalc_map_up()
			else:
				_recalc_map_down()
	return false

func _recalc_map_down() -> void:
	_recalc_map(false)

func _recalc_map_up() -> void:
	_recalc_map(true)

func _recalc_map(forward: bool) -> void:
	if forward:
		for i in range(1, _map.size() - 1):
			if _map[i] >= _map[i + 1]:
				_map[i + 1] = _map[i] + 0.001
	else:
		for i in range(_map.size() - 2, 0, -1):
			if _map[i] <= _map[i - 1]:
				_map[i - 1] = _map[i] - 0.001
