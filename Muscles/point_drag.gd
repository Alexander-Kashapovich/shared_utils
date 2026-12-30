extends Muscle
class_name ToPointDragger

func _ready() -> void:
	b = a
	super._ready()

@export var dead_zone:float = 50
func _physics_process(_delta: float) -> void:
	length_process()
	var f:Vector2 = dist.normalized() * force_mul
	f -= b.linear_velocity * dump
	if dist.length() < dead_zone:
		f *= lerpf(0.1,1,dist.length()/dead_zone)
	b.apply_force(f,b_point.position)
	
