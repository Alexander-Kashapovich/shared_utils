@tool
extends SoleDAction
class_name SoleDActionGuso

@export var event:GusoEvent
@export var is_oneshot:bool = 0

func _execute(_ctx:SoleGlobalCtx) -> void:
	if event:
		_ctx.main.to_event(event)
	if is_oneshot:
		event = null
	
func _to_string() -> String:
	if event:
		return "Event " + event.resource_path.get_basename().get_file()
	else:
		return "Event miss"
