extends Node
class_name FXMngSigletone

@export var text_scene:PackedScene

func add_text(pos:Vector2,txt:String) -> void:
	var inst:TextFX = text_scene.instantiate()
	add_child(inst)
	inst.global_position = pos
	inst.start(txt,0,0,Color.WHITE)
