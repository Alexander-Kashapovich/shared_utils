@tool
extends Control
class_name SoleZone

@export var dtree:SoleDesicionTree
@export_multiline var _tooltip:String = "FORGOT"
@export_multiline var _tooltip_unaviable:String = "FORGOT"

var _main:SoleMain
var _ctx:SoleGlobalCtx

var _aviable:bool = 1

signal hovered
signal unhovered
signal highligthed
signal unhighlighted
signal clicked

func setup(ctx:SoleGlobalCtx,main:SoleMain) -> void:
	_main = main
	_ctx = ctx
	_ctx.flags_modified.connect(_setup)
	gui_input.connect(_click_handle)
	
	_setup()

func _setup() -> void:
	pass

func _click_handle(e:InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.pressed and _aviable:
			_click()

func _click() -> void:
	if dtree and dtree.root:
		dtree.execute(_ctx)
	else:
		push_warning("NO DTREE at %s" % name)
	clicked.emit()

func _hover() -> void:
	_main.set_tooltip(_tooltip if _aviable else _tooltip_unaviable)
	hovered.emit()

func _unhover() -> void:
	_main.reset_tooltip()
	unhovered.emit()
