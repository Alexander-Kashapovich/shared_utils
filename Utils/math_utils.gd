extends Node
class_name MathUtils

static func factorial(val:int) -> int:
	assert(val < 20,"overload")
	return desc_factorial(val,1)

static func desc_factorial(val:int,from:int) -> int:
	var res:int = 1
	for i in range(val,from,-1):
		res *= i
	return res

static func divide_factorials(l:int,r:int) -> int:
	assert(l >= r)
	return desc_factorial(l,r)

static func k_permut(n:int,k:int) -> int:
	assert(k >= 0)
	assert(n >= k)
	return divide_factorials(n,n-k)
	
static func p_norm(vals:PackedFloat32Array,n:float = 2) -> float:
	var res:float = 0.0
	for val in vals:
		res += val ** n
	return res ** (1.0/n)

## Acceptes not normilized weigths
##t = 0 -> argmax
## t < 0 -> inversed weights
static func heat_weights(ws:Dictionary,t:float) -> Dictionary:
	assert(t > 0,"if t==0 -> argmax")
	var wmax:float = ws.values().max()
	var wmin:float = ws.values().min()
	var d: = wmax - wmin
	
	var tw = ws.duplicate()
	
	if d == 0:
		for cand in tw.keys():
			tw[cand] = 1.0
	else:
		for cand in tw.keys():
			var wn:float = (ws[cand] - wmin) / d
			var w := exp((wn - 1.0)/t)
			tw[cand] = w
	return tw

##any ranges
## Cumulative distribution
static func roulette(ws:Dictionary,ndice:float) -> Variant:
	var total = ws.values().reduce(func(x,y):return x + y)
	
	var dice:float = ndice * total
	var acc := 0.0
	for cand in ws.keys():
		var w = ws[cand]
		acc += w
		##randf == 1
		if dice <= acc:
			return cand
	return null

##Dict [Object,float]
static func argmax(dict:Dictionary) -> Variant:
	var best_key:Variant = null
	var best_val:float = -INF
	
	for key:Variant in dict.keys():
		var val:float = dict[key]
		if val > best_val:
			best_val = val
			best_key = key
	return best_key

static func create_curve(
		from:Vector2,to:Vector2,
		h:float,count:int
		) -> PackedVector2Array:
	var res:PackedVector2Array
	
	var vec = to - from
	var dir = vec.normalized()
	var mid = from + vec * 0.5
	var perp_dir = Vector2(dir.y,-dir.x)
	var m = mid + perp_dir * h
	
	res.append(from)
	for i in count - 2:
		var t:float = float(i + 1) / count
		var a := from.lerp(m, t)
		var b := m.lerp(to, t)
		res.append(a.lerp(b,t))
	res.append(to)
	return res
