extends StatCalcQuery
class_name SaturatedStatCalcQuery
# [-1,1]

@export var k:float = 0.0

func _base_expr() -> float:
	var x:float = super._base_expr()
	return x / sqrt(x**x + k**k)
