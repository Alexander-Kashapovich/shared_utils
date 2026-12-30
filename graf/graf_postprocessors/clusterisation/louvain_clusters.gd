@tool
extends GrafPostProcessor
class_name GrafLouvainCLusters

## second_phase ??
func _use(graf:Graf) -> void:
	
	graf.create_monoclusters()
	var passs:int = 0
	var is_optimized:bool = 1
	while is_optimized:
		passs += 1
		is_optimized = 0
		var order := Utils.shuffle(range(graf.size()),passs)
		
		for id in order:
			var node := graf.at(id)
			
			var base:float = graf.get_modularity()
			
			var self_cls_id:int = graf.get_node_cluster(node)
			graf.remove_node_from_cluster(node)
			
			var best_grow:float = 0
			var best_cls_id:int = -1
			
			for link:GrafNode in node.links.keys():
				var oth_cls_id:int = graf.get_node_cluster(link)
				graf.add_node_to_cluster(node,oth_cls_id)
				
				var cur:float = graf.get_modularity()
				if cur - base > best_grow:
					best_grow = cur
					best_cls_id = oth_cls_id
				
				graf.remove_node_from_cluster(node)
				
			if best_cls_id != -1:
				graf.add_node_to_cluster(node,best_cls_id)
				is_optimized = 1
			else:
				graf.add_node_to_cluster(node,self_cls_id)
