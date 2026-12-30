@tool
extends GrafCutter
class_name GrafRandomCutter

@export var noise:FastNoiseLite
@export_range(0,1,1e-3) var factor:float

func _use(g:Graf) -> void:
	var edges:Array[GrafEdge] = (
	g.get_bidir_unique_edges() if is_bidir_required 
	else g.get_edges()
	)
	
	var candidates:Array[GrafEdge]
	
	for edge in edges:
		var v:float = (
			noise.get_noise_2dv(
				50 * (hash(edge.from) % 1000) * 
				edge.to.pos * 
				(int(edge.to.pos.dot(edge.from.pos)) % 500)
				) + 1.0) * 0.5

		if v < factor:
			candidates.append(edge)
	
	Utils.shuffle(candidates,candidates.size() * 5 + 62)
	
	if is_linked_required:
		for edge in candidates:
			_try_cut_edge(edge,g)
	else:
		for edge in candidates:
			_cut_edge(edge)
