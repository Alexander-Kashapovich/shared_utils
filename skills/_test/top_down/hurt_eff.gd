extends DiaSkillEffect
class_name DBGHURT

@export var dmg:float = 1.0
func execute(c:DiaExecCtx) -> void:
	c.dia_get_target().apply_hurt(dmg)
