extends DiaSkillEffect
class_name DiaApplyBuff

@export var buff:DiaBuffProcessor
func _base_evaluate() -> float:
	return buff.base_evaluate()

func execute(c:DiaExecCtx) -> void:
	var b = buff.duplicate()
	b.ctx = c
	c.target.apply_buff(b)

func _to_string() -> String:
	return "BUFF"
