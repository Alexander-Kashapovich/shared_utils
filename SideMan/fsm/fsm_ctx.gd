extends Node
class_name FSMCtx

#@export var unit:CharacterBody2D
#@export var visual:Visual
#
#func move_and_slide(delta:float) -> void:
	#unit.velocity += unit.get_gravity() * delta
	#unit.move_and_slide()
#
#func fric_and_slide() -> void:
	#unit.velocity *= 0.9
	#unit.move_and_slide()
#
#func turn(val:float) -> void:
	#visual.turn(val)
