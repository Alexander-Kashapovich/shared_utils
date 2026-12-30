@abstract
extends Resource
class_name GrafPtsSampler
## InRect sampler. From (0,0) to size

@export var size:Vector2 = Vector2(800,600)

@abstract
func build() -> PackedVector2Array
