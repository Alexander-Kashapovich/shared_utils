@tool
extends SoleDAction
class_name SoleDActionRout

@export_file("*.tscn") var next_loc_path: String

func _execute(_ctx:SoleGlobalCtx) -> void:
	var next_loc:PackedScene = load(next_loc_path)
	_ctx.main.switch_location(next_loc.instantiate())
	
func _to_string() -> String:
	return "Rout to " + UtilsStr.str_scene_path(next_loc_path)
