extends GusoGUINode
class_name GusoGUIPortrait

@export var pic:TextureRect
@export var face:TextureRect

var tw:Tween
func update(upd:GusoBB) -> void:
	if tw:tw.kill()
	tw = create_tween()
		
	if upd.has("pic") and upd.has("face"):
		tw.tween_property(pic,"modulate",Color.BLACK,0.1)
		tw.parallel().tween_property(face,"modulate",Color.BLACK,0.1)
		tw.chain().tween_callback(func():pic.texture = upd.pic)
		tw.tween_callback(func():face.texture = upd.face)
		tw.tween_property(pic,"modulate",Color.WHITE,0.1)
		tw.parallel().tween_property(face,"modulate",Color.WHITE,0.1)
	
	elif upd.has("pic"):
		tw.tween_property(pic,"modulate",Color.BLACK,0.1)
		tw.tween_callback(func():pic.texture = upd.pic)
		tw.tween_property(pic,"modulate",Color.WHITE,0.1)

	elif upd.has("face"):
		tw.tween_property(face,"modulate",Color.BLACK,0.1)
		tw.tween_callback(func():face.texture = upd.face)
		tw.tween_property(face,"modulate",Color.WHITE,0.1)

func reset() -> void:
	if tw:tw.kill()
	pic.texture = null
	face.texture = null
