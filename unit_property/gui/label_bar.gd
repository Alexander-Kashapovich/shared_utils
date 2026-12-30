@tool
extends UnitPropertyBarBase
class_name LabelBar

@export var bar_name := "NAME":
	set(val):
		bar_name = val
		_redraw()

@export var is_vertical := false:
	set(val):
		is_vertical = val
		_redraw()

@export var back_color := Color(0.15, 0.15, 0.15):
	set(val):
		back_color = val
		_redraw()

@export var fill_color := Color(0.8, 0.2, 0.2):
	set(val):
		fill_color = val
		_redraw()

var _back := ColorRect.new()
var _fill := ColorRect.new()
var _label := Label.new()

func _ready() -> void:
	for c: Control in [_back, _fill, _label]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c, false, Node.INTERNAL_MODE_BACK)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	resized.connect(_redraw)
	_redraw()

func _set_cur(new_val: float) -> void:
	var diff := new_val - _cur
	super(new_val)
	_redraw()
	if not is_zero_approx(diff):
		var edge := Vector2(_fill.size.x, size.y * 0.5)
		if is_vertical:
			edge = Vector2(size.x * 0.5, _fill.position.y)
		modified.emit(diff, global_position + edge)

func _on_max_val_setted() -> void:
	_redraw()

func _redraw() -> void:
	if not is_node_ready():
		return
	var ratio := clampf(_cur / _max_val, 0.0, 1.0)
	_back.color = back_color
	_back.size = size
	_fill.color = fill_color
	if is_vertical:
		_fill.size = Vector2(size.x, size.y * ratio)
		_fill.position = Vector2(0.0, size.y - _fill.size.y)
	else:
		_fill.size = Vector2(size.x * ratio, size.y)
		_fill.position = Vector2.ZERO
	var text := "%.1f  %d%%" % [_cur, roundi(ratio * 100.0)]
	if bar_name:
		text = bar_name + ("\n" if is_vertical else ": ") + text
	_label.text = text
	_label.size = size
