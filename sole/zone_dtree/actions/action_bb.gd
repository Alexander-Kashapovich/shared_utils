@tool
extends SoleDAction
class_name SoleDActionMutateBB

@export var vals_true:PackedStringArray
@export var vals_false:PackedStringArray

func _execute(_ctx:SoleGlobalCtx) -> void:
	for v in vals_true:
		_ctx.set_flag(v,1)
	for v in vals_false:
		_ctx.set_flag(v,0)

func _to_string() -> String:
	var s := ""
	if not vals_true.is_empty():
		s += "T: " + ",".join(vals_true) + "\n"
	if not vals_false.is_empty():
		s += "F: " + ",".join(vals_false)
	return s
