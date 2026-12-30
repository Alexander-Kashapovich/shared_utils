@abstract
@tool
extends Resource
class_name SoleDCondition

@abstract
func test(ctx:SoleGlobalCtx) -> bool

@abstract
func make_string(nnes:bool = 1,deep:int = 0) -> String
 
func _to_string() -> String:
	return "WRONG METHOD"
