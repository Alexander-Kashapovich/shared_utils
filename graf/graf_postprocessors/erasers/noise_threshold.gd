@tool
extends GrafPostProcessor
class_name GrafNoiseThreshold

@export var noise:FastNoiseLite
@export_range(0,1,1e-3) var threshold:float = 0.5

@export var is_linked_required:bool = 0

func _use(graf:Graf) -> void:
	var itodel:PackedInt32Array
	
	for i in graf.size():
		var node = graf.at(i)
		var n = noise.get_noise_2dv(node.pos)
		n = (n + 1) * 0.5
		if n < threshold:
			itodel.append(i)
			
	itodel.reverse()
	if is_linked_required:
		assert(0,"SLOMANO")
		for i in itodel:
			## may contain removed nodes links
			var node:GrafNode = graf.at(i).duplicate()
			graf.remove_node_at(i)
			if not graf.is_any_connected():
				graf.append(node)
	else:
		for i in itodel:
			graf.remove_node_at(i)
		
