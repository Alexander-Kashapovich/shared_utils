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
func apply_hurt(val:float,type:int = 0) -> void:actor.hp.process(-val)
func apply_hurt_part(val:float) -> void:actor.hp.process_max_part(val)
func apply_heal(val:float) -> void:actor.hp.process(val)

func get_hp_percentage() -> float:return actor.hp.percentage()
##Physic
func apply_push(val:Vector2) -> void:
	actor.global_position += val

func move(to:Vector2) -> void:
	actor.global_position = to

##Utils
func apply_buff(buff:DiaBuffProcessor) -> void:
	actor.buffs.append(buff)

func get_fx_root() -> Node2D:
	return actor

func play_sound(s:AudioStream) -> void:
	pass
