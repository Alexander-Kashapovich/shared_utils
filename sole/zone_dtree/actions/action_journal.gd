@tool
extends SoleDAction
class_name SoleDActionJournal

@export_multiline var data:String

func _execute(_ctx:SoleGlobalCtx) -> void:
	_ctx.append_line_to_journal(data)

func _to_string() -> String:
	return "J: " + data
