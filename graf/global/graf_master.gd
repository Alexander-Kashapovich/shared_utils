@tool
extends Node
class_name GrafMaster

func get_edges(nodes:Array[GrafNode]) -> Array[GrafEdge]:
	var res:Array[GrafEdge]
	for node in nodes:
		for link in node.links.values():
			res.append(link)
	return res

func get_bidir_unique_edges(nodes:Array[GrafNode]) -> Array[GrafEdge]:
	var res:Array[GrafEdge]
	
	for node in nodes:
		for link in node.links.values():
			res.append(link)
	
	var itodel:PackedInt32Array
	for i in res.size():
		for j in range(i,res.size()):
			if i == j: continue
			if res[i].is_bidirectional_same(res[j]):
				itodel.append(j)

	itodel.sort()
	itodel.reverse()
	for i in itodel:
		res.remove_at(i)
		
	return res

func get_inner_edges(nodes:Array[GrafNode]) -> Array[GrafEdge]:
	var res:Array[GrafEdge]
	for node in nodes:
		for link in node.links.values():
			if link.to in nodes:
				res.append(link)
	return res

func get_cluster_modularity(cluster:Array[GrafNode],m:int) -> float:
	var edges_count:int = get_inner_edges(cluster).size()
	var degrees:int = 0
	for node in cluster:
		degrees += node.degree()
	return float(edges_count) / m - ((float(degrees) / m) ** 2)

func is_bidirectional(nodes:Array[GrafNode]) -> bool:
	for from in nodes:
		for to in from.links:
			if not to.links.has(from):
				return false
	return true

func is_strong_connected(nodes:Array[GrafNode]) -> bool:
	for node in nodes:
		for oth in nodes:
			if node == oth:continue
			if not has_path(node,oth):
				return false
	return true

func is_any_connected(nodes:Array[GrafNode]) -> bool:
	for node in nodes:
		var count:int = 0
		for oth in nodes:
			if node == oth:continue
			if has_path(node,oth):
				count += 1
		if count == nodes.size():
			return true
	return false
	
func get_pos_centroid(nodes:Array[GrafNode]) -> Vector2:
	var acc:Vector2 = Vector2.ZERO
	for n in nodes:
		acc += n.pos
	return acc / nodes.size()

#len euristc required
func has_path(from: GrafNode, target: GrafNode) -> bool:
	var stack:Array[GrafNode] = [from]
	var visited:Dictionary[GrafNode,bool]

	while stack.size() > 0:
		var node:GrafNode = stack.pop_back()
		if node == target:
			return true

		if visited.has(node):continue
		visited[node] = true

		for next:GrafNode in node.links.keys():
			if not visited.has(next):
				stack.append(next)
	return false

#len euristc required
func find_path(from:GrafNode, to:GrafNode) -> Array[GrafNode]:
	#from??
	#forgot
	#assert(1)
	var queue:Array
	var came_from:Dictionary
	var visited:Dictionary

	queue.append(from)
	visited[from] = true
	came_from[from] = null

	while not queue.is_empty():
		var current:GrafNode = queue.pop_front()
		if current == to:
			break

		for l:GrafNode in current.links.keys():
			if not l.in_fog:
				if not visited.has(l):
					visited[l] = true
					came_from[l] = current
					queue.append(l)
	
	if not came_from.has(to):
		return []

	var path:Array[GrafNode]
	var cur:GrafNode = to
	while cur != from:
		path.push_front(cur)
		cur = came_from.get(cur, null)

	return path
