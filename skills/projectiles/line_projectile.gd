@tool
extends DiaProjectile
class_name DiaLineProjectile
##Uses shader

@export var speed:float = 500

var target_point:Vector2
var _timer:Timer

@onready var rect:ColorRect = $R
func _ready() -> void:
	set_process(0)
	_timer = Timer.new()
	_timer.timeout.connect(timeout)
	add_child(_timer)

func start(c:DiaExecCtx) -> void:
	if not c.target.is_alive():
		queue_free()
		return
		
	c.target.died.connect(on_target_died,CONNECT_ONE_SHOT)
	ctx = c
	
	global_position = c.get_start_cast()
	target_point = c.get_start_aim()
	
	var vec:Vector2 = target_point - global_position
	var l:float = vec.length()
	var angle:float = vec.angle()
	var time:float = l/speed
	rect.rotation = angle
	rect.material.set_shader_parameter("speed",1/time)
	rect.size.x = l
	
	_timer.wait_time = time
	_timer.start()

func timeout() -> void:
	finish()

func on_target_died() -> void:
	queue_free()

func finish() -> void:
	target_reached.emit(ctx)
	queue_free()
