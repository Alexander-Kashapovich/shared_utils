@tool
extends GrafCutter
class_name GrafPercentileRandomCutter

@export var noise:FastNoiseLite
@export_range(0,1,1e-3) var factor:float

@export_range(0,1,0.05) var top_cut_percentile:float = 0.4:
	set(val):
		top_cut_percentile = val
		if val < bot_cut_percentile:
			bot_cut_percentile = val

@export_range(0,1,0.05) var bot_cut_percentile:float = 0.2:
	set(val):
		bot_cut_percentile = val
		if val > top_cut_percentile:
			top_cut_percentile = val

func _use(g:Graf) -> void:
	assert(!(is_bidir_required and g.is_bidirectional()),"NOT BIDIR")
	
	var edges:Array[GrafEdge]
	
	for node in g.get_nodes():
		edges.append_array(node.links.values())
	
	edges.sort_custom(_compare_links)
	
	var from:int = edges.size() * (1 - top_cut_percentile)
	var to:int = edges.size() * (1 - bot_cut_percentile)
	var sliced:Array[GrafEdge] = edges.slice(from,to)
	
	var candidates:Array[GrafEdge] = sliced.filter(_h_thres)
	
	Utils.shuffle(candidates,candidates.size() * 5 + 32)

	if is_linked_required:
		for e in candidates:
			_try_cut_edge(e,g)
	else:
		for e in candidates:
			_cut_edge(e)

		
func _h_thres(edge:GrafEdge) -> bool:
	return (
		noise.get_noise_2dv(
			Vector2(23923,98754) + 
			edge.to.pos * 23 +
			edge.from.pos * 15
			) + 1.0
			) * 0.5 > factor

func _compare_links (a:GrafEdge,b:GrafEdge):
	return a.lsq() > b.lsq()
