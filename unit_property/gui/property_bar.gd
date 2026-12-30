@tool
extends UnitPropertyBarBase
class_name UnitPropertyBar
## only UI component

@export var val_bar:ColorRect
@export var tmp_bar:ColorRect

@export var val_c:Color:
	set(val):
		val_c = val
		val_bar.color = val

func _ready() -> void:
	set_process(0)

func _set_cur(new_val:float) -> void:
	#upd bars must be earlier condition check
	var old_val:float = _cur
	
	##hp may emitt negative values. size cant be negative
	_cur = clamp(new_val,0,_max_val)
	
	_upd_bars()
	set_process(1)
	modified.emit(_cur - old_val,val_bar.position + val_bar.size)

func _upd_bars() -> void:
	val_bar.anchor_right = _cur / _max_val

func _process(delta: float) -> void:
	tmp_bar.anchor_right = lerpf(tmp_bar.anchor_right, val_bar.anchor_right, minf(delta, 1.0))

	var diff := val_bar.anchor_right - tmp_bar.anchor_right
	if diff > 0.01 or absf(diff) < 0.001:
		tmp_bar.anchor_right = val_bar.anchor_right
		set_process(false)
