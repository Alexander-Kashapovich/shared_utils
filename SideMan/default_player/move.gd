@tool
extends DefaultPlayerState
class_name DefaultPlayerMove

func get_id() -> int:
	return MOVE

func exec(delta:float) -> void:
	if Input.is_action_just_pressed("jump"):
		_request_transition(JUMP)
		return
	
	if not unit.is_on_floor():
		_request_transition(FALL)
		return
	
	var dir_x: = Input.get_axis("left","right")
	
	if dir_x != 0:
		ctx.turn(dir_x)
	else:
		_request_transition(IDLE)
		return
	
	unit.velocity.x = (dir_x * ctx.walk_speed)
	unit.velocity = unit.velocity.slide(
		unit.get_floor_normal().rotated(0.05 * unit.dir)
		) 
	
	ctx.pass_platform_pass_handle()
	
	ctx.move_and_slide(delta)
