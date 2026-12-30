@tool
extends Control
class_name GusoAnswerBlock
## disabled at ready
## enabled at setuped
## disabled after choosing
## Input from mouse click and digits 0-9
## Requres labels as children

@export var text:GusoTextBlock
@export var skip_choises:bool = 0

var possibilites:Dictionary[int,bool]
var data:Dictionary[int,GusoAnswer]

@export var _labels:Array[RichTextLabel]

@export var _stylebox_default:StyleBoxFlat
@export var _stylebox_hover:StyleBoxFlat
@export var _stylebox_unable:StyleBoxFlat
@export var _unable_text_color:Color
@export_range(1e-4,1,1e-2) var _skip_thres:float = 0.1

signal chosen(a:GusoAnswer)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.is_echo():
			if event.keycode >= KEY_1 and event.keycode <= KEY_1 + count() - 1:
				try_choose(event.keycode - KEY_1)

func _ready() -> void:
	_setup_connections()
	off()

func _setup_connections() -> void:
	for button_id:int in count():
		var label:RichTextLabel = at(button_id)
		label.gui_input.connect(func(x:InputEvent):_handle_click(x,button_id))
		label.mouse_entered.connect(func():_hover_button(button_id))
		label.mouse_exited.connect(func():_unhover_button(button_id))
		possibilites[button_id] = 0

func count() -> int:
	return _labels.size()

func at(i:int) -> RichTextLabel:
	return _labels[i]

func all() -> Array[RichTextLabel]:
	return _labels

func _process(_delta: float) -> void:
	if !text.is_active() and Input.is_action_pressed("ui_accept"):
		if possibilites[0]:
			set_process(0)
			await get_tree().create_timer(_skip_thres).timeout
			try_choose(0)

func _handle_click(event:InputEvent,id:int) -> void:
	if event is InputEventMouseButton:
		if event.pressed:
			try_choose(id)

func _hover_button(id:int) -> void:
	if not possibilites[id]:return
	var label:RichTextLabel = at(id)
	label.add_theme_stylebox_override("normal",_stylebox_hover)

func _unhover_button(id:int) -> void:
	var label:RichTextLabel = at(id)
	label.add_theme_stylebox_override("normal",_stylebox_default)

func _set_label_valid(id:int) -> void:
	var label:RichTextLabel = at(id)
	label.remove_theme_color_override("default_color")
	label.add_theme_stylebox_override("normal",_stylebox_default)

func _set_label_invalid(id:int) -> void:
	var label:RichTextLabel = at(id)
	label.add_theme_color_override("default_color", _unable_text_color)
	label.add_theme_stylebox_override("normal",_stylebox_unable)

func try_choose(id:int) -> void:
	if possibilites[id]:
		var ans := data[id]
		off()
		chosen.emit(ans)

func set_new_answers(answers:Array[GusoAnswer]) -> void:
	assert(!answers.is_empty(),"EMPTY")
	assert(answers.size() <= get_child_count(),"LACK OF LABELS")
	
	for p in possibilites:
		possibilites[p] = 0
	
	for label:RichTextLabel in all():
		label.clear()
		label.visible = 0

	for id in answers.size():
		
		var label:RichTextLabel = at(id)
		label.visible = 1
		
		#digit
		label.append_text("[outline_size=5] %s: [/outline_size]" % (id + 1))
		#text
		var ans:GusoAnswer = answers[id]
		label.append_text(ans.get_text())
		var valid:bool = ans.is_valid()
		
		if valid:_set_label_valid(id)
		else:_set_label_invalid(id)
			
		possibilites[id] = valid
		data[id] = ans
	on()

func off() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	set_process(0)
	data.clear()

func on() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	if not (data.size() > 1 and not skip_choises):
		set_process(1)
