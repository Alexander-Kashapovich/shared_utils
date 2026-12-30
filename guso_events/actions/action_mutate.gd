@tool
extends GusoAction
class_name GusoMutateAction

@export var bb_mutate:GusoBB
@export var dbg_safe:bool = 0

var _bb:GusoBB
func setup(bb:GusoBB) -> void:
	_bb = bb

func execute() -> int:
	for k:String in bb_mutate.keys():
		if _bb.has(k):
			_bb.set(k,_bb[k] + bb_mutate[k])
		else:
			assert(!dbg_safe,"MISS CONTEXT")
			_bb.set(k,bb_mutate[k])
			
	return 0

func is_with_choise() -> bool:
	return 0

func _to_string() -> String:
	return "Mutators: " + str(bb_mutate)
