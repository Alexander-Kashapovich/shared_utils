@tool
extends GrafPostProcessor
class_name GrafRelaxRadius

@export var r_thres:float = 1000
@export_range(0,1,1e-3) var val:float = 1.0
@export var iterations:int = 10
@export var with_income:bool = 0

func _use(graf:Graf) -> void:
	var nodes := graf.get_nodes()
	
	for i in iterations:
		for node in nodes:
			var rad: float = node.degree_w_len()
			if rad < r_thres:
				var npos: Vector2 = Vector2.ZERO
				var count: int = 0
				for other in node.links:
					npos += other.pos
					count += 1
				if with_income:
					for other in node.linkers:
						npos += other.pos
						count += 1
				if count > 0:
					npos /= count
					node.pos = node.pos.lerp(npos, val)
