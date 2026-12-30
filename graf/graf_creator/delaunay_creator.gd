@tool
extends GrafCreator
class_name GrafDelaunayCreator
@export var bidir:bool = 1

func _create(pts:PackedVector2Array,graf:Graf) -> void:
	for i in pts.size():
		var p:Vector2 = pts[i]
		var c:GrafNode = GrafNode.new()
		c.pos = p
		
		graf.append(c)
	
	var idx:PackedInt32Array = Geometry2D.triangulate_delaunay(pts)
	for i in range(0, idx.size(), 3):
		var ca:GrafNode = graf.at(idx[i + 0])
		var cb:GrafNode = graf.at(idx[i + 1])
		var cc:GrafNode = graf.at(idx[i + 2])
		
		ca.add_link(cb)
		cb.add_link(cc)
		cc.add_link(ca)
		if bidir:
			cb.add_link(ca)
			ca.add_link(cc)
			cc.add_link(cb)
	
