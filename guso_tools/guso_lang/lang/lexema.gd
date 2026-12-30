extends RefCounted
class_name LGusoLexema

var type:String
var val:String
var start:int = 0
var line:int = 0

static func create(t:String,v:String,p:int,l:int) -> LGusoLexema:
	var r = LGusoLexema.new()
	r.type = t
	r.val = v
	r.start = p
	r.line = l
	return r

func _to_string() -> String:
	if val:
		return "%s:%s" % [type,val]
	else:
		return type
