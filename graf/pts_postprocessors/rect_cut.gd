@tool
extends GrafPtsPostProcessor
class_name GrafPtsRectCutter

@export var LT:Vector2
@export var RT:Vector2

@export var size:Vector2:
	set(val):
		size = val
		margin = margin

@export var margin:float:
	set(val):
		margin = val
		LT = Vector2.ONE * margin
		RT = size - LT

func _use(pts:PackedVector2Array) -> void:
	var itodel:PackedInt32Array
	
	for i in pts.size():
		var p = pts[i]
		if (p.x < LT.x or 
			p.y < LT.y or
			p.x > RT.x or
			p.y > RT.y
			):
			itodel.append(i)
	
	itodel.sort()
	itodel.reverse()

	for i in itodel:
		pts.remove_at(i)
