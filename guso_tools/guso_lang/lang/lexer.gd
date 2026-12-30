@tool
extends RefCounted
class_name LGusoLexer

#rule : type
var _tokens:PackedStringArray = [
	"#[^\n]*", "COMMENT",
	"[A-Za-z_][A-Za-z0-9_]*", "IDENT",
	"[0-9]+(\\.[0-9]+)?", "NUMBER",
	"\"[^\"\n]*\"", "STRING",
	":", "COLON",
	"@", "AT",
	"=", "EQ",
	",", "COMMA",
	"\n", "NEWLINE",
	"[ ]+", "SKIP"
]

var rules:Dictionary[int,RegEx]
var symbol_names:Dictionary[int,String]

func init() -> void:
	rules.clear()
	symbol_names.clear()
	
	for i in _tokens.size() / 2:
		rules[i] = RegEx.create_from_string("\\G(?:" + _tokens[i*2] + ")")
		symbol_names[i] = _tokens[i*2 + 1]

func exec(txt:String) -> Array[LGusoLexema]:
	var res:Array[LGusoLexema]
	var pos:int = 0
	var it = 0
	var is_newline:bool = 1
	var tab:int = 0
	var line:int = 1
	while pos < txt.length():
		it += 1
		assert(it < 10000,"LEXER OVERWHILE")
		
		if is_newline:
			var cur_tab = 0
			
			while txt[pos] == "\t":
				pos += 1
				cur_tab += 1
				if pos >= txt.length():break
				
			if cur_tab > tab:
				for t in abs(cur_tab - tab):
					res.append(
						LGusoLexema.create("->","",pos,line)
					)
				tab = cur_tab
			elif cur_tab < tab:
				for t in abs(cur_tab - tab):
					res.append(
						LGusoLexema.create("<-","",pos,line)
					)
				tab = cur_tab
			is_newline = 0
		
		var matches:Dictionary[int,RegExMatch]
		for i in rules:
			var reg = rules[i]
			var mtch = reg.search(txt,pos)
			if mtch:
				matches[i] = mtch
		
		var best:int = -1
		var best_l:int
		for i in matches:
			var l = matches[i].get_string(0).length()
			if l > best_l:
				best_l = l
				best = i
		
		if best == -1:
			res.append(
				LGusoLexema.create("FAIL",str(pos),pos,line)
			)
			return res
		
		var mtch = matches[best]
		pos = mtch.get_end(0)
		line += mtch.get_string().count("\n")
		var sym = symbol_names[best]
		match sym:
			"COMMENT","SKIP":
				continue
			"IDENT","NUMBER":
				res.append(
					LGusoLexema.create(sym,mtch.get_string(0),mtch.get_start(0),line)
					)
			"STRING":
				var s = mtch.get_string(0).trim_prefix("\"").trim_suffix("\"")
				res.append(
					LGusoLexema.create(sym,s,mtch.get_start(0),line)
					)
			_:
				res.append(
					LGusoLexema.create(sym,"",mtch.get_start(0),line)
					)
				if sym == "NEWLINE":
					is_newline = 1
	
	res.append(LGusoLexema.create("END","",pos,line))
	return res
		
