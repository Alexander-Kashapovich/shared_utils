@tool
extends GrafPostProcessor
class_name GrafVotingClusters

@export var use_traffic:bool = 0

func _use(graf:Graf) -> void:
	graf.create_monoclusters()

	var passs:int = 0
	var is_optimized:bool = 1
	while is_optimized:
		passs += 1
		assert(passs < 100)
		
		is_optimized = 0
		var order := Utils.shuffle(range(graf.size()),passs * 5)
		
		for id in order:
			var node := graf.at(id)
			if node.links.is_empty():continue
			
			var cur_cid := graf.get_node_cluster(node)
			assert(cur_cid != -1)
			#cluster id - score
			var score:Dictionary[int,float]
			
			for n:GrafNode in node.links.keys():
				var cid:int = graf.get_node_cluster(n)
				assert(cid != -1)
				var val:float = n.traffic if use_traffic else 1.0
				if score.has(cid):
					score[cid] = score[cid] + val
				else:
					score[cid] = val
			
			var best_cid:int = MathUtils.argmax(score)
			if best_cid != cur_cid:
				assert(graf.get_node_cluster(node) != -1)
				graf.move_node_to_cluster(node,best_cid)
				assert(graf.get_node_cluster(node) != -1)
				is_optimized = 1
