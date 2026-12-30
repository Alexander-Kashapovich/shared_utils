@abstract
extends Resource
class_name GrafCreator

func create(pts:PackedVector2Array) -> Graf:
	var g:Graf = Graf.new()
	_create(pts,g)
	return g

@abstract
func _create(pts:PackedVector2Array,graf:Graf) -> void
	
