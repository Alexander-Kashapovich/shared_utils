extends Muscle
class_name Contractor

func _physics_process(_delta: float) -> void:
	length_process()
	if dist.length() > length:
		var force = -dist * force_mul
		force -= dump * a.linear_velocity
		force *= lerp(1,0,length/dist.length())
		a.apply_force(force)

@export_category("Contractor")
@export var min_length:float = 0
func on() -> void:
	super.on()
	if min_length:
		length = min_length
	else:
		length = 5
