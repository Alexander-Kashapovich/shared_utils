@tool
extends DefaultPlayerState
class_name DefaultPlayerIdle

func get_id() -> int:
	return IDLE

func exec(delta:float) -> void:
	if not unit.is_on_floor():
		_request_transition(FALL)
		return
	
	if Input.is_action_just_pressed("jump"):
		_request_transition(JUMP)
		return
	
	
	ctx.pass_platform_pass_handle()
		
	var dir_x: = Input.get_axis("left","right")

	if dir_x != 0:
		_request_transition(MOVE)
		return

	ctx.move_and_slide(delta)
