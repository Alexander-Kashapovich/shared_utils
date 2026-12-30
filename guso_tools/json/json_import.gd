@tool
extends Node
class_name GusoImportIO

@export_tool_button("To json") var _asdasf = to_json
@export_tool_button("To obj") var _asdassf = to_obj

@export var event:GusoEvent
@export_multiline var json:String
#@export_file("*.json") var json_path:String
#@export_dir var dest:String

func to_json() -> void:
	var json_handler := JSON.new()
	json = json_handler.stringify(
		json_handler.from_native(event,1),"\t"
		)
	
func to_obj() -> void:
	var json_handler := JSON.new()
	var err = json_handler.parse(json)
	event = json_handler.to_native(json_handler.data,1)
