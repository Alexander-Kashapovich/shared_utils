extends DiaUnitAdapt
class_name DBGDiaUnitAdapt

@export var actor:Node

func is_alive() -> bool:
	return !actor.hp.is_empty()

#Positions
func get_current_cast_point() -> Vector2:
	return actor.global_position
func get_current_apply_point() -> Vector2:
	return actor.global_position

##Health
func apply_hurt(val:float) -> void:
	actor.hp.process(-val)
##Utils
func apply_buff(buff:DiaBuffProcessor) -> void:
	actor.buffs.append(buff)

func get_fx_root() -> Node2D:
	return actor

func play_sound(s:AudioStream) -> void:
	pass
