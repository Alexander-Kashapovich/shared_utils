extends RefCounted
class_name LGusoResolver

const ARG_TYPES := {
	# Chain
	"type": TYPE_STRING,

	# Cont
	"freq_rate": TYPE_FLOAT,
	"intencity": TYPE_FLOAT,
	"flags": TYPE_PACKED_STRING_ARRAY,

	# Page / Answer
	"_textes": TYPE_PACKED_STRING_ARRAY,
	"fail_text": TYPE_STRING,
}

var SPECIAL_RESOLVER := {
	"type" : _chain_type
}

var errors:PackedStringArray

func resolve_type(keyword:String) -> LGusoAST.Type:
	match keyword:
		"Chain", "Ch", "C":
			return LGusoAST.Type.Chain
		"Cont", "Container", "Cnt", "Con":
			return LGusoAST.Type.Cont
		"Event", "Ev", "E":
			return LGusoAST.Type.Event
		"Page", "Pg", "P":
			return LGusoAST.Type.Page
		"MultiPage", "MPage", "MPg", "MP":
			return LGusoAST.Type.MultiPage
		"Answer", "Ans", "A":
			return LGusoAST.Type.Answer
		"ConditionalAnswer", "CondAnswer", "CAnswer", "CAns", "CA":
			return LGusoAST.Type.CondAnswer
		_:
			return -1

func _get_able_childs_type(type:LGusoAST.Type) -> Array[LGusoAST.Type]:
	match type:
		LGusoAST.Type.Chain:
			return [LGusoAST.Type.Cont]
		LGusoAST.Type.Cont:
			return [LGusoAST.Type.Event]
		LGusoAST.Type.Event:
			return [LGusoAST.Type.Page, LGusoAST.Type.MultiPage]
		LGusoAST.Type.Answer, LGusoAST.Type.CondAnswer:
			return [LGusoAST.Type.Page, LGusoAST.Type.MultiPage]
		LGusoAST.Type.Page, LGusoAST.Type.MultiPage:
			return [LGusoAST.Type.Answer, LGusoAST.Type.CondAnswer]
	return []

#OrderedArgs
func _get_arg_names(type:LGusoAST.Type) -> PackedStringArray:
	match type:
		LGusoAST.Type.Chain:
			return ["type"]
		LGusoAST.Type.Cont:
			return ["freq_rate", "intencity", "flags"]
		LGusoAST.Type.Event:
			return []
		LGusoAST.Type.Page:
			return []
		LGusoAST.Type.MultiPage:
			return ["_textes"]
		LGusoAST.Type.Answer:
			return []
		LGusoAST.Type.CondAnswer:
			return ["fail_text"]
	return []

func _get_nom_arg(type:LGusoAST.Type) -> String:
	match type:
		LGusoAST.Type.Chain:
			return "nom"
		LGusoAST.Type.Cont:
			return "nom"
		LGusoAST.Type.Event:
			return "nom"
		LGusoAST.Type.Page,LGusoAST.Type.MultiPage:
			return "_text"
		LGusoAST.Type.Answer,LGusoAST.Type.CondAnswer:
			return "_text"
		_:
			return ""

func tn(i:int) -> String:
	return LGusoAST.Type.keys()[i]

func _error(s:String) -> void:
	errors.append(s)

func exec(syntax:LGusoSyntaxTree) -> LGusoAST:
	var res = LGusoAST.new()
	if syntax.nom in [" ",""]:
		_error("FORGOT NOM at line %s" % syntax.line)
	res.nom = syntax.nom
	res.type = _type(syntax)
	res.args = _args(res.type,syntax)
	res.childs = _childs(res.type,syntax)
	return res

func _type(node:LGusoSyntaxTree) -> LGusoAST.Type:
	var t = resolve_type(node.keyword)
	if t == -1:
		_error("Cant resolve Type at line %d" % node.line)
	return t

func _args(type:LGusoAST.Type, syntax:LGusoSyntaxTree) -> Dictionary:
	var res:Dictionary
	var names := _get_arg_names(type)
	
	var ss = syntax.args.size()
	var ns = names.size()
	if ss > ns:
		_error("EXCESS ARGS  %s>%s at line %s" % [ss,ns,syntax.line])
		
	for i in mini(ss,ns):
		var arg_name := names[i]
		var arg_val := syntax.args[i]
		
		if SPECIAL_RESOLVER.has(arg_name):
			SPECIAL_RESOLVER[arg_name].call(res,arg_val)
		else:
			res[arg_name] = _literal(arg_val,ARG_TYPES[arg_name])
	res[_get_nom_arg(type)] = syntax.nom
	return res


func _literal(s:String, expected:int) -> Variant:
	match expected:
		TYPE_STRING:
			return s
		TYPE_INT:
			return s.to_int()
		TYPE_FLOAT:
			return s.to_float()
		TYPE_BOOL:
			return _bool(s)
		TYPE_PACKED_STRING_ARRAY:
			return PackedStringArray(s.split(","))
		TYPE_OBJECT:
			_error("No objects args")
			return null
		_:
			return null

func _bool(s:String) -> bool:
	match s.to_lower():
		"true", "1", "yes", "mandatory", "m":
			return true
		"false", "0", "no":
			return false
	_error("'%s' is not a bool" % [s])
	return false

func _childs(type:LGusoAST.Type,ast:LGusoSyntaxTree) -> Array[LGusoAST]:
	var res:Array[LGusoAST]
	for s_child in ast.childs:
		var ch = exec(s_child)
		var chs = _get_able_childs_type(type)
		if ch.type not in chs:
			_error("WRONG CHILD TYPE at line %s. %s , need %s" %
			 [ast.line,tn(type),chs.map(tn)])
		res.append(ch)
	return res

func _chain_type(res:Dictionary,val:String) -> void:
	match val:
		"Mandatory":
			res.mode = GusiSeqChain.Mode.Seq
			res.max_cycles = 1
		"Quest":
			res.mode = GusiSeqChain.Mode.Seq
			res.max_cycles = 1
		"Random":
			res.mode = GusiSeqChain.Mode.Random
			res.max_cycles = 9999
			
