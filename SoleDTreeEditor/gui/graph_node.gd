@tool
extends GraphNode
class_name SoleEditorNode

@export var _sole_node:SoleDNode

@onready var _true_label:Label = $True/Nom
@onready var _false_label:Label = $False/Nom
@onready var _cond_label:Label = $Condition

@onready var _picker:EditorResourcePicker = $In/Picker

var node_in:SoleEditorNode
var node_true:SoleEditorNode
var node_false:SoleEditorNode

func _ready() -> void:
	_picker.resource_changed.connect(_changed)
	$Remover/Remove.pressed.connect(remove)
	
func _changed(r:Resource) -> void:
	print(name + " changed")
	_sole_node = r
	_sole_node.generate_scene_unique_id()
	var g:SoleEditorGraph = get_parent()
	if r is SoleDAction and node_false:
		g._disconnect(
			name,get_port_false(),
			node_false.name,node_false.get_port_in())
	if r:
		print("%s new sole" % name)
		g._selected(self)
	set_sole(r)
	
func setup(s:SoleDNode) -> void:
	_picker.edited_resource = s
	_sole_node = s
	set_sole(s)

func set_sole(s:SoleDNode) -> void:
	title = s.resource_path if s else "EMPTY"
	if s is SoleDTest:
		set_slot_enabled_right(2,1)
		if s.next_true:
			_true_label.text = "next: " + str(s.get_true())
		else:
			_true_label.text = ""
			
		if s.next_false:
			_false_label.text = str(s.next_false)
		else:
			_false_label.text = ""
		if s.condition:
			_cond_label.text = s.condition.make_string()
	
	elif s is SoleDAction:
		set_slot_enabled_right(2,0)
		if s.next:
			_true_label.text = "next: " + str(s.get_true())
		else:
			_true_label.text = ""
		
		_false_label.text = ""
		_cond_label.text = ""

func show_links() -> void:
	title = "T:%s\nF:%s\nI:%s" % [node_true,node_false,node_in]
	
func upd() -> void:
	set_sole(get_sole())

func get_next_node() -> SoleEditorNode:
	return node_true if node_true else node_false

func get_sole() -> SoleDNode:
	return _sole_node

func get_port_in() -> int:return 0
func get_port_true() -> int:return 0
func get_port_false() -> int:return 1 if is_slot_enabled_right(1) else 0

func remove() -> void:
	if node_in:
		var sol = node_in.get_sole()
		if sol:sol.remove_next(_sole_node)
		if node_in.node_true == self:
			node_in.node_true = get_next_node()
		else:
			node_in.node_false = get_next_node()
	queue_free()
