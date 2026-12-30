@tool
extends UnitPropertyBarBase
class_name UnitPropertyDicreteBar
## only UI component

var nodes:Array[Control]

@export var z_scene:PackedScene
@export var o_scene:PackedScene

@onready var _dest: BoxContainer = $Bars
@export var h_v:bool = 1:
	set(val):
		h_v = val
		if not Engine.is_editor_hint():return
		if not is_node_ready():await ready
		if h_v:
			if not _dest is HBoxContainer:
				_replace_dest(HBoxContainer.new())
		else:
			if not _dest is VBoxContainer:
				_replace_dest(VBoxContainer.new())

@export var reversed_order:bool:
	set(val):
		reversed_order = val
		if is_node_ready():
			_upd_bars()

func _replace_dest(with:BoxContainer) -> void:
	var tmp = _dest
	_dest.replace_by(with)
	_dest = with
	_dest.name = "Bars"
	tmp.queue_free()
	_on_max_val_setted()
	_set_cur(_cur)

func _on_max_val_setted() -> void:
	var c = _dest.get_child_count()
	var diff = _max_val - c
	if diff >= 0:
		for i in diff:
			var e = z_scene.instantiate()
			_dest.add_child(e)
			var f = o_scene.instantiate()
			e.add_child(f)
			nodes.append(f)
	else:
		for i in range(c - 1,c + diff - 1,-1):
			var ch = _dest.get_child(i)
			nodes.erase(ch.get_child(0))
			ch.queue_free()
	_set_cur(_cur)
	
func _set_cur(new_val:float) -> void:
	#upd bars must be earlier condition check
	var old_val:float = _cur
	
	##hp may emitt negative values. size cant be negative
	_cur = clamp(new_val,0,_max_val)
	
	_upd_bars()

func _upd_bars() -> void:
	var count := nodes.size()
	for i in count:
		var n = nodes[i]
		var idx := (count - 1 - i) if reversed_order else i
		n.visible = idx < _cur
		
