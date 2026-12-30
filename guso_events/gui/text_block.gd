@tool
extends RichTextLabel
class_name GusoTextBlock

@export var _stoppers:Dictionary[String,float]

#char per sec
@export var _base_speed:float = 20.0
@export var _skip_mul:float = 8.0

var _queue:String
var _cur:int = 0
var _acc:float
var _speed:float
var _is_active:bool

func _ready() -> void:
	off()

func setup(s:String) -> void:
	clear()
	append_text(s)
	visible_characters = 0
	_queue = get_parsed_text()
	_cur = 0
	_acc = 0
	on()

func _process(delta: float) -> void:
	if Input.is_action_pressed("ui_accept"):
		_speed = _base_speed * _skip_mul
	else :
		_speed = _base_speed
		
	if _acc > 0:
		_acc -= delta * _speed/_base_speed
	else:
		var incr:int = ceili(delta * _speed)
		if _cur + incr >= _queue.length():
			visible_characters = get_total_character_count()
			off()
		else:
			for sym_i in incr:
				var next := _queue[_cur]
				_cur += 1
				visible_characters += 1
				
				if _stoppers.has(next):
					_acc += _stoppers[next]
					break
func on() -> void:
	set_process(1)
	_is_active = 1
	
func off() -> void:
	set_process(0)
	set_deferred("_is_active",0)

func is_active() -> bool:
	return _is_active
