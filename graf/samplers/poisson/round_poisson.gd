@tool
extends GrafPtsSampler
class_name RoundPoissonSampler

@export var gen:FastNoiseLite

@export var poisson_radius:int = 30
@export var poisson_iters:int = 20
var bound:float

func build() -> PackedVector2Array:
	var pts:PackedVector2Array
	
	bound = min(size.x,size.y) / 2
	
	var active:PackedVector2Array = [size / 2.0]
	while not active.is_empty():
		var id:int = int(gen.get_noise_1d(active.size())) % active.size()
		var p:Vector2 = active[id]
		
		var i:int = poisson_iters
		while i != 0:
			var l:float = poisson_radius * (1.5 + gen.get_noise_2dv(i * p + p))
			var tau:float = TAU * gen.get_noise_2dv(i * p + p)
			var pr:Vector2 = p + Vector2(cos(tau),sin(tau)) * l
			
			if in_round_bounds(pr) and in_range(pr, active + pts, ):
				active.append(pr)
				break
			i -= 1

		if i == 0:
			pts.append(p)
			active.erase(p)
	return pts

func in_round_bounds(p:Vector2) -> bool:
	return p.distance_squared_to(size / 2.0) < bound ** 2

func in_range(p:Vector2,pts:PackedVector2Array) -> bool:
	var rsq:float = poisson_radius ** 2
	for pt in pts:
		if (p - pt).length_squared() < rsq:
			return 0
	return 1
