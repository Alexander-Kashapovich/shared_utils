@tool
extends Resource
class_name GusiSeqEvalRule
#PERSIST

@export var flag:String
@export var val:float = 0.5
@export var except:bool = 0
@export var length:int = 1

func evaluate(c:GusiSeqContainer) -> float:
	var has = int(c.flags.has(flag))
	if c.flags.has(flag):
		pass
	#has flag   1
	#has except 0
	#not flag   0
	#not except 1
	
	return val * (has ^ int(except))

func _to_string() -> String:
	return "Add %s for %s %s" % [val,"NOT" if except else "HAS", flag] 

func _validate_property(p: Dictionary) -> void:
	if p.name == "flag":
		p.hint = PROPERTY_HINT_ENUM
		p.hint_string = ",".join(GusiSeqContainer.cm_flags)
