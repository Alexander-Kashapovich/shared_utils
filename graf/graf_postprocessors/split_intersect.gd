@tool
extends GrafPostProcessor
class_name GrafSplitEdgeInIntersec

func _use(graf:Graf) -> void:
	#When i = 0
	# 0 -> 1 intersect X
	# 0 -> 1 cutted and do not exist more
	# rebuild edges
	var is_splitted:bool = 1
	while is_splitted:
		is_splitted = 0
		var edges := graf.get_edges()
		
		for i:int in edges.size():
			if is_splitted:break
			for j:int in range(i+1,edges.size()):
				var a := edges[i]
				var b := edges[j]
				
				var intrsp:Vector2 = a.intersects(b,10)
				if not intrsp.is_finite():continue
				
				var mid = GrafNode.new()
				mid.pos = intrsp
				graf.append(mid)
				
				var from_a := a.from
				var to_a := a.to
				var from_b := b.from
				var to_b := b.to
				
				from_a.remove_link(to_a)
				from_a.add_new_link(mid)
				mid.add_new_link(to_a)
				
				from_b.remove_link(to_b)
				from_b.add_new_link(mid)
				mid.add_new_link(to_b)
				
				is_splitted = 1
				break
