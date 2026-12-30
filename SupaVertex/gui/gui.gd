@tool
extends HBoxContainer
class_name SupaGUI

@onready var restore_but:Button = $RestoreBut
@onready var drag_but:Button = $DragBut
@onready var attract_but:Button = $AttractBut
@onready var vortex_but:Button = $VortexBut

signal new_tool(tool:int)

var cur:Button

func _enter_tree() -> void:
	if not is_node_ready(): return
	restore_but.set_pressed_no_signal(0)
	drag_but.set_pressed_no_signal(0)
	attract_but.set_pressed_no_signal(0)
	vortex_but.set_pressed_no_signal(0)

func _on_restore_but_toggled(toggled_on: bool) -> void: 
	emit_new_tool(SupaPlugin.RESTORE,toggled_on)
	cur = restore_but
func _on_drag_but_toggled(toggled_on: bool) -> void:
	emit_new_tool(SupaPlugin.DRAG,toggled_on)
	cur = drag_but
func _on_attract_but_toggled(toggled_on: bool) -> void:
	emit_new_tool(SupaPlugin.ATTRACTOR,toggled_on)
	cur = attract_but
func _on_vortex_but_toggled(toggled_on: bool) -> void:
	emit_new_tool(SupaPlugin.VORTEX,toggled_on)
	cur = vortex_but

func emit_new_tool(tool:int,b:bool) -> void:
	if not b:
		new_tool.emit(SupaPlugin.MAX_NULL)
	else:
		if cur:cur.set_pressed_no_signal(0)
		new_tool.emit(tool)
