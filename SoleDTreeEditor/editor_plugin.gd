@tool
extends EditorPlugin
class_name SoleDTreeEditorPlugin

var scene:PackedScene = preload(
	"res://addons/Link to SoleDTreeEditor/gui/editor.tscn")

var editor:SoleEditor

func _enter_tree():
	editor = scene.instantiate()
	EditorInterface.get_editor_main_screen().add_child(editor)
	_make_visible(false)

func _exit_tree():
	if editor:
		editor.queue_free()

func _has_main_screen():
	return true

func _make_visible(visible):
	if editor:
		editor.visible = visible


func _get_plugin_name():
	return "Sole DTree Editor"


func _get_plugin_icon():
	return EditorInterface.get_editor_theme().get_icon("Node", "EditorIcons")
