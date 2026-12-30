@abstract
extends Control
class_name UnitPropertyBarBase
## only UI component

@export  var _max_val:float = 10:
	set(val):
		_max_val = val
		if not Engine.is_editor_hint():return
		if not is_node_ready():await ready
		_on_max_val_setted()

@export var _cur:float = 5

@export var sas:float:
	set(val):
		if not Engine.is_editor_hint():return
		if not is_node_ready():await ready
		_set_cur(val)
		sas = _cur

signal modified(val:float,pos:Vector2)

##get max val and connect modified() signal
func setup(prop:UnitProperty) -> void:
	assert(prop,"NOPROP")
	setup_manual(
		prop.modified,
		prop.max_modified,
		prop.capacity(),
		prop.left())

func setup_manual(mod_sig:Signal,max_sig:Signal,max_val:float,val:float) -> void:
	mod_sig.connect(_set_cur)
	max_sig.connect(_set_max)
	_set_max(max_val)
	_set_cur(val)

func _set_cur(new_val:float) -> void:
	_cur = new_val

func _set_max(val:float) -> void:
	_max_val = val
	_set_cur(_cur)
	_on_max_val_setted()

func _on_max_val_setted() -> void:
	pass
