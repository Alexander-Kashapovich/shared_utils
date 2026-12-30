extends Control
class_name SoleMain

@export var fx_mng:SoleFXMng
@export var _guso_main:GusoEventHandler
@export var _journal:SoleJournalFrame
@export var _help:SoleHelpFrame
@export var sound:SoleSound

@export var _gl:SoleGlobalCtx

@export var _tooltip_label:Label
var _location:SoleLocation

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func _ready() -> void:
	_gl.setup(self)
	_help.setup(_gl)
	_journal.setup(_gl)
	
	_guso_main.event_end.connect(_to_map)
	
	_location = load(_gl.last_location).instantiate()
	
	var dbg := $GlobalCtxDbg
	_gl.flags_modified.connect(func(s) -> void:dbg.text = str(_gl))
	dbg.text = str(_gl)
	
	_gl.flags_modified.connect(func(s:String):fx_mng.spawn_text(s))
	
	add_child(_location)
	move_child(_location,0)
	_location.setup(_gl)
	_tooltip_label.text = _location.nom
	to_event(_gl.intro_event)

func switch_location(to:SoleLocation) -> void:
	var prev := _location
	_location = to
	add_child(_location)
	move_child(_location,0)
	_location.setup(_gl)
	_location.modulate = Color.TRANSPARENT
	_tooltip_label.text = _location.nom
	
	var tw := create_tween()
	tw.tween_property(prev,"modulate",Color.BLACK,0.1)
	tw.tween_callback(prev.queue_free)
	tw.tween_property(_location,"modulate",Color.WHITE,0.1)

func to_event(e:GusoEvent) -> void:
	_location.off()
	_guso_main.enter(e,_gl)

func _to_map() -> void:
	_location.on()

func set_tooltip(s:String) -> void:
	_tooltip_label.text = s

func reset_tooltip() -> void:
	_tooltip_label.text = _location.nom
	
