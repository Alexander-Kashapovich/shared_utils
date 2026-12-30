@tool
extends GrafCutter
class_name GrafPercentileCutter
##Cut most edges in [bot,top] percentile by length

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
	var edges:Array[GrafEdge]
	
	assert(not(
		is_linked_required and not g.is_strong_connected()),
		"NOT STRONG")
	
	for node in g.get_nodes():
		edges.append_array(node.links.values())
	
	edges.sort_custom(_compare_links)
	
	var from:int = edges.size() * (1 - top_cut_percentile)
	var to:int = edges.size() * (1 - bot_cut_percentile)
	var sliced:Array[GrafEdge] = edges.slice(from,to)
	
	if is_linked_required:
		for edge in sliced:
			_try_cut_edge(edge,g)
	else:
		for edge in sliced:
			_cut_edge(edge)

func _compare_links (a:GrafEdge,b:GrafEdge):
	return a.lsq() > b.lsq()
