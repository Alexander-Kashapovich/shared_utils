extends RefCounted
class_name LGusoSyntaxTree

##Type
var keyword:String
#AnyIDENT
var nom:String
#All after name to COLON or NEWLINE
var args:PackedStringArray
#After COLON
var childs:Array[LGusoSyntaxTree]
#For validator
var line:int

func string(deep:int = 0) -> String:
	var res:String
	res += "%-4s" % ("%d:" % line)
	res += "_\t".repeat(deep)
	res += "%s %s %s" % [keyword, nom, args]
	for ch in childs:
		res += "\n" + ch.string(deep + 1)
	return res

func _to_string() -> String:
	return string()
