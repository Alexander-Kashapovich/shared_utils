@tool
extends EditorSyntaxHighlighter

const COMMENT:Dictionary = {"color":Color.DARK_CYAN}
const FAIL:Dictionary = {"color":Color.RED}

const BIG_TYPE:Dictionary = {"color":Color.ALICE_BLUE}
const EVENT_TYPE:Dictionary = {"color":Color.ORANGE}
const PAGE_TYPE:Dictionary = {"color":Color.SKY_BLUE}
const ANSWER_TYPE:Dictionary = {"color":Color.CHOCOLATE}

const NOM:Dictionary = {"color":Color.GREEN_YELLOW}
const OTH:Dictionary = {"color":Color.GRAY}

func _get_name() -> String:
	return "GusoHighliter"

func _get_supported_languages() -> PackedStringArray:
	return PackedStringArray(["gust"])

func _create() -> EditorSyntaxHighlighter:
	var instance = get_script().new()
	instance.init_lexer()
	return instance

var lexer:LGusoLexer
var reolver:LGusoResolver

func init_lexer() -> void:
	lexer = LGusoLexer.new()
	lexer.init()
	reolver = LGusoResolver.new()

func _get_line_syntax_highlighting(line: int) -> Dictionary:
	var txt := get_text_edit().get_line(line)
	if txt.dedent().left(1) == "#":
		return {0:COMMENT}
	
	var lexems := lexer.exec(txt)
	var res:Dictionary
	var pos:int = 0 
	
	#Tabs
	while not lexems.is_empty():
		var lexema = lexems.front()
		if lexema.type == "IDENT":
			break
		elif lexema.type == "->":
			lexems.pop_front()
		else:
			return {0:FAIL}
	
	#Type
	while not lexems.is_empty():
		var lexema = lexems.pop_front()
		match reolver.resolve_type(lexema.val):
			LGusoAST.Type.Chain,LGusoAST.Type.Cont:
				res.get_or_add(lexema.start,BIG_TYPE)
				break
			LGusoAST.Type.Event:
				res.get_or_add(lexema.start,EVENT_TYPE)
				break
			LGusoAST.Type.Page,LGusoAST.Type.MultiPage:
				res.get_or_add(lexema.start,PAGE_TYPE)
				break
			LGusoAST.Type.Answer,LGusoAST.Type.CondAnswer:
				res.get_or_add(lexema.start,ANSWER_TYPE)
				break
			_:
				res.get_or_add(lexema.start,FAIL)
				
	#Name
	while not lexems.is_empty():
		var lexema = lexems.pop_front()
		if lexema.type == "IDENT":
			res.get_or_add(lexema.start,NOM)
			break
			
	#Args
	while not lexems.is_empty():
		var lexema = lexems.pop_front()
		match lexema.type:
			_:
				res.get_or_add(lexema.start,OTH)
	return res

#var _tokens:PackedStringArray = [
	#"#[^\n]*", "COMMENT",
	#"[A-Za-z_][A-Za-z0-9_]*", "IDENT",
	#"[0-9]+(\\.[0-9]+)?", "NUMBER",
	#"\"[^\"\n]*\"", "STRING",
	#":", "COLON",
	#"@", "AT",
	#"=", "EQ",
	#",", "COMMA",
	#"\n", "NEWLINE",
	#"[ ]+", "SKIP"
#]
