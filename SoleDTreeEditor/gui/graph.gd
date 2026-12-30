@tool
extends GraphEdit
class_name SoleEditorGraph

@export var node_scene:PackedScene
@export var main:SoleEditor

func _ready() -> void:
	await main.ready
	
	popup_request.connect(_popup)
	connection_request.connect(_connect)
	disconnection_request.connect(_disconnect)
	delete_nodes_request.connect(_delete)
	
	node_selected.connect(_selected)
	
	connection_to_empty.connect(_add_from_left)
	
func start(root:SoleDNode) -> void:
	clear()
	if root:
		var r = _add_node(root,Vector2.ZERO)
		_selected(r)

func clear() -> void:
	for ch in get_children():
		if ch is GraphNode:
			ch.queue_free()

func _add_node(n:SoleDNode,pos:Vector2) -> SoleEditorNode:
	var inst:SoleEditorNode = node_scene.instantiate()
	add_child(inst)
	
	inst.setup(n)
	inst.position_offset = (pos + scroll_offset) /  zoom
	
	if n is SoleDAction:
		if n.next:
			var ch:= _add_node(n.next,pos + Vector2(500,0))
			inst.node_true = ch
			ch.node_in = inst
			
			connect_node(
				inst.name,inst.get_port_true(),
				ch.name,ch.get_port_in()
				)
	
	elif n is SoleDTest:
		
		if n.next_true:
			var cht := _add_node(n.next_true,pos + Vector2(500,0))
			inst.node_true = cht
			cht.node_in = inst
			
			connect_node(
				inst.name,inst.get_port_true(),
				cht.name,cht.get_port_in()
				)
			
		if n.next_false:
			var chf := _add_node(n.next_false,pos + Vector2(500,300))
			inst.node_false = chf
			chf.node_in = inst
			
			connect_node(
				inst.name,inst.get_port_false(),
				chf.name,chf.get_port_in()
				)
	print("add %s " % (n.resource_path if n else "empty"))
	return inst

var cur:SoleEditorNode
func _selected(node:SoleEditorNode) -> void:
	node.show_links()
	var sole := node.get_sole()
	if sole:
		cur = node
		main.insp.edit(node.get_sole())
		print("select %s" % node.name)

func _popup(pos:Vector2) -> void:
	_add_node(null,pos)
	
func _connect(l:StringName,lp:int,r:StringName,rp:int) -> void:
	var left:SoleEditorNode = get_node(NodePath(l))
	var right:SoleEditorNode = get_node(NodePath(r))
	var lsole = left.get_sole()
	var rsole = right.get_sole()
	if lsole:
		if lp == left.get_port_true():
			lsole.set_true(rsole)
			left.node_true = right
			right.node_in = left
		elif lp == left.get_port_false():
			lsole.set_false(rsole)
			left.node_false = right
			right.node_in = left
		else:
			assert(1)
		_clear_port(l,lp)
		connect_node(l,lp,r,rp)
		print("con %s -> %s" % [l,r])
	else:
		print("nema sole")
	
func _disconnect(l:StringName,lp:int,r:StringName,rp:int) -> void:
	var left:SoleEditorNode = get_node(NodePath(l))
	var right:SoleEditorNode = get_node(NodePath(r))
	var lsole = left.get_sole()
	var rsole = right.get_sole()
	if lsole:
		if lp == left.get_port_true():
			lsole.set_true(rsole)
		elif lp == left.get_port_false():
			lsole.set_false(rsole)
		else:
			assert(1)
		disconnect_node(l,lp,r,rp)
		print("discon %s -> %s" % [l,r])
	else:
		print("MISS LINKS")

func _clear_port(l:StringName,p:int) -> void:
	for con in get_connection_list_from_node(l):
		_disconnect(l,p,con.to_node,con.to_port)

func _delete(ar:Array[StringName]) -> void:
	for nom in ar:
		var node:SoleEditorNode = get_node(str(nom))
		node.remove()
		
	
func _add_from_left(l: StringName, p: int, pos: Vector2) -> void:
	var right := _add_node(null,pos)
	_connect(l,p,right.name,right.get_port_in())
