@abstract
extends Resource
class_name GrafPostProcessor

@export_group("Active")
@export var active:bool = 1
@export_group("")

func use(g:Graf) -> void:
	if active:
		_use(g)
@abstract
func _use(graf:Graf) -> void
