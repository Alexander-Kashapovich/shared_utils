extends Node
class_name DIAEvaluationMaster


static func evaluate(p: DiaSkillProvider) -> float:
	var total := 0.0
	for e in p.target_effects:
		if e is DiaValuedEffect:
			total += e.evaluate()
	return total
	
