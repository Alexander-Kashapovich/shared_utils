extends Node2D
class_name TextFX

@onready var label:RichTextLabel = $Label
signal died

func start(t:String,i:bool,b:bool,col:Color) -> void:
	label.position *= 0
	label.scale *= 0
	label.clear()

	if b:label.push_bold()
	if i:label.push_italics()
	label.push_color(col)
	label.push_outline_size(4)
	label.append_text(t)
	label.pop_all()
	
	var x:float = label.position.x + randi_range(-40,40)
	var y:float = label.position.y - randi_range(120,180)
	
	var tw = create_tween()
	tw.tween_property(label,"scale",Vector2.ONE,0.5)
	tw.parallel().tween_property(label,"position",Vector2(x,y),1.2)
	tw.tween_callback(finish)

func finish() -> void:
	var tw = create_tween()
	tw.tween_property(label,"modulate",Color.TRANSPARENT,0.5)
	tw.tween_callback(_die)

func _die() -> void:
	died.emit()
	queue_free()
