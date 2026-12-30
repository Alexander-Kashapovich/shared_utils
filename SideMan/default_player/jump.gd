@tool
extends DefaultPlayerState
class_name DefaultPlayerJump

var _jump_normal:Vector2
var _acc:float

func get_id() -> int:
	return JUMP

func enter_update() -> void:
	#start jump
	_jump_normal = unit.get_floor_normal()
	unit.velocity += ctx.jump_base_force * _jump_normal
	
	_acc = ctx.jump_base_force * 2

func exec(delta:float) -> void:
	if Input.is_action_pressed("jump"):
		var amount:float = _acc * delta * 16
		unit.velocity += amount * _jump_normal
		_acc -= amount
	
	var dir_x: = Input.get_axis("left","right")
	if dir_x != 0:
		unit.velocity.x += ctx.maneuvr_speed * delta * dir_x
		
	ctx.turn(sign(unit.velocity.x))
	
	if unit.velocity.y > 0:
		_request_transition(FALL)
		return
	
	ctx.move_and_slide(delta)
