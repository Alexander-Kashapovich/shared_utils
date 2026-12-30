@tool
extends GrafPtsPostProcessor
class_name GrafPtsNeigbhorSumThreshold

@export var k:int = 3
@export var threshold:float = 200

func _use(pts:PackedVector2Array) -> void:
	assert(k != 0 and threshold != 0,"BAD ARGS")
	
	var itodel:PackedInt32Array
	
	for i in pts.size():
		var p = pts[i]
		var sum = _calc_sum(i,pts)
		if sum > threshold:
			itodel.append(i)
			
	itodel.reverse()
	for i in itodel:
		pts.remove_at(i)

func _calc_sum(i:int,pts:PackedVector2Array) -> float:
	var dists:PackedFloat32Array
	dists.resize(k)
	dists.fill(INF)

	for j in pts.size():
		if i == j:continue
		var dist := pts[i].distance_squared_to(pts[j])
		#try insert
		for pos in k:
			if dist < dists[pos]:
				Utils.try_insert_in_fp_as_sorted(dist,dists)
				#insert
				for ins_i in range(k - pos,k - 1):
					dists[ins_i] = dists[ins_i + 1]
				dists[pos] = dist
				break
	var res:float = 0
	for d in dists:
		res += sqrt(d)
	return res
