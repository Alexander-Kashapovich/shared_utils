@tool
extends GusoAction
class_name GusoProbabilityAction

@export var chance_bb_key:String
@export var chance:float

func setup(bb:GusoBB) -> void:
	assert((chance_bb_key != "") != (chance != 0.0))
	if chance == 0.0:
		chance = bb.get(chance_bb_key)
	assert(chance >= 0.0 and chance <= 1.0)
	
func execute() -> int:
	return randf() < chance

func get_results() -> PackedStringArray:
	return ["PASSED","FAIL"]

func _to_string() -> String:
	return (
		("test the %s" % chance_bb_key) if chance_bb_key 
		else "probability: %s" % chance
		)
