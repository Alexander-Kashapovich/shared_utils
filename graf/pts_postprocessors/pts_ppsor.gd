@abstract
extends Resource
class_name GrafPtsPostProcessor

@export var active:bool = 1

func use(pts:PackedVector2Array) -> void:
	assert(!pts.is_empty(),"EMPTY")
	if active:
		_use(pts)

@abstract
func _use(pts:PackedVector2Array) -> void
