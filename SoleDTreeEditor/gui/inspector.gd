@tool
extends PanelContainer
class_name SoleEditorInspector

@onready var picker:EditorResourcePicker = $"1/Picker"
@onready var _inspector:EditorInspector = $"1/Inspector"

var _cur:Object

func _ready() -> void:
	_inspector.property_edited.connect(_edited)
	$"1/MakeRoot".pressed.connect(_make_root)

func edit(r:Resource) -> void:
	_end_editing()
	_cur = r
	_inspector.edit(_cur)

func _end_editing() -> void:
	if _cur is SoleEditorNode:
		_cur.upd()

func _edited(prop:String) -> void:
	if _cur is SoleDesicionTree:
		match prop:
			"root":
				pass

func _make_root() -> void:
	if _cur is SoleDNode:
		var tr:SoleDesicionTree = picker.edited_resource
		tr.root = _cur
		print("set %s as root" % _cur.resource_path)
