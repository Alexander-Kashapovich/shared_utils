@tool
extends EditorPlugin

var highlighter: EditorSyntaxHighlighter
var guso_extension:String = "gust"

func _enter_tree():
	highlighter = preload("lang/highlighter.gd").new()
	EditorInterface.get_script_editor().register_syntax_highlighter(highlighter)
	var sts := EditorInterface.get_editor_settings()
	var st = "docks/filesystem/textfile_extensions"
	var exts = sts.get_setting(st) + "," + guso_extension
	sts.set_setting(st,exts)
	
func _exit_tree():
	EditorInterface.get_script_editor().unregister_syntax_highlighter(highlighter)
	highlighter = null
	var sts := EditorInterface.get_editor_settings()
	var st = "docks/filesystem/textfile_extensions"
	var exts = sts.get_setting(st).replace(","+guso_extension,"")
	sts.set_setting(st,exts)
