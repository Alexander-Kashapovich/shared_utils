@tool
extends RefCounted
class_name LGusoParser

var pos:int
var lexems:Array[LGusoLexema]

func exec(lxms:Array[LGusoLexema]) -> Array[LGusoSyntaxTree]:
	pos = -1
	lexems = lxms
	
	var trees:Array[LGusoSyntaxTree]
	
	while not _is_end():
		var lex = _advance()
		if lex.type in ["NEWLINE","END","->","<-"]:
			continue
		else:
			trees.append(_parse(lex.val))
			
	lexems = []
	return trees

func _advance() -> LGusoLexema:
	pos += 1
	return lexems[pos]

func _predict() -> LGusoLexema:
	return lexems[pos + 1] if pos + 1 < lexems.size() else null

func _passed() -> PackedStringArray:
	return lexems.slice(0,pos+1)
func _left() -> PackedStringArray:
	return lexems.slice(pos + 1)

func _is_end() -> bool:
	return pos == lexems.size() - 1

func _parse(keyword:String) -> LGusoSyntaxTree:
	var node = LGusoSyntaxTree.new()
	#from prev ident
	node.keyword = keyword
	var cur = _advance()
	node.nom = cur.val
	node.line = cur.line
	
	if not _collect_args(node):
		return node
	if not _is_good_colon():
		return node
	_collect_children(node)
	return node

func _collect_args(node:LGusoSyntaxTree) -> bool:
	while not _is_end():
		var lex = _advance()
		match lex.type:
			"IDENT","STRING","NUMBER":
				node.args.append(lex.val)
			"COLON":
				break
			"FAIL":
				push_error("PARSING FAIL at line %s" % lex.line)
				return 0
			"NEWLINE","END":
				return 0
	return 1

func _is_good_colon() -> bool:
	var next = _advance()
	var nnext = _predict()
	if next.type == "NEWLINE" and nnext and nnext.type == "->":
		return 1
	else:
		push_error("FAKE CHILDREN's COLON,line ",next.line)
	return 0

func _collect_children(node:LGusoSyntaxTree) -> void:
	while not _is_end():
		var lex = _advance()
		match lex.type:
			"->":
				lex = _advance()
				node.childs.append(_parse(lex.val))
			"<-","END":
				return
			"FAIL":
				push_error("FAIL at line %s" % lex.line)
				return
			_:
				node.childs.append(_parse(lex.val))
