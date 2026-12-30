@tool
extends Node2D
class_name TerrainDrawer

var data:ChunksData = ChunksData.new()

func set_draw(_data:ChunksData) -> void:
	data = _data
	queue_redraw()
	
func _draw() -> void:
	for i in data.pts.size():
		draw_texture(data.texs[i],data.pts[i])
