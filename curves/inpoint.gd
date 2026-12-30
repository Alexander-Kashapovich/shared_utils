@tool
extends Resource
class_name BezieInpoint

@export_range(0,1,1e-2) var posf:float = 0.5
@export_range(0,360,1,"radians_as_degrees") var _norm_rad:float = PI:
	set(val):
		_norm_rad = val
		norm = Vector2.DOWN.rotated(_norm_rad)
@export var norm:Vector2 = Vector2.UP
@export_range(0,2,1e-2) var hf:float = 1.0
