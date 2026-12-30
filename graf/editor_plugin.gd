@tool
extends EditorPlugin
class_name GrafEditorPlugin

func _enter_tree():
	add_autoload_singleton("GrafMasterFunc",
	"res://addons/Link to graf/global/graf_master.gd")

func _exit_tree():
	remove_autoload_singleton("GrafMasterFunc")
