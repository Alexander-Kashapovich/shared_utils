@tool
extends GrafCutter
class_name GrafDegreeCutter
##Cut edges with degree > threshold

@export_range(0,10,1) var threshold:int = 4

func _use(g:Graf) -> void:
	assert(1,"TRASH")
	var candidates:Array[GrafNode]
	assert(not (threshold == 1 and is_leaf_free and is_bidir_required))
	
	for node in g.get_nodes():
		if node.degree() > threshold:
			candidates.append(node)
	
	if is_linked_required:
		for node in candidates:
			var edges := node.links.values()
			for edge in _select_most_degree(edges):
				_try_cut_edge(edge,g)
	else:
		for node in candidates:
			var edges := node.links.values()
			var selected := _select_most_degree(edges)
			for edge in selected:
				_cut_edge(edge)

func _select_most_degree(edges:Array[GrafEdge]) -> Array[GrafEdge]:
	edges.sort_custom(
		func(a,b): return a.to.degree() > b.to.degree()
		)
	return edges.slice(0,edges.size() - threshold)
