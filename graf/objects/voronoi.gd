@tool
extends RefCounted
class_name VoronoiMaster

var _bounds:Array[HalfPlane]
var _pts:PackedVector2Array
var _base:PackedVector2Array

var _locuses:Dictionary[int,PackedVector2Array]

func setup(pts:PackedVector2Array,size:Vector2) -> void:
	_locuses.clear()
	
	_bounds = [
		HalfPlane.new(Vector2.ZERO, Vector2.RIGHT),
		HalfPlane.new(Vector2.ZERO, Vector2.UP),
		HalfPlane.new(size, Vector2.LEFT),
		HalfPlane.new(size, Vector2.DOWN),
	]
	_base = [
		Vector2(0, 0),
		Vector2(size.x, 0),
		Vector2(size.x, size.y),
		Vector2(0, size.y)
	]
	_pts = pts.duplicate()

##Lazy
func get_locus(i:int) -> PackedVector2Array:
	assert(i >= 0 and i < _pts.size())
	var locus = _locuses.get(i)
	if not locus:
		locus = _locus(_pts[i])
		#assert(locus.size() > 2)
		_locuses[i] =  locus
	return locus

	
## Naive. n^2 log n 
func _locus(pos:Vector2) -> PackedVector2Array:
	var hps = _bounds.duplicate()
	for oth in _pts:
		if oth == pos:continue
		var dir_to_oth = pos.direction_to(oth)
		var perp = Vector2(-dir_to_oth.y, dir_to_oth.x)
		var mid = pos + dir_to_oth * pos.distance_to(oth) * 0.5
		hps.append(HalfPlane.new(mid, perp))
		
	var locus = _base.duplicate()
	for h in hps:
		locus = _clip_polygon_to_halfplane(locus,h)
	return locus

func _clip_polygon_to_halfplane(poly: PackedVector2Array, hp: HalfPlane) -> PackedVector2Array:
	var output: PackedVector2Array = []
	var n = poly.size()
	
	for i in range(n):
		var start = poly[i]
		var end = poly[(i + 1) % n]

		var start_in = hp.contains(start)
		var end_in = hp.contains(end)
		
		if start_in:
			if end_in:
				output.append(end)
			else:
				var ptx = Geometry2D.line_intersects_line(start,end - start,hp.p,hp.dir)
				if not ptx:continue
				output.append(ptx)
		else:
			if end_in:
				var ptx = Geometry2D.line_intersects_line(start,end - start,hp.p,hp.dir)
				if not ptx:continue
				output.append(ptx)
				output.append(end)
		
		start = end
		start_in = end_in
	
	return output
