@tool
extends Resource
class_name SoleDesicionTree

@export var root:SoleDNode

func get_tree_string(ctx: SoleGlobalCtx) -> String:
	return _tree_string(root, ctx, true)


func _tree_string(node: SoleDNode, ctx: SoleGlobalCtx, available: bool, depth := 0) -> String:
	if node == null:
		return ""

	var s := "  ".repeat(depth)

	if node is SoleDAction:
		s += "[%s] %s\n" % ["✓" if available else "✗", node]
		return s + _tree_string(node.next,ctx,available,depth + 1)

	var test := node as SoleDTest
	s += "%s\n" % test.condition.make_string(0)

	var passed := test.condition.test(ctx)

	s += _tree_string(test.next_true, ctx, available and passed, depth + 1)
	s += _tree_string(test.next_false, ctx, available and not passed, depth + 1)

	return s

func execute(ctx:SoleGlobalCtx) -> void:
	var cur:SoleDNode = root
	while cur:
		cur = cur.execute(ctx)
