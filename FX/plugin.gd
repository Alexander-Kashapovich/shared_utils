@tool
extends EditorPlugin

const SINGLETON_NAME = "FXMng"
const SINGLETON_PATH = "fx_mng.tscn"

var _export_plugin = null

func _enter_tree():
	add_autoload_singleton(SINGLETON_NAME, SINGLETON_PATH)

func _exit_tree():
	remove_autoload_singleton(SINGLETON_NAME)
