extends Control
class_name SoleLocation

@export var nom:String
@export var bg_music:AudioStream

@export var _zones_dest:Node

signal setuped(ctx:SoleGlobalCtx)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_highlight()

func _highlight() -> void:
	for z:SoleZone in _zones_dest.get_children():
		z.highligthed.emit()
	var tw = create_tween()
	tw.tween_interval(0.5)
	tw.tween_callback(_unhighlight)

func _unhighlight() -> void:
	for z:SoleZone in _zones_dest.get_children():
		z.unhighlighted.emit()

func setup(global:SoleGlobalCtx) -> void:
	var main:SoleMain = get_parent()
	for z:SoleZone in _zones_dest.get_children():
		z.setup(global,main)
	global.main.sound.play_music(bg_music)
	setuped.emit(global)

func on() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	modulate = Color.WHITE

func off() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	modulate = Color.DIM_GRAY
	
