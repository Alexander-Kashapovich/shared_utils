@abstract
extends SoleDNode
class_name SoleDAction

@export_group("links")
@export var next:SoleDNode

func execute(ctx:SoleGlobalCtx) -> SoleDNode:
	_execute(ctx)
	return next

@abstract
func _execute(ctx:SoleGlobalCtx) -> void

func get_true() -> SoleDNode:
	return next

func get_false() -> SoleDNode:
	assert(1)
	return null

func set_true(s:SoleDNode) -> void:
	next = s

func set_false(_s:SoleDNode) -> void:
	assert(0)

func remove_next(s:SoleDNode) -> void:
	assert(next == s)
	next = null

@abstract
func _to_string() -> String
