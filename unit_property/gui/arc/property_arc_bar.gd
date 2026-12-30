@tool
extends UnitPropertyBarBase
class_name UnitPropertyArcBar

@onready var drawer:ArcDrawer = $Drawer

func _set_cur(new_val:float) -> void:
	_cur = new_val
	drawer.p = new_val / _max_val
	drawer.queue_redraw()
	
