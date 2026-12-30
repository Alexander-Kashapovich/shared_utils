@tool
extends Resource
class_name GusiSeqFilterRule
#PERSIST

@export var flag:String
@export var except:bool = 0
@export var length:int = 1

func respond(c:GusiSeqContainer) -> bool:
	var has = c.flags.has(flag)
	return int(has) ^ int(except)

func _to_string() -> String:
	return "Req %s %s" % ["NOT" if except else "HAS", flag] 

func _validate_property(p: Dictionary) -> void:
	if p.name == "flag":
		p.hint = PROPERTY_HINT_ENUM
		p.hint_string = ",".join(GusiSeqContainer.cm_flags)
