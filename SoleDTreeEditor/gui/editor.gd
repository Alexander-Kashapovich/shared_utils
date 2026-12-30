@tool
extends Control
class_name SoleEditor

@onready var insp:SoleEditorInspector = $Inspector
@onready var graph:SoleEditorGraph = $Graph

var tree:SoleDesicionTree

func _ready() -> void:
	insp.picker.resource_changed.connect(_changed)
	insp.picker.resource_selected.connect(_select)

func _changed(resource:Resource) -> void:
	if tree == resource:return
	tree = resource
	_select(resource)
	_try_start()

func _select(resource:Resource, is_inspected:bool = 1) -> void:
	insp.edit(resource)

func _try_start() -> void:
	if tree and tree.root:
		graph.start(tree.root)
