extends RefCounted
class_name LGusoAST

enum Type{
	Chain,
	Cont,
	Event,
	Page,
	MultiPage,
	Answer,
	CondAnswer
}

var type:Type
var nom:String
var args:Dictionary

var childs:Array[LGusoAST]
var line:int

func string(deep:int = 0) -> String:
	var res:String
	res += "%s:" % line
	res += "\t".repeat(deep)
	res += "%s %s %s" % [Type.keys()[type], nom, args]
	for ch in childs:
		res += "\n" + ch.string(deep + 1)
	return res

func _to_string() -> String:
	return string()
