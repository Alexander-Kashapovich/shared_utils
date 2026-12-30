@tool
extends Resource
class_name Graf

@export var _nodes:Array[GrafNode]
## cls.id : Array[GrafNode]
@export var _clusters:Dictionary[int,Array]
##id : cls.id
@export var _cluster_own:PackedInt32Array

func validate() -> void:
	#nodes
	assert(Utils.is_array_unique(_nodes),"NODES DUPLES")
	
	for i in size():
		var node := at(i)
		assert(node.id == i," UNORDERED NODE")
		assert(node != null,"LOST NODE")
		node.validate()
	for cls_id in _clusters:
		var cls:Array[GrafNode]
		cls.assign(_clusters[cls_id])
		assert(not cls.is_empty(),"CLUSTER EMPTY")
		for node in cls:
			var ncls_id = _cluster_own[node.id]
			assert(ncls_id == cls_id,"OWNING BAD")

func get_nodes() -> Array[GrafNode]:return _nodes
func at(i:int) -> GrafNode:return get_nodes()[i]
func size() -> int:return get_nodes().size()
func is_empty() -> bool:return size() == 0

func append(c:GrafNode) -> void:
	assert(c.id == -1,"NON FRESH NODE")
	c.id = _nodes.size()
	_nodes.append(c)
	_cluster_own.append(-1)

func remove_node_at(i:int) -> void:
	var node:GrafNode = _nodes[i]
	
	_nodes.remove_at(i)
	for j in range(i,size()):
		at(j).id -= 1
		
	node.clear()
	
	var cls_id:int = _cluster_own[node.id]
	_cluster_own.remove_at(i)
	if cls_id != -1:
		var cls = _clusters[cls_id]
		cls.erase(node)
		if cls.is_empty():
			_clusters.erase(cls_id)

func clusters_count() -> int:
	return _clusters.size()

func get_all_clusters() -> Array[Array]:
	return _clusters.values()

func get_cluster(i:int) -> Array[GrafNode]:
	return _clusters[i]

func get_node_cluster(who:GrafNode) -> int:
	return _cluster_own[who.id]

func add_node_to_cluster(who:GrafNode,which:int) -> void:
	assert(_cluster_own[who.id] == -1)
	_cluster_own[who.id] = which

	if _clusters.has(which):
		_clusters[which].append(who)
	else:
		_clusters[which] = [who]

func remove_node_from_cluster(who:GrafNode) -> void:
	var id = _cluster_own[who.id]
	assert(id != -1)
	var cls := _clusters[id]
	assert(cls.has(who))
	cls.erase(who)
	if cls.is_empty():
		_clusters.erase(id)
	
	_cluster_own[who.id] = -1

func move_node_to_cluster(who:GrafNode,to:int) -> void:
	remove_node_from_cluster(who)
	add_node_to_cluster(who,to)

func create_monoclusters() -> void:
	assert(_clusters.is_empty()," NOT EMPTY")
	for i in size():
		var node := at(i)
		_clusters[i] = [node]
		_cluster_own[node.id] = i

func setup_traffic() -> void:
	for n in get_nodes():
		n.traffic = 0

func normalize_traffic() -> void:
	var maxa:float = 0
	for n in get_nodes():
		maxa = max(maxa,n.traffic)
	
	for n in get_nodes():
		n.traffic = float(n.traffic) / maxa * 100.0
	
func get_edges() -> Array[GrafEdge]:
	return GrafMasterFunc.get_edges(_nodes)

func get_bidir_unique_edges() -> Array[GrafEdge]:
	return GrafMasterFunc.get_bidir_unique_edges(_nodes)

func get_modularity() -> float:
	var res:float = 0
	var m = get_edges().size()
	for cluster in get_all_clusters():
		var cls:Array[GrafNode]
		cls.assign(cluster)
		res += GrafMasterFunc.get_cluster_modularity(cls,m)
	return res

func is_bidirectional() -> bool:
	return GrafMasterFunc.is_bidirectional(_nodes)

func is_strong_connected() -> bool:
	return GrafMasterFunc.is_strong_connected(_nodes)

func is_any_connected() -> bool:
	return GrafMasterFunc.is_any_connected(_nodes)

func has_path(from:GrafNode,to:GrafNode) -> bool:
	return GrafMasterFunc.has_path(from,to)

func _to_string() -> String:
	return "Nodes:%s,Edges:%s,Clusters:%s" % [
		_nodes.size(),
		get_edges().size(),
		_clusters.size()
		]
