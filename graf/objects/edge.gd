@tool
extends Resource
class_name GrafEdge

@export var from:GrafNode
@export var to:GrafNode

@export var value:int = -1

func lsq() -> float:
	return (to.pos - from.pos).length_squared()

func is_bidirectional_same(rhs:GrafEdge) -> bool:
	return from == rhs.to and to == rhs.from

func is_same_edge(rhs:GrafEdge) -> bool:
	return from == rhs.from and to == rhs.to

func intersects(b:GrafEdge,epsilon:float) -> Vector2:
	var a0 := from.pos
	var a1 := to.pos
	
	var b0 := b.from.pos
	var b1 := b.to.pos
	
	var esq := epsilon **2
	if (
		a0.distance_squared_to(b0) < esq or
		a0.distance_squared_to(b1) < esq or
		a1.distance_squared_to(b0) < esq or
		a1.distance_squared_to(b1) < esq
		):
		return Vector2.INF
	
	var res = Geometry2D.segment_intersects_segment(
		from.pos,to.pos,
		b.from.pos,b.to.pos
	)
	return res if res else Vector2.INF

func validate() -> void:
	assert(from.links[to] == self,"LOST EDGE")
	assert(to.linkers[from].is_same_edge(self),"LOST_EDGE")
	from.validate()
	to.validate()

func _to_string() -> String:
	return "%s -> %s" % [from,to]
