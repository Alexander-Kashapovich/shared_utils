@icon("res://assets/guso_icons/diagram(1).svg")
@tool
extends Resource
class_name GusoPage

@export_category("Text")
@export_multiline var _text:String
@export_group("text_utils")
@export var _italic:bool = 0
@export var _color:Color = Color.WHITE
@export_category("Answers")
@export var _answers:Array[GusoAnswer]
@export_category("BlackBoard")
@export var bb_update:GusoBB = GusoBB.new()

var _formatted_text:String

func DBG_get_nom() -> String:
	return resource_path.get_file().get_basename()

func setup(bb:GusoBB) -> void:
	_formatted_text = _text.format(bb.formator())
	
	if _italic:
		_formatted_text = "[i]%s[/i]" % _formatted_text
	if _color != Color.WHITE:
		_formatted_text = UtilsStr.bb_color(
			_color,
			_formatted_text)
	
func get_main_text() -> String:
	return _formatted_text

#return Text : clickable
func get_answers(bb:GusoBB) -> Array[GusoAnswer]:
	#Exit generic
	if _answers.is_empty():
		return [GusoAnswer.create_empty()]
	
	var res:Array[GusoAnswer]
	for answer:GusoAnswer in _answers:
		assert(answer,"fake in array in %s" % resource_path)
		answer.setup(bb)
		if answer.able_to_show():
			res.append(answer)
	return res

#region utils
func _set(property: StringName, value: Variant) -> bool:
	match property:
		"pic":
			if value == null:
				bb_update.erase("main_pic")
			else:
				bb_update.set_or_add("main_pic",value)
			return 1
	return 0

func _get(property: StringName) -> Variant:
	match property:
		"pic":
			return (bb_update.main_pic if 
				bb_update.has("main_pic") else 
				null)
	return null

func _property_can_revert(property: StringName) -> bool:
	match property:
		"pic":return 1
	return 0
	
func _property_get_revert(property: StringName) -> Variant:
	match property:
		"pic":
			return null
		"bb_update":return GusoBB.new()
	return null

func _get_property_list() -> Array[Dictionary]:
	var properties:Array[Dictionary]

	properties.append({
		"name": "pic",
		"type": TYPE_OBJECT,
		"hint": PROPERTY_HINT_RESOURCE_TYPE,
		"hint_string": "Texture2D",
		"usage": PROPERTY_USAGE_EDITOR
	})

	return properties
#endregion
