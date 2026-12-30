@tool
extends GrafPtsPostProcessor
class_name GrafPtsNoiseThreshold

@export var noise:FastNoiseLite
@export_range(0,1,1e-3) var threshold:float = 0.5

func _use(pts:PackedVector2Array) -> void:
	var itodel:PackedInt32Array
	
	for i in pts.size():
		var p = pts[i]
		var n = noise.get_noise_2dv(p)
		n = (n + 1) * 0.5
		if n < threshold:
			itodel.append(i)
			
	itodel.reverse()
	for i in itodel:
		pts.remove_at(i)
