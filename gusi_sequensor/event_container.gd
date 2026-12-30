@tool
extends Resource
class_name GusiSeqContainer

const cm_flags:Array[StringName] = [
	"Main",
	"Fight",
	"EliteFight",
	"Boss",
	"Quest",
	"Heal",
	"Shop"
]

## Main content
@export var nom:String = "FORGOT"
@export var event:GusoEvent

@export_category("Evaluation/Selection")
## Soft rules
@export_range(0,1,1e-4,"hide_control") var freq_rate:float = 1.0
@export_range(0,1,1e-4,"hide_control") var intencity:float = 1.0

## Strict rules
@export var flags:PackedStringArray
@export var reqs:Array[GusiReq]

@export_category("Posledice")
@export var after_filters:Array[GusiSeqFilterRule]
@export var after_evaluators:Array[GusiSeqEvalRule]

func _to_string() -> String:
	return nom

func _validate_property(p:Dictionary) -> void:
	if p.name == "flags":
		p.hint = PROPERTY_HINT_TYPE_STRING
		p.hint_string = "%d/%d:%s" % [
			TYPE_STRING, 
			PROPERTY_HINT_ENUM, 
			",".join(cm_flags)]
