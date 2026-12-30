extends RefCounted
class_name LGusoCompiler

func compile(file_path:String) -> Array[LGusoResult]:
	var txt = UtilsIO.read_txt(file_path)
	return assemble(resolve(parse(tokenize(txt))))

func tokenize(txt:String) -> Array[LGusoLexema]:
	var lex = LGusoLexer.new()
	lex.init()
	return lex.exec(txt)

func parse(lexems:Array[LGusoLexema]) -> Array[LGusoSyntaxTree]:
	var handler = LGusoParser.new()
	return handler.exec(lexems)

func resolve(asts:Array[LGusoSyntaxTree]) -> Array[LGusoAST]:
	var handler:= LGusoResolver.new()
	var res:Array[LGusoAST] = []
	for ast in asts:
		res.append(handler.exec(ast))
	if handler.errors:
		for err in handler.errors:
			push_error(err)
		return []
	return res

func assemble(asts:Array[LGusoAST]) -> Array[LGusoResult]:
	var handler:= LGusoAssembler.new()
	var res:Array[LGusoResult] = []
	for ast in asts:
		res.append(handler.exec(ast))
	return res

static func validate_arg_names() -> void:
	var resolver = LGusoResolver.new()
	var assembler = LGusoAssembler.new()

	ScriptUtils.cls_db_setup()
	for type in LGusoAST.Type.values():
		var names = resolver._get_arg_names(type)
		var cls_name:String = assembler.CLASS_NAMES[type]
		var res = ScriptUtils.create(cls_name)
		var real_names = ScriptUtils.get_arg_name_list(res)
		for arg in names:
			if arg in real_names:
				continue
			if resolver.SPECIAL_RESOLVER.has(arg):
				continue
			var closest := UtilsStr.get_closest(arg, real_names)
			var msg := "%s has no arg '%s'" % [cls_name, arg]
			if closest != "":
				msg += ", did you mean '%s'?" % closest
			assert(false, msg)
	ScriptUtils.cls_db_exit()
	print("Validated")
	
