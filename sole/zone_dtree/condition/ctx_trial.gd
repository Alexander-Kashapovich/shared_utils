@tool
extends SoleDCondition
class_name SoleDTestFlag

@export var key:String

func test(ctx:SoleGlobalCtx) -> bool:
	return ctx.flags.has(key)

func make_string(nnes:bool = 1,deep: int = 0) -> String:
	return ("    ".repeat(deep) if nnes else "")  + "[is %s?]" % key
