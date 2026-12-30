@tool
extends Control
class_name GusoVisualBlock

@export var _pic:TextureRect

@export var _trans_time:float = 0.25

var _prev:int
var _tw:Tween

func set_pic(t:Texture2D) -> void:
	if hash(t) == _prev:return
	_prev = hash(t)
	
	_pic.material.set_shader_parameter("prev",_pic.texture)
	_pic.material.set_shader_parameter("value",0.0)
	_pic.texture = t
	
	if _tw:_tw.kill()
	_tw = create_tween()
	_tw.tween_method(func(x:float) -> void:
		_pic.material.set_shader_parameter("value",x),
		0.0,1.0,_trans_time
		)
		
