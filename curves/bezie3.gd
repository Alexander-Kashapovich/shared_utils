@tool
extends Resource
class_name BezieCurve
##Represents Quad if use setup_quad and sample_quad

@export var from:Vector2
@export var middle:Array[BezieInpoint]
@export var to:Vector2

@export var height:float = 100

@export var _inpoints:PackedVector2Array
@export var _polinoms:PackedFloat64Array
@export_tool_button("upd") var __asdasfasf = _upd
func setup_quad(v0:Vector2,v2:Vector2) -> void:
	from = v0
	to = v2
	middle.clear()
	middle.append(BezieInpoint.new())
	_upd()

func little_bit_randomize() -> void:
	for p in middle:
		p.norm.x *= randf_range(1.0,0.1)
		p.norm.y *= randf_range(1.0,0.1)
		p.posf *= randf_range(1.0,0.1)
		p.hf *= randf_range(1.0,0.1)

func upd_target(v2: Vector2) -> void:
	if v2 != to:
		to = v2
		_upd_target()

func _upd() -> void:
	var n = middle.size() + 2
	_inpoints.resize(n)
	_inpoints[0] = from
	_upd_target()
	_upd_polinoms()

func _upd_target() -> void:
	_inpoints[middle.size() + 1] = to
	for i in middle.size():
		var ip:BezieInpoint = middle[i]
		var p = (from + to) * ip.posf + ip.norm * ip.hf * height
		_inpoints[1 + i] = p

func _upd_polinoms() -> void:
	var n = middle.size() + 2
	_polinoms.resize(n)
	for i in n:
		_polinoms[i] = polinom_k(n-1,i)

func sample(t:float) -> Vector2:
	var n:int = middle.size() + 2
	var res:Vector2
	for i:int in n:
		res += (
			_polinoms[i] * 
			((1 - t)**(n-i - 1)) * 
			(t**i) * 
			_inpoints[i])
	return res

#De Casteljau's algorithm x2 faster
func sample_quad_castel(t: float) -> Vector2:
	var m = _inpoints[1]
	var a := from.lerp(m, t)
	var b := m.lerp(to, t)
	return a.lerp(b, t)

func polinom_k(n:int,i:int) -> float:
	return (
		float(MathUtils.factorial(n))/
		float(MathUtils.factorial(i))/
		float(MathUtils.factorial((n - i)))
		)

func get_inters() -> PackedVector2Array:
	return _inpoints
