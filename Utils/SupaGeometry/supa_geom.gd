extends Node
class_name SupaGeometry

static func donut_sector(p:Vector2,donut:Vector2,sectors:int,r:float,rmin:float) -> int:
	assert(r > rmin)
	var lsq = p.distance_squared_to(donut)
	if lsq > r * r or lsq < rmin * rmin:
		return -1
	else:
		return angle_quant(p,donut,sectors)

static func angle_quant(a: Vector2, b: Vector2, sectors: int) -> int:
	var sector_size: float = TAU / sectors
	var ang := (a - b).angle()
	var diff := fposmod(ang, TAU)
	return int(diff / sector_size)

static func circle_dirs(rays:int,from:float = 0) -> PackedVector2Array:
	var res:PackedVector2Array
	res.resize(rays)
	
	var offset := fposmod(from, TAU)
	for i in rays:
		res[i] = (Vector2.RIGHT.rotated(float(i)/rays * TAU + offset))
	return res

static func centroid(pts:PackedVector2Array) -> Vector2:
	var res:Vector2 = Vector2.ZERO
	for p in pts:
		res += p
	return res / pts.size()

static func average_len(pts:PackedVector2Array) -> float:
	var n := pts.size()
	var acc:float = 0.0
	for i in n:
		var l := pts[(i + 1) % n]
		var c := pts[i]
		#is lock
		if c == l:
			continue
		acc += l.distance_to(c)
	return acc / pts.size()

static func aabb(pts:PackedVector2Array) -> PackedVector2Array:
	var res:PackedVector2Array
	res.resize(4)
	res.fill(pts[0])
	for p in pts:
		res[0].x = min(res[0].x,p.x)
		res[0].y = min(res[0].y,p.y)
		res[2].x = max(res[2].x,p.x)
		res[2].y = max(res[2].y,p.y)
	res[1] = Vector2(res[2].x,res[0].y)
	res[3] = Vector2(res[0].x,res[2].y)
	return res

static func rect_to_pts(rect:Rect2) -> PackedVector2Array:
	var res:PackedVector2Array
	
	res.resize(4)
	res[0] = rect.position
	res[1] = Vector2(rect.position.x + rect.size.x,rect.end.y - rect.size.y)
	res[2] = rect.end
	res[3] = Vector2(rect.position.x,rect.end.y)
	
	return res
static func create_rectv(size:Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0, 0), 
		Vector2(0, size.y), 
		Vector2(size.x, size.y), 
		Vector2(size.x, 0)])




#Gauss Shoelance
static func poly_area(pts: PackedVector2Array) -> float:
	var res := 0.0
	var n := pts.size()
	for i in pts.size():
		var p1 = pts[i]
		var p2 = pts[(i+1) % n]
		res += p1.x * p2.y - p2.x * p1.y
	return abs(res / 2.0)



#only for kind of convex
static func grow_poly(pts:PackedVector2Array,val:float) -> void:
	var center := centroid(pts)
	
	for i:int in pts.size():
		var p := pts[i]
		var dir := center.direction_to(p)
		p += dir * val
		pts[i] = p

static func grow_poly_relative(pts:PackedVector2Array,val:float) -> void:
	var center := centroid(pts)
	
	for i in pts.size():
		var p := pts[i]
		var dir := center.direction_to(p)
		var l := center.distance_to(p)
		p += dir * l * val
		pts[i] = p


static func lock_polyline(pts:PackedVector2Array) -> void:
	pts.append(pts[0])

static func lock_polyline_safe(pts:PackedVector2Array) -> PackedVector2Array:
	assert(is_polyline_locked(pts),"ALREADY LOCKED " + str(pts))
	var res := pts.duplicate()
	res.append(res[0])
	return res

static func is_polyline_locked(pts:PackedVector2Array) -> bool:
	return pts[0] == pts[pts.size() - 1]

static func smooth_polygon(pts:PackedVector2Array,dt:float = 0.5,mu:float = 0.53,iter:int = 1) -> void:
	assert(dt >= 0 and dt <= 1,"BAD dT")
	assert(mu >= 0 and mu <= 1, "BAD mu: |mu| must be > lambda")

	for _i in iter:
		poly_laplasian(pts,dt)
		poly_laplasian(pts,-mu)

static func poly_laplasian(pts:PackedVector2Array,dt:float) -> void:
	var n := pts.size()
	var old := pts.duplicate()
	for i in n:
		var r := old[(i + 1) % n]
		var l := old[((i - 1) + n) % n]
		pts[i] = pts[i] * (1.0 - dt) + (l + r) * 0.5 * dt

static func pts_laplasian(pts: PackedVector2Array, dt: float) -> PackedVector2Array:
	var n := pts.size()
	var res := pts.duplicate()
	for i in range(1, n - 1):
		res[i] = pts[i] * (1.0 - dt) + (pts[i - 1] + pts[i + 1]) * 0.5 * dt
	return res

