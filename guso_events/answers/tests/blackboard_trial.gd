@tool
extends GusoAnswerTrial
class_name GusoBBTrial

@export var item:String
@export var op:Variant.Operator
@export var val:Variant

static var ops:Dictionary[Variant.Operator,Callable] = {
		Variant.Operator.OP_EQUAL: func(a, b): return a == b,
		Variant.Operator.OP_NOT_EQUAL: func(a, b): return a != b,
		Variant.Operator.OP_LESS: func(a, b): return a < b,
		Variant.Operator.OP_GREATER: func(a, b): return a > b,
	}

func exec(bb: GusoBB) -> bool:
	var _item = bb.get(item)
	if _item:
		return ops[op].call(bb[item], val)
	else:
		return 0

func _to_string() -> String:
	return "%s must be %s%s" % [item,_get_op(),val]

func _get_op() -> String:
	match op:
		Variant.Operator.OP_EQUAL: return " is "
		Variant.Operator.OP_NOT_EQUAL: return " is not "
		Variant.Operator.OP_LESS: return " less "
		Variant.Operator.OP_GREATER: return " more "
	return "ZALUPA"
