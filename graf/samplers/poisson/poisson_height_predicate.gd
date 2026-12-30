@tool
extends PoissonPredicate
class_name PoissonHeightPredicate

@export var height_threshold:float = 0.5
@export var height_noise:FastNoiseLite

func in_condition(p:Vector2) -> bool:
	return _height(p) > height_threshold
	
func _height(p:Vector2) -> float: 
	return (height_noise.get_noise_2dv(p) + 1.0) * 0.5
