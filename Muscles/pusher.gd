extends Muscle
class_name Pusher

func _physics_process(delta: float) -> void:
	length_process()
	if dist.length() < length:
		modulate = Color.CHARTREUSE
		var force = dist * force_mul
		force -= dump * (a.linear_velocity + b.linear_velocity)
		a.apply_force(force,position)
		b.apply_force(-force,b_point.position)
	else:
		modulate = default_color
