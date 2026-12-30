extends Node
class_name GlobalLogger

var _log:String
var _txt:RichTextLabel
func setup(val:RichTextLabel) -> void:
	assert(!_txt)
	_txt = val
	_txt.append_text(_log)

func lg(s:String) -> void:
	_log += s + "\n"
	if _txt:
		_txt.append_text(s + "\n")
