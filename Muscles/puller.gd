@icon("res://editor_assets/muscle.png")
extends Line2D
class_name Puller

@onready var a = get_parent()
@export var force_mul:float = 200
@export var dump:float = 5
@export var time_accel:float = 3

signal end_pulling
var pullable_point:Marker2D

func _ready() -> void:
	dbg()
	points = [Vector2.ZERO,Vector2.ZERO]
	var mark = Marker2D.new()
	mark.position = position
	get_parent().add_child.call_deferred(mark)
	pullable_point = mark
	off()

var now_length:float
func _physics_process(delta: float) -> void:
	points[1] = to_local(pullable_point.global_position)
	var dir = position - pullable_point.position
	if dir.length() < 20:
		set_physics_process(false)
		end_pulling.emit()
		return
	var f = dir * force_mul
	f -= dump * a.linear_velocity
	var ret = dir * time_accel * delta
	position -= ret
	a.apply_force(f,pullable_point.position)

func new_pull(offset:Vector2) -> void:
	global_position += offset
	set_physics_process(true)

func try_new_pull(offset:Vector2) -> void:
	if not is_physics_processing():
		new_pull(offset)

func on() -> void:
	set_physics_process(true)
func off() -> void:
	set_physics_process(false)

func dbg() -> void:
	default_color = Color.BLUE
	width = 2
	
	var c:ColorRect = ColorRect.new()
	c.size = Vector2(16,16)
	c.color = default_color
	add_child(c)
	
