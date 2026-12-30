@icon("res://assets/dia_icons/skill_icon.svg")
@tool
extends Resource
class_name DiaSkillProvider
#Default

@export var target_effects:Array[DiaSkillEffect]

## Call from default skill.execute and projectile.finished
func _apply_to_target(c:DiaExecCtx) -> void:
	for e in target_effects:
		e.execute(c)

## override
func start(c:DiaExecCtx) -> void:
	_apply_to_target(c)

func _to_string() -> String:
	return ",".join(target_effects)
