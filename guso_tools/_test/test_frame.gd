@tool
extends GusoEventFrame
class_name DBGEventFrame

static func get_required_keys() -> PackedStringArray:
	return ["name"]

func setup(bb:GusoBB,map:Dictionary[String,String]) -> void:
	$"1/Nom".text = "Nom: " + bb.get(map["name"])
	$"1/Button".pressed.connect(_finish.bind(0))

func start() -> void:
	$"1/Nom".text += " Started"
