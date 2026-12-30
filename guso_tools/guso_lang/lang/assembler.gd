@tool
extends RefCounted
class_name LGusoAssembler

const CLASS_NAMES := {
	LGusoAST.Type.Chain: "GusiSeqChain",
	LGusoAST.Type.Cont: "GusiSeqContainer",
	LGusoAST.Type.Event: "GusoEvent",
	LGusoAST.Type.Page: "GusoPage",
	LGusoAST.Type.MultiPage: "GusoMultiPage",
	LGusoAST.Type.Answer: "GusoAnswer",
	LGusoAST.Type.CondAnswer: "GusoConditionalAnswer",
}

var _result:LGusoResult
var _root_nom:String
var _used:Dictionary

func exec(root:LGusoAST) -> LGusoResult:
	_result = LGusoResult.new()
	_used.clear()
	_root_nom = root.nom
	ScriptUtils.cls_db_setup()
	_build(root, true)
	ScriptUtils.cls_db_exit()
	return _result

func _build(node:LGusoAST, is_root:bool = false) -> Resource:
	var res := ScriptUtils.create(CLASS_NAMES[node.type]) as Resource

	_apply_args(res, node.args)

	var built:Array[Resource]
	for ch in node.childs:
		var r := _build(ch)
		if r:
			built.append(r)
	_link(res, built)

	var nom := _unique_nom(node)
	if is_root:
		_result.add(res,"",nom)
	else:
		_result.add(res, _root_nom + "/",nom)
	return res

func _unique_nom(node:LGusoAST) -> String:
	var base := node.nom
	var nom := base
	var i := 1
	while _used.has(nom):
		i += 1
		nom = "%s_%d" % [base, i]
	_used[nom] = true
	return nom

func _apply_args(res:Resource, args:Dictionary) -> void:
	for key in args:
		var value = args[key]
		
		var arg_names = ScriptUtils.get_arg_name_list(res)
		if not arg_names.has(key):
			push_error("Wrong arg name %s for %s" % [key,res.get_script().get_global_name()])
		var current = res.get(key)
		if current is Array and value is Array:
			current.assign(value)
		else:
			res.set(key, value)

func _link(res:Resource, childs:Array[Resource]) -> void:
	if res is GusiSeqChain:
		res._conts.assign(childs)
	elif res is GusiSeqContainer:
		if not childs.is_empty():
			res.event = childs[0]
	elif res is GusoEvent:
		for i in childs.size():
			res.start_pages[i] = childs[i]
	elif res is GusoPage:
		res._answers.assign(childs)
	elif res is GusoAnswer:
		for i in childs.size():
			res.Template_add_result(i, childs[i])
