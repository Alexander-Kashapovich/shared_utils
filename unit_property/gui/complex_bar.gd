@tool
extends UnitPropertyBarBase
class_name ComplexBar

@export var bars:Array[UnitPropertyBarBase]


func setup(prop:UnitProperty) -> void:
	for bar in bars:
		bar.setup(prop)

func setup_manual(mod_sig:Signal,max_sig:Signal,max_val:float,val:float) -> void:
	for bar in bars:
		bar.setup_manual(mod_sig,max_sig,max_val,val)
	
##dbg only
func _set_cur(new_val:float) -> void:
	if not Engine.is_editor_hint():return
	_cur = new_val
	for bar in bars:
		bar._set_cur(new_val)

func _on_max_val_setted() -> void:
	if not Engine.is_editor_hint():return
	for bar in bars:
		bar._set_max(_max_val)