static func resample_pts_l(pts: PackedVector2Array, len: float) -> PackedVector2Array:
	var res := PackedVector2Array()
	var n := pts.size()
	if n == 0 :return pts
	res.append(pts[0])
	var next_d := len

	for i in n - 1:
		var a := pts[i]
		var b := pts[(i + 1)]
		var seg := a.distance_to(b)
		
		if seg == 0.0:continue
		
		var dir := (b - a) / seg

		var d := next_d
		while d <= seg:
			res.append(a + dir * d)
			d += len
		next_d = d - seg

	return res

static func resample_polygon_length(pts:PackedVector2Array,len:float) -> PackedVector2Array:
	var res:PackedVector2Array
	var n := pts.size()
	
	for i in n:
		var ne := (i + 1) % n
		var vec = (pts[ne] - pts[i])
		var l := vec.length()
		var locs:int = l / len
		if locs < 1:
			res.append(pts[i])
			continue
		
		for loc in locs + 1:
			var c := float(loc) / (locs + 1)
			res.append(pts[i] + vec.normalized() * l * c)
		
	return res

static func radial_contraction(pts:PackedVector2Array,dt:float) -> PackedVector2Array:
	#some shit
	assert(0)
	var res = pts.duplicate()
	
	var c := centroid(pts)
	var offsets:PackedVector2Array
	offsets.resize(res.size())
	
	for i in pts.size():
		offsets[i] = (pts[i] - c)
	
	var ring := 0.0
	for i in pts.size():
		ring += offsets[i].length()
	ring /= pts.size()
	
	for i in pts.size():
		var offset = offsets[i]
		var len = offset.length()
		if len > 0.001:
			res[i] = pts[i] - dt * ring * (offset / len)
	return res

## required merge guarantee
static func merge_polyx(polyx_grown:Array[PackedVector2Array]) -> PackedVector2Array:
		
	var last:PackedVector2Array = polyx_grown.pop_back()
	
	var passs:int = 0
	while not polyx_grown.is_empty():
		passs += 1
		assert(passs < 100,"NOT INTERSEPT %s" % polyx_grown.size())
		for i in polyx_grown.size():
			var cur:PackedVector2Array = polyx_grown[i]
			var tmpa:Array[PackedVector2Array] = Geometry2D.merge_polygons(last,cur)
			var tmp:PackedVector2Array = tmpa[0]
			if tmpa.size() == 1:
				last = tmp
				polyx_grown.remove_at(i)
				break
	return last

## required merge guarantee
static func merge_polyx_steps(polyx_grown:Array[PackedVector2Array]) -> Array[PackedVector2Array]:
		
	var last:PackedVector2Array = polyx_grown.pop_back()
	var res:Array[PackedVector2Array] = [last]
	
	var passs:int = 0
	while not polyx_grown.is_empty():
		passs += 1
		assert(passs < 100,"NOT INTERSEPT")
		for i in polyx_grown.size():
			var cur:PackedVector2Array = polyx_grown[i]
			var tmpa:Array[PackedVector2Array] = Geometry2D.merge_polygons(last,cur)
			var tmp:PackedVector2Array = tmpa[0]
			if tmpa.size() == 1:
				last = tmp
				res.append(last)
				polyx_grown.remove_at(i)
				break
	return res

static func clamp_in_circle(p: Vector2, r: float) -> Vector2:
	if p.length_squared() <= r * r:
		return p

	var sx := 1.0 if p.x >= 0.0 else -1.0
	var sy := 1.0 if p.y >= 0.0 else -1.0

	#?
	var d := r * 0.70710678
	var b := Vector2(sx * d, sy * d)
	var bl := absf(p.x - b.x) + absf(p.y - b.y)

	if absf(p.y) <= r:
		var c := Vector2(sx * sqrt(r * r - p.y * p.y), p.y)
		var dist := absf(p.x - c.x)
		if dist < bl:
			b = c
			bl = dist

	if absf(p.x) <= r:
		var c := Vector2(p.x, sy * sqrt(r * r - p.x * p.x))
		var dist := absf(p.y - c.y)
		if dist < bl:
			b = c

	return b

static func cut_in_circle(p:Vector2,r:float) -> Vector2:
	if Geometry2D.is_point_in_circle(p,Vector2.ZERO,r):
		return p
	else:
		return Vector2.ZERO

static func clamp_in_rect(p:Vector2,r:Rect2) -> Vector2:
	return p.clamp(r.position,r.end)

static func random_point_in_rect(r:Rect2,f:int = -7) -> Vector2:
	if f != -7:seed(f - 5)
	var x := randf_range(r.position.x,r.end.x)
	if f != -7:seed(f*23 + 5)
	var y := randf_range(r.position.y,r.end.y)
	return Vector2(x,y)
