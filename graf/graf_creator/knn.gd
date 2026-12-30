@tool
extends GrafCreator
class_name GrafKNNCreator

@export var knn:int = 3
enum Type
{
	#Mutual iN Monodir IN Bidir
	
	#knn (out,in) links
	Bidir,
	#knn (out) links
	Monodir,
	# (out IN knn) AND (in IN out.knn)
	Mutual,
	UnionK
	
}
enum DistType
{
	Distance,
	Manhattan
}
@export var type:Type
@export var dist_type:DistType
##zero if not strict
@export var manhattan_strict:float = 3.0
@export var r_threshold:float = 200

@export_range(1,24,1) var sectors:int = 2
@export var per_sector_max:int = 2

func _create(pts:PackedVector2Array,graf:Graf) -> void:
	assert(pts.size() > knn,"NEIGBOR CREATOR TOO SMALL")
	assert(per_sector_max > 0,"PER SECTOR MAX")
	assert(knn <= sectors * per_sector_max,"SECTORS COUNT BAD")
	
	var dists:Dictionary[int,PackedInt32Array] = _calc_dists(pts)
	
	for i in pts.size():
		var c:GrafNode = GrafNode.new()
		c.pos = pts[i]
		graf.append(c)
	
	var order = range(pts.size())
	Utils.shuffle(order,Utils.hash_point(pts[pts.size() / 2]))
	
	for id in order:
		var from := graf.at(id)
		assert(dists[id].size() <= knn)
		for n_id in dists[id]:
			var to := graf.at(n_id)
			assert(from != to,"KNN SELF LINK")
			match  type:
				Type.Bidir:
					from.add_link(to)
					to.add_link(from)
				Type.Monodir:
					from.add_link(to)
				Type.Mutual:
					if dists[n_id].has(id):
						from.add_link(to)
				Type.UnionK:
					if not to.links.has(from):
						from.add_link(to)
						
					
func _calc_dists(pts:PackedVector2Array) -> Dictionary[int,PackedInt32Array]:
	var res:Dictionary[int,PackedInt32Array]
	
	var dist_calculator:Callable
	
	match dist_type:
		DistType.Distance: dist_calculator = _euclide_sq_dist
		DistType.Manhattan: dist_calculator = _manhattan_dist.bind(manhattan_strict)
	
	var empty_sectors:Dictionary[int,PackedFloat32Array] = _create_sectors(sectors)
	var empty_idx:Dictionary[int,PackedInt32Array] = _create_idx(sectors)
	
	for i in pts.size():
		var from := pts[i] 
		
		var sectors_dist:Dictionary[int,PackedFloat32Array] = empty_sectors.duplicate_deep()
		var sectors_idx:Dictionary[int,PackedInt32Array] = empty_idx.duplicate_deep()
		
		for j in pts.size():
			if i == j:continue
			
			var to := pts[j]
			
			#radius condition
			var eu_dist:float  = _euclide_sq_dist(from,to)
			if eu_dist > r_threshold ** 2:
				continue
			
			#sectoral condition
			var sector:int = SupaGeometry.angle_quant(from,to,sectors)
			var dists:PackedFloat32Array = sectors_dist[sector]
			var idx:PackedInt32Array = sectors_idx[sector]
			assert(not i in idx,"TEPR TUT")
			#dist conditional
			var dist:float = dist_calculator.call(from,to)
			
			#size = knn
			for di in per_sector_max:
				var oth:float = dists[di]
				if dist < oth:
					for idi in range(per_sector_max - 1,di,-1):
						dists[idi] = dists[idi - 1]
						idx[idi] = idx[idi - 1]
					dists[di] = dist
					idx[di] = j
					break
				
		res[i] = _get_knn_from_sectors(sectors_idx,sectors_dist,i)
	return res

func _create_sectors(k:int) -> Dictionary[int,PackedFloat32Array]:
	var res:Dictionary[int,PackedFloat32Array]
	for i in k:
		var ar:PackedFloat32Array
		ar.resize(per_sector_max)
		ar.fill(INF)
		res[i] = ar
	return res

func _create_idx(k:int) -> Dictionary[int,PackedInt32Array]:
	var res:Dictionary[int,PackedInt32Array]
	for i in k:
		var ar:PackedInt32Array
		ar.resize(per_sector_max)
		ar.fill(-1)
		res[i] = ar
	return res

func _get_knn_from_sectors(
	idx:Dictionary[int,PackedInt32Array],
	dists:Dictionary[int,PackedFloat32Array],
	who:int
) -> PackedInt32Array:
	#vec2(dist,id)
	var candidates:Array[Vector2]
	
	for s in idx.size():
		var s_dists = dists[s]
		var s_idx = idx[s]
		assert(not who in s_idx,"TUT")
		for k in s_dists.size():
			if s_idx[k] == -1:
				continue
			candidates.append(Vector2(s_dists[k], s_idx[k]))
	
	candidates.sort_custom(func(a,b): return a.x < b.x)
	
	var res:PackedInt32Array
	res.resize(min(knn, candidates.size()))
	for i in res.size():
		res[i] = int(candidates[i].y)
	assert(not who in res,"KNN")
	return res

func _euclide_sq_dist(a:Vector2,b:Vector2) -> float:
	return a.distance_squared_to(b)

func _manhattan_dist(a:Vector2,b:Vector2,f:float) -> float:
	var dx = abs(a.x - b.x)
	var dy = abs(a.y - b.y)
	return dx + dy + f * min(dx,dy)
