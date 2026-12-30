@tool
extends Resource
class_name GusiSeqCtx

const decay:float = 0.2

@export var step:int = 0
@export var intens:float

@export var flags:PackedStringArray

@export var filters:Dictionary[GusiSeqFilterRule,int]
@export var evaluators:Dictionary[GusiSeqEvalRule,int]

func next(intenscity:float) -> void:
	step += 1
	_rules_step()
	intens = get_next_intens(intenscity)

func set_flags(flgs:PackedStringArray) -> void:
	flags = flgs.duplicate()

func _rules_step() -> void:
	var ktodel:Array
	
	for f in filters:
		var val = filters[f] - 1
		if val == 0:
			ktodel.append(f)
		else:
			filters[f] = val
			
	for k in ktodel:
		filters.erase(k)
	ktodel.clear()
	
	for e in evaluators:
		var val = evaluators[e] - 1
		if val == 0:
			ktodel.append(e)
		else:
			evaluators[e] = val
	
	for k in ktodel:
		evaluators.erase(k)

func get_next_intens(intenscity:float) -> float:
	return intens * decay + intenscity * (1.0 - decay)

func get_filters() -> Array[GusiSeqFilterRule]:
	return filters.keys()

func evaluate(x:GusiSeqContainer) -> float:
	var res:float
	for e in evaluators:
		res += e.evaluate(x)
	return res

func append_filters(x:Array[GusiSeqFilterRule]) -> void:
	for f:GusiSeqFilterRule in x:
		var nw:GusiSeqFilterRule = f.duplicate()
		filters[nw] = f.length
	
func append_evaluators(x:Array[GusiSeqEvalRule]) -> void:
	for f:GusiSeqEvalRule in x:
		var nw:GusiSeqEvalRule = f.duplicate()
		evaluators[nw] = f.length

func get_str() -> PackedStringArray:
	var lg:PackedStringArray
	lg.append("Step: %s\n" % step)
	lg.append(UtilsStr.str_dict(filters))
	lg.append(UtilsStr.str_dict(evaluators))
	return lg
