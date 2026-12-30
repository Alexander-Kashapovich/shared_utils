@icon("res://assets/guso_icons/diagram(5).svg")
@tool
extends Resource
class_name GusoEvent

@export var nom:String = "FORGOT"
@export var pre_action: GusoAction:
	set(val):
		pre_action = val
		if val == null:
			if start_pages.has(0):
				var tmp = start_pages[0]
				start_pages.clear()
				start_pages[0] = tmp
			else:
				start_pages.clear()
		notify_property_list_changed()

@export var pre_action_ctx: GusoBB
@export var start_pages: Dictionary[int, GusoPage]

func _to_string() -> String:
	return resource_path.get_file().get_basename() if not nom else nom

#region utils
func _validate_property(property: Dictionary) -> void:
	if not pre_action or not pre_action.is_with_choise():
		match property.name:
			"pre_actiob_ctx", "start_pages":
				property.usage &= ~PROPERTY_USAGE_EDITOR

func _get_property_list() -> Array[Dictionary]:
	var properties:Array[Dictionary]

	if not pre_action or not pre_action.is_with_choise():
		properties.append({
			"name": "start_page",
			"type": TYPE_OBJECT,
			"hint": PROPERTY_HINT_RESOURCE_TYPE,
			"hint_string": "GusoPage",
		})
	return properties

func _set(property: StringName, value: Variant) -> bool:
	match property:
		"start_page":
			start_pages.clear()
			if value != null:
				start_pages[0] = value
			return true
	return false

func _get(property: StringName) -> Variant:
	match property:
		"start_page":
			return start_pages.get(0)
	return null

func _property_can_revert(property: StringName) -> bool:
	match property:
		"start_page":
			return true
	return false

func _property_get_revert(property: StringName) -> Variant:
	match property:
		"start":
			return null
	return null
#endregion
