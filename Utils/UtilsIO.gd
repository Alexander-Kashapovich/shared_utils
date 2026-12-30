extends Node
class_name UtilsIO


static func read_txt(path:String) -> String:
	return FileAccess.open(path, FileAccess.READ).get_as_text()
