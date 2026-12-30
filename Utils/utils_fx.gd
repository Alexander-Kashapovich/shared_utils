extends Node
class_name UtilsFX


static func play_warn(node:CanvasItem,t:float = 0.05) -> void:
	var tw:Tween = node.create_tween()
	
	tw.tween_property(node,"modulate",Color.RED,0.08)
	tw.tween_property(node,"modulate",Color.WHITE,0.08)
	tw.set_loops(3)
