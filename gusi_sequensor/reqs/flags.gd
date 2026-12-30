@tool
extends GusiReq
class_name GusiReqFlags

@export var flag:String
@export var except:bool = 0

func respond(c:GusiSeqCtx) -> bool:
	var has = c.flags.has(flag)
	return int(has) ^ int(except)

func _to_string() -> String:
	return "Req %s %s" % ["NOT" if except else "HAS", flag] 

func _validate_property(p: Dictionary) -> void:
	if p.name == "flag":
		p.hint = PROPERTY_HINT_ENUM
		p.hint_string = ",".join(GusiSeqContainer.cm_flags)
