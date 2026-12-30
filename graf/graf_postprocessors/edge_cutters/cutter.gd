@abstract
extends GrafPostProcessor
class_name GrafCutter

@export var is_linked_required:bool
@export var is_bidir_required:bool
@export var is_leaf_free:bool

func _cut_edge(edge:GrafEdge) -> void:
	var from = edge.from
	var to = edge.to

	if is_leaf_free:
		if from.links.size() < 3 or to.links.size() < 3:
			return
	
	from.remove_link(to)
	
	if is_bidir_required:
		to.remove_link(from)

func _add_edge(from:GrafNode,to:GrafNode) -> void:
	from.add_new_link(to)
	if is_bidir_required:
		to.add_new_link(from)

func _try_cut_edge(edge:GrafEdge,g:Graf) -> void:
	var from = edge.from
	var to = edge.to
	
	if is_leaf_free:
		if from.links.size() < 3 or to.links.size() < 3:
			return
	_cut_edge(edge)
	
	
	if not g.has_path(from,to): 
		_add_edge(from,to)
