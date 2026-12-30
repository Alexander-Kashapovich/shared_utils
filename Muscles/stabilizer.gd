extends Muscle
class_name Stabilizer

# a in parent, 1 - all to a
@export var a_mul:float = 0.2
func _physics_process(_delta: float) -> void:
	length_process()
	var dir = dist.normalized()
	var f = dir * force_mul * (dist.length() - length)
	f -= dump * (a.linear_velocity + b.linear_velocity)
	f *= lerpf(0.5,1,abs(dist.length() - length)/length)
	a.apply_force(-f * a_mul,global_position - a.global_position)
	b.apply_force(f * (1-a_mul) ,b_point.global_position - b.global_position)
