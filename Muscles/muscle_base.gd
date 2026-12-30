@icon("res://editor_assets/muscle.png")
extends Line2D
class_name Muscle

@onready var a:PhysicsBody2D = get_parent()
@export var b: RigidBody2D
@export var b_point:Node2D

@export var active:bool = 0

@export var length:float = 0
@export var force_mul:float = 200
@export var dump:float = 10

var dist:Vector2
func _ready() -> void:
	points = [Vector2.ZERO,Vector2.ZERO]
	if !b_point:
		b_point = b
	if !length:
		length = (b_point.global_position - global_position).length()

	if !active:
		off()

func length_process() -> void:
	points[1] = a.to_local(b_point.global_position) - position
	dist = global_position - b_point.global_position

func on() -> void:
	set_physics_process(true)
	active = 1
	
func off() -> void:
	active = 0
	set_physics_process(false)
	points[1] = points[0]

func switch() -> void:
	if is_physics_processing():
		off()
	else:
		on()
