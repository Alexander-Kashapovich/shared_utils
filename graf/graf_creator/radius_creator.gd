@tool
extends GrafCreator
class_name GrafRadiusCreator

@export var r:float = 20

enum Type
{
	# a <-> b
	Bidir,
	# a -> b (a.p - c < b.p - c)
	MonodirToCenter,
	# a -> b (m_angle b > a)
	ModoitClockwise,
	# a -> b (a.links < b.links)
	MonodirLessDegree
}
@export var type:Type

func _create(pts:PackedVector2Array,graf:Graf) -> void:
	var dists:Dictionary[int,PackedInt32Array] = _calc_dists(pts)
	
	for i in pts.size():
		var c:GrafNode = GrafNode.new()
		c.pos = pts[i]
		graf.append(c)
	
	var center:Vector2 = (GrafMasterFunc.get_pos_centroid(graf.get_nodes()) if 
				(type == Type.MonodirToCenter or
				type == Type.ModoitClockwise) else 
				Vector2.ZERO)
	
	var order = range(pts.size())
	if type == Type.MonodirLessDegree:
		Utils.shuffle(order,Utils.hash_point(center))
		
	for id in order:
		var from = graf.at(id)
		for n_id in dists[id]:
			var to = graf.at(n_id)
			
			match type:
				Type.MonodirToCenter:
					var a = (from.pos - center).length_squared()
					var b = (to.pos - center).length_squared()
					var mini = from if a <= b else to
					var maxi = from if a > b else to
					maxi.add_link(mini)
					
				Type.MonodirLessDegree:
					var a = from.links.size()
					var b = to.links.size()
					var mini = from if a <= b else to
					var maxi = from if a > b else to
					maxi.add_link(mini)
					
				Type.ModoitClockwise:
					var a = from.pos - center
					var b = to.pos - center
					if a.cross(b) > 0:
						from.add_link(to)
					else:
						to.add_link(from)
						
				Type.Bidir:
					from.add_link(to)
					to.add_link(from)

func _calc_dists(pts:PackedVector2Array) -> Dictionary[int,PackedInt32Array]:
	var res:Dictionary[int,PackedInt32Array]
	var rsq = r**2
	for i in pts.size():
		var idx:PackedInt32Array

		for j in pts.size():
			if i == j:continue
			
			if pts[i].distance_squared_to(pts[j]) < rsq:
				idx.append(j)
		res[i] = idx
	return res
