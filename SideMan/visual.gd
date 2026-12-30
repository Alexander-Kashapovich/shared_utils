extends Node2D
class_name Visual

@export var _sp:AnimatedSprite2D

var _flipped:bool = false
var _k:float

func turn(dir:float) -> void:
	scale.x = dir

@rpc("call_local","reliable")
func set_tex(a:String,f:Vector2) -> void:
	if _sp.sprite_frames.has_animation(a):
		_setup_offset(a,f)
		_sp.play(a)
	else:
		push_warning("NO ANIM",a)

func to_end() -> void:
	assert(!_sp.sprite_frames.get_animation_loop(_sp.animation))
	_sp.frame = _sp.sprite_frames.get_frame_count(_sp.animation) - 1

func _setup_offset(a:String,f:Vector2) -> void:
	var sz := _sp.sprite_frames.get_frame_texture(a,0).get_size()
	_sp.offset = Vector2(
		-sz.x * 0.5,
		-sz.y) + f

#top half for projectile targeting
func get_rect() -> Rect2:
	var sz := _sp.sprite_frames.get_frame_texture(_sp.animation,0).get_size()
	var r:Rect2 = Rect2(Vector2.ZERO,sz)
	var ungrow := r.size.x * 0.2
	if _flipped:
		return r.grow_individual(-ungrow, -r.size.y * 0.5, -ungrow, 0)
	return r.grow_individual(-ungrow, 0, -ungrow, -r.size.y * 0.5)
