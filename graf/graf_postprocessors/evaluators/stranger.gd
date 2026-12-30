@tool
extends GrafPostProcessor
class_name GrafStranger

@export var count:int = 10
@export var steps:int = 300

func _use(graf:Graf) -> void:
	graf.setup_traffic()
	
	for c in count:
		var cur:GrafNode = graf.at(rand_from_seed(c)[0] % graf.size())
		
		for step in steps:
			cur.traffic += 1
			if cur.links.is_empty():
				break
			cur = cur.links.keys()[rand_from_seed(step ^ c)[0] % cur.degree()]
	
	graf.normalize_traffic()
