@tool
extends Node
class_name RoadBuilder

var astar:AStar2D
func _create_hex_astar(points:PackedVector3Array,grid:Vector2i) -> void:
	astar = AStar2D.new()
	for i in points.size():
		var w = points[i].z
		#water
		if w < -0.5: continue
		#default ground
		elif w < 0:
			w = (1 + w)*25
		#hills
		else:
			w = (1+w)*20
		astar.add_point(i,Vector2(points[i].x,points[i].y),w)
	
	for id in points.size():
		if astar.has_point(id):
			for i in HeightMapGenerator.get_hex_neighbors(id,grid):
				if astar.has_point(i): astar.connect_points(id, i)
