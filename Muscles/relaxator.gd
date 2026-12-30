@icon("res://editor_assets/muscle.png")
extends Line2D
class_name Relaxator

@export var end:Node2D
@export var tetherer:Line2D
@export var length: float

var base_force:float
func _ready() -> void:
	base_force = tetherer.force_mul
	if !length:
		points[1] = to_local(end.global_position)
		length  = (points[1] - points[0]).length()
	off()

const max_push:float = 500
func _physics_process(delta: float) -> void:
	points[1] = to_local(end.global_position)
	var now_l:float = (points[1] - points[0]).length()
	tetherer.force_mul = lerpf(base_force,max_push,(now_l/length)**4)
	$Label.text = str(tetherer.force_mul).pad_decimals(1)

func on() -> void:
	set_physics_process(true)
func off() -> void:
	set_physics_process(false)
