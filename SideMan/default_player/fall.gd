@tool
extends DefaultPlayerState
class_name DefaultPlayerFall

var _fall_h:float

func get_id() -> int:
	return FALL

func enter_update() -> void:
	_fall_h = unit.global_position.y


func exec(delta:float) -> void:
	if unit.is_on_floor():
		_request_transition(IDLE)
		return
	
	ctx.pass_platform_pass_handle()
	
	var dir_x: = Input.get_axis("left","right")

	unit.velocity.x = lerpf(unit.velocity.x,dir_x * ctx.move_speed,0.1)
	
	if dir_x != 0:
		ctx.turn(dir_x)
	
	ctx.move_and_slide(delta)
	
