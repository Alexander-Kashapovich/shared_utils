@abstract
extends Resource
class_name SoleDNode

@abstract
func execute(ctx:SoleGlobalCtx) -> SoleDNode

@abstract
func get_true() -> SoleDNode
@abstract
func get_false() -> SoleDNode
@abstract
func set_true(s:SoleDNode) -> void
@abstract
func set_false(s:SoleDNode) -> void
@abstract
func remove_next(s:SoleDNode) -> void

@abstract
func _to_string() -> String
