@tool
extends GusoAction
class_name GusoGUIAction

@export var node_name:String

@export_group("util")
@export var upd:GusoBB
@export_group("")

@export var portr_hint:Texture2D:
	set(val):
		portr_hint = val
		if val:
			if not upd:upd = GusoBB.new()
			upd._data.pic = val

@export var face_hint:Texture2D:
	set(val):
		face_hint = val
		if val:
			if not upd:upd = GusoBB.new()
			upd._data.face = val

var _node:GusoGUINode
func setup(bb:GusoBB) -> void:
	assert(node_name)
	_node = bb.gui.get(node_name)
	assert(_node)

func execute() -> int:
	_node.update(upd)
	return 0

func is_with_choise() -> bool:
	return 0

func _to_string() -> String:
	return "GUI Mutator"
