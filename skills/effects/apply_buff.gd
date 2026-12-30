extends DiaSkillEffect
class_name DiaApplyBuff

@export var buff:DiaBuffProcessor

func execute(c:DiaExecCtx) -> void:
	var b = buff.duplicate()
	b.ctx = c
	c.dia_get_target().apply_buff(b)

func _to_string() -> String:
	return "BUFF"
