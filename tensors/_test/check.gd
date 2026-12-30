@tool
extends Node2D
class_name DBGTensorTest

# Exist Pnb(n = 4)
#Pnb[ijk] = 0 or [5,30]
#Pnb -?> P
#P[ijk] = 0 or [5,30]
#P[ijk] in R
#SUM(ij) (P[ijk] - P[jki]) = 0
#SUM(ijk) (P[ijk] - P[jki]) != 0

@export var damage:Tensor3f
@export_tool_button("sdasd") var __asdasf = go

func _ready() -> void:
	go()

static var xx:int = 0
static var yy:int = 0
static var xstep:int = 250
static var ystep:int = 500

@export var dest:Node
func go() -> void:
	xx = 0
	for ch in dest.get_children():
		ch.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	
	_create_view(damage)
	
	var b := _create_b_tensor(damage,_create_costs(damage))
	_create_view(b)
	_setup_slice_sum_view(b,$BEQ)

func _create_view(tens:Tensor3f) -> void:
	var label = TensorView.new()
	label.setup(tens)
	dest.add_child(label)
	label.owner = self
	label.position.x = xx
	label.position.y = yy
	xx += 300
	
func _setup_slice_sum_view(who:Tensor3f,where:Label) -> void:
	var string := ""
	for i in 4:
		var sum:float = who.slice_sum_k(i)
		string += "   %1.f" % sum
	where.text = string

func _create_costs(p:Tensor3f) -> Tensor3f:
	var c := p.symmetrycal([2,1,0])
	c.nom = "Cost " + p.nom
	c.mul_f(-1)
	_create_view(c)
	p.modified.connect(_upd_cost.bind(p,c))
	return c

func _upd_cost(p:Tensor3f,c:Tensor3f) -> void:
	c.make_symmetrical_from(p,[2,1,0])
	c.mul_f(-1)
	
func _create_b_tensor(p:Tensor3f,c:Tensor3f) -> Tensor3f:
	var b = Tensor3f.new()
	b.setup_from(p)
	b.nom = "Balance " + p.nom
	b.copy(p)
	b.add(c)
	c.modified.connect(_upd_b_tensor.bind(b,p,c))
	return b

func _upd_b_tensor(b:Tensor3f,p:Tensor3f,c:Tensor3f) -> void:
	b.copy(p)
	b.add(c)
	
func force_symmetrical(dmg: Tensor3f) -> Tensor3f:
	var bal = Tensor3f.new()
	bal.setup_from(dmg)
	bal.nom = "SYM BAL"
	for i in range(dmg.sz.x):
		for j in range(dmg.sz.y):
			for k in range(dmg.sz.z):
				
				var val = (dmg.at(i, j, k) + dmg.at(k, j, i)) * 0.5
				bal.sot(i, j, k, val)
	return bal
