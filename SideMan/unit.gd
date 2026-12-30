@abstract
extends CharacterBody2D
class_name Unit

@export var _visual:Visual

var dir:int = 1

var alive:bool = 1

signal turned
signal died

@abstract func apply_dmg(val:float) -> void
func apply_push(val:float,from:Vector2) -> void:
	assert(0)
func apply_stun(val:float) -> void:
	assert(0)
	

func turn(_dir:float) -> void:
	##if dir == 0 -> right
	var new_d = signf(_dir + 0.5)
	if new_d != dir:
		dir = new_d
		turned.emit(dir)

func get_av_velocity() -> Vector2:
	return velocity

func get_aiming_point() -> Vector2:
	return _visual.global_position + SupaGeometry.random_point_in_rect(_visual.get_rect())
	
func die() -> void:
	alive = 0
	died.emit()
	_on_died()

func _on_died() -> void:
	pass

func on() -> void:process_mode = Node.PROCESS_MODE_INHERIT
func off() -> void: process_mode = Node.PROCESS_MODE_DISABLED
