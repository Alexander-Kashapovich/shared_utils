@tool
extends SoleDCondition
class_name SoleDConditionComposite

enum Op
{
	AND,
	OR,
}
@export var a:SoleDCondition
@export var b:SoleDCondition
@export var op:Op

func test(ctx:SoleGlobalCtx) -> bool:
	match  op:
		Op.AND:
			return a.test(ctx) and b.test(ctx)
		Op.OR:
			return a.test(ctx) or b.test(ctx)
		_:
			return 0

func _str_op(op:Op) -> String:
	match  op:
		Op.AND:return "AND"
		Op.OR:return "OR"
		_:return "AAAA"

func make_string(nnes:bool = 1,deep: int = 0) -> String:
	if not a or not b:
		return "miss"
	var indent := "    ".repeat(deep) if nnes else ""
	var line:String = "%s(\n%s\n%s %s\n%s\n%s)" if nnes else "%s(%s %s %s %s %s)"
	return  line % [
		indent,
		a.make_string(deep + 1),
		"    ".repeat(deep + 1) if nnes else "",
		_str_op(op),
		b.make_string(deep + 1),
		indent
	]
