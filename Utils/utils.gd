extends Node
class_name Utils
## Any Garbage

static func randomize_2d_sprite_topdown(sp:Sprite2D) -> void:
	sp.scale *= randfn(1,0.05)
	sp.rotation = TAU * randf()
	sp.modulate.r *= 0.9 + 0.1 * randf()
	sp.modulate.g *= 0.9 + 0.1 * randf()
	sp.modulate.b *= 0.9 + 0.1 * randf()

static func randomize_2d_sprite(sp:Node2D,scale_d:float = 0.02,color_d:float = 0.1) -> void:
	sp.scale = Vector2.ONE * randfn(1,scale_d)
	sp.modulate.r = 0.9 + color_d * randf()
	sp.modulate.g = 0.9 + color_d * randf()
	sp.modulate.b = 0.9 + color_d * randf()

static func is_array_unique(ar:Array) -> bool:
	var has:Dictionary
	for i in ar.size():
		if  has.has(ar[i]):
			return false
		has[ar[i]] = 1
	return true

static func packed_sum(a:PackedFloat64Array) -> float:
	var res:float
	for i in a:res += i
	return res


#k is int
static func key_count(dict:Dictionary) -> int:
	var res:int = 0
	for key:int in dict:
		res += key
	return res

static func add_to_dicts_array(d:Dictionary,key:Variant,val:Variant) -> void:
	if d.has(key): d[key].append(val)
	else: d[key] = [val]

static func sort_dict_by_keys(dict:Dictionary,sorter:Callable) -> Dictionary:
	var keys:Array = dict.keys()
	keys.sort_custom(sorter)
	var new_dict:Dictionary
	for k:Variant in keys:
		new_dict[k] = dict[k]
	return new_dict

static func dict_slice_values(dict:Dictionary,slice:int) -> Array:
	var res:Array
	assert(slice < dict.size())
	for i in slice:
		res.append(dict[i])
	return res

static func dict_refresh_keys(dict:Dictionary,keys:Variant) -> void:
	for dkey in dict.keys():
		if not dkey in keys:
			dict.erase(dkey)
	for key in keys:
		if not dict.has(key):
			dict.set(key,0.0)

static func try_insert_in_fp_as_sorted(what:float,where:PackedFloat32Array) -> void:
	for i in where.size():
		if what < where[i]:
			#beg inclusive
			#end exclusive
			for ins_pos in range(where.size() - 1,i, -1):
				where[ins_pos] = where[ins_pos - 1]
			where[i] = what
			break

static func shuffle(ar:Array,sd:int) -> Array:
	for i:int in range(ar.size()-1,0,-1):
		seed(i * 15 + sd)
		var n:float = randf()
		var id:int = floori(n * (i + 1))
		
		var tmp:Variant = ar[i]
		ar[i] = ar[id]
		ar[id] = tmp
	return ar

static func rand_color(f:int) -> Color:
	seed(f)
	var h := randf()
	seed(f ^ 15)
	var s := 0.9 + 0.1 * randf()
	seed(f * 16 + 15)
	var l := 0.4 + 0.2 * randf()
	
	var c := Color.from_ok_hsl(h, s, l)
	return c

static func color_noised(from:Color,val:float,f:int) -> Color:
	return from.lerp(rand_color(f),val)

static func hash_point(p:Vector2) -> int:
	return int(p.x) * 73856093 ^ int(p.y) * 19349663

static func compress_v(v:Vector2, k:float) -> Vector2:
	return v.normalized() * pow(v.length(), k)

static func compress_f(v:float, k:float) -> float:
	return sign(v) * pow(abs(v), k)

static func draw_arrow(
	node:CanvasItem,
	to:Vector2,
	col:Color = Color.WHITE,
	from:Vector2 = Vector2.ZERO,
	w:float = 5) -> void:
	
	
	var arrow_size:float = 15
	var offset:float = 5.0
	var l1 := to + (from - to).normalized().rotated(PI * 0.15) * arrow_size
	var l2 := to + (from - to).normalized().rotated(-PI * 0.15) * arrow_size
	
	var c = Color.BLACK
	w += offset
	node.draw_line(from,to,c,w)
	node.draw_line(to,l1,c,w + 1)
	node.draw_line(to,l2,c,w + 1)
	
	c = col
	w -= offset
	
	node.draw_line(from,to,c,w)
	node.draw_line(to,l1,c,w + 1)
	node.draw_line(to,l2,c,w + 1)

static func gradient(from:Color,to:Color,samples:int) -> PackedColorArray:
	var res:PackedColorArray
	res.resize(samples)
	for i in samples:
		var p:float = float(i) / (samples - 1)
		res[i] = from.lerp(to,p)
	return res

static func b_to_kb(b:int) -> int:
	return b/1024
