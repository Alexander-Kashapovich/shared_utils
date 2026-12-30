@tool
extends GrafPtsSampler
class_name PoissonSampler

@export var gen:FastNoiseLite
## 30 - 200

@export var poisson_radius:float = 150
@export var poisoon_iterations:int = 3

@export var predicate:PoissonPredicate

#одноразка
var _spth:SpatialQuadOnePointHash = SpatialQuadOnePointHash.new()

func build() -> PackedVector2Array:
	_spth.build(size,int(poisson_radius))
	size = _spth.size
	poisson_radius = poisson_radius
	
	return _do()

func _do() -> PackedVector2Array:
	var pts:PackedVector2Array
	
	var start =  size * 0.5
	var active:PackedVector2Array = [start]
	_spth.append_pt(start)
	
	var step:int = 0
	while not active.is_empty():
		var id:int = int(
			gen.get_noise_1d(active.size() + step) + 1.0
			) * active.size() / 2
		step += 1
		#random existing point
		var p:Vector2 = active[id]
		
		#max tries
		var i:int = poisoon_iterations
		while i != 0:
			#[poisson_radius,1.7r]
			var l:float = poisson_radius * (1.7 + gen.get_noise_2dv(i * p))
			var rotor:float = TAU * gen.get_noise_2dv(i * p)
			
			var pr:Vector2 = p + Vector2(cos(rotor),sin(rotor)) * l
			#noise at dir
			
			var good:bool = (
				predicate.in_condition(pr) if 
				predicate else 
				true)
			good = good and in_bounds(pr) and in_ranges(pr)
			if good:
				active.append(pr)
				_spth.append_pt(pr)
				break
			i -= 1
		
		#if find t
		if i == 0:
			pts.append(p)
			active.erase(p)
	return pts

func max_i(arr: Array) -> int:
	var max_index := 0
	var max_value = arr[0]
	for i in range(1, arr.size()):
		if arr[i] > max_value:
			max_value = arr[i]
			max_index = i
	return max_index

func in_bounds(p:Vector2) -> bool:
	return (p.x > 0 and
			p.x < size.x and 
			p.y > 0 and
			p.y < size.y)

func in_ranges(p:Vector2) -> bool:
	# cell already busy
	if not _spth.can_append(p):
		return 0
	
	# false if poisson condition fail
	for pt in _spth.get_pts_around(p):
		if (p - pt).length_squared() < poisson_radius * poisson_radius:
			return 0

	return 1
