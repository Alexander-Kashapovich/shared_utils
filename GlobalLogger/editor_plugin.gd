@tool
extends EditorPlugin

const path:String = "res://addons/Link to GlobalLogger/logger.gd"
const nom:String = "Lg"

func _enter_tree():
	add_autoload_singleton(nom,path)

func _exit_tree():
	remove_autoload_singleton(nom)
