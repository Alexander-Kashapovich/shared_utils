@tool
extends Resource
class_name GrafNode

@export var links:Dictionary[GrafNode,GrafEdge]
@export var linkers:Dictionary[GrafNode,GrafEdge]

@export var pos:Vector2
@export var id:int = -1
@export var traffic:float = -1
@export var value:int = 0

func degree() -> int:
	return links.size()

func degree_w_len() -> float:
	assert(not links.is_empty(),"LINKS EMPTY")
	var res:float = 0
	for l:GrafEdge in links.values():
		res += sqrt(l.lsq())
	return res

func remove_link(to:GrafNode) -> void:
	assert(to in links,"FAKE CUT")
	links.erase(to)
	to.linkers.erase(self)

func add_link(to:GrafNode) -> void:
	assert(to != self,"SELF LINK")
	var edge = GrafEdge.new()
	edge.from = self
	edge.to = to
	links[to] = edge
	to.linkers[self] = edge

func add_new_link(to:GrafNode) -> void:
	assert(pos.distance_squared_to(to.pos) > 100)
	assert(not links.has(to))
	assert(not to.linkers.has(self))
	add_link(to)

#ref counted edges (((
func clear() -> void:
	for link in links.keys():
		remove_link(link)
	links.clear()
	
	for linker in linkers.keys():
		linker.remove_link(self)
	linkers.clear()

func validate() -> void:
	assert(id != -1,"FAKE ID")
	for link in links:
		var edge = links[link]
		assert(edge,"LOST EDGE")
		assert(edge.from == self,"LOST SELF")
		assert(edge.to,"LOST TO")
		
		assert(link.linkers.has(self),"LOST LINKER")
		
	for linker in linkers:
		var edge = linkers[linker]
		assert(edge,"LOST LINKER EDGE")
		assert(edge.to == self,"LOST LINKER SELF")
		assert(linker.links.has(self),"LINKER LOST NODE")
		assert(edge.is_same_edge(linker.links[self]))

func _to_string() -> String:
	return str(value)
