@tool
extends SoleDNode
class_name SoleDTest

@export var condition:SoleDCondition

@export_group("links")
@export var next_true:SoleDNode
@export var next_false:SoleDNode

func execute(ctx:SoleGlobalCtx) -> SoleDNode:
	return next_true if condition.test(ctx) else next_false

func get_true() -> SoleDNode:
	return next_true
func get_false() -> SoleDNode:
	return next_false
func set_true(s:SoleDNode) -> void:
	next_true = s
func set_false(s:SoleDNode) -> void:
	next_false = s
func remove_next(s:SoleDNode) -> void:
	if s == next_true:
		next_true = null
	elif s == next_false:
		next_false = null
	else:
		assert(0)

func _to_string() -> String:
	return "Condition"
