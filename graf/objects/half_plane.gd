extends RefCounted
class_name HalfPlane

var p: Vector2
var dir: Vector2

func _init(_p: Vector2, _d: Vector2) -> void:
	p = _p
	dir = _d.normalized()

func contains(point: Vector2) -> bool:
	return dir.cross(point - p) >= 0
