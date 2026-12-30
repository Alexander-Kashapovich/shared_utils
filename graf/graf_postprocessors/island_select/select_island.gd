@tool
extends GrafPostProcessor
class_name GrafSelectIslandDFS

@export var strong:bool = 1

func _use(graf:Graf) -> void:
	var visited:Dictionary[GrafNode,bool]
	var nodes:Array[GrafNode] = graf.get_nodes().duplicate()
	var best_island:Array[GrafNode]
	
	Utils.shuffle(nodes,nodes.size())
	
	while not nodes.is_empty():
		var start:GrafNode = nodes.pop_back()
		#skip visited island
		if visited.has(start):continue
		var cur_island:Array[GrafNode] = [start]
		visited[start] = 1
		
		var stack:Array[GrafNode]
		
		var links:Array[GrafNode] = start.links.keys()
		if not strong:
			links.append_array(start.linkers.keys())

		for link in links:
			if not visited.has(link):
				visited[link] = 1
				stack.append(link)
		
		while not stack.is_empty():
			var node = stack.pop_back()
			cur_island.append(node)
			var nlinks:Array[GrafNode] = node.links.keys()
			if not strong:
				nlinks.append_array(node.linkers.keys())
			
			for link in node.links.keys():
				if not visited.has(link):
					visited[link] = 1
					stack.append(link)
		
		if cur_island.size() > best_island.size():
			best_island = cur_island

	var itodel:PackedInt32Array
	for i in graf.size():
		if not best_island.has(graf.at(i)):
			itodel.append(i)
			
	itodel.reverse()
	for i in itodel:
		graf.validate()
		graf.remove_node_at(i)
		graf.validate()
