@tool
extends Label
class_name DBGSoleZoneLabel

static var go:bool = 1

func _ready() -> void:
	if not go:
		text = ""
		return
	var p:SoleZone = get_parent()
	p.resized.connect(queue_redraw)
	resized.connect(queue_redraw)
	p.gui_input.connect(func(x):queue_redraw())
	queue_redraw()

func _draw() -> void:
	if not go:return
	_upd()
	var p:SoleZone = get_parent()
	var r = p.get_rect()
	r.position = r.position * get_global_transform()
	draw_rect(r,Color("fff4"),1)

func _upd() -> void:
	if not go:return
	var p:SoleZone = get_parent()
	text = p.name + "\n"
	if p.dtree:
		text += p.dtree.get_tree_string(p._ctx)
	else:
		text = "MISS DTREE"
