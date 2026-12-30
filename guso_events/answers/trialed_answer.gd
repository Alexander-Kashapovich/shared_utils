@icon("res://assets/guso_icons/diagram.svg")
@tool
extends GusoAnswer
class_name GusoConditionalAnswer

@export var trials:Array[GusoAnswerTrial]

##Replaces parent's text
@export_multiline var fail_text:String

@export_flags(
	"Show if Fail",
	"Show trials if pass",
	"Show trials if fail") 
var flags:int = 0

var _is_valid:bool = 1

func setup(bb:GusoBB) -> void:
	_is_valid = 1
	var last_trial:int
	for i in trials.size():
		var trial = trials[i]
		if not trial.exec(bb):
			_is_valid = 0
			last_trial = i
			break
	
	#base
	if _is_valid or not fail_text:
		_formatted_text = _text.format(bb)
	else:
		_formatted_text = fail_text.format(bb)
	
	#show trials if pass
	if (((flags >> 1) & 1) and _is_valid):
		_formatted_text += "[i]"
		_formatted_text += "[color=RED]"
		for trial in trials:
			_formatted_text += "([%s])" % trial
		_formatted_text += "[/color]"
		_formatted_text += "[/i]"
	
	#show trials if fail
	if (((flags >> 2) & 1) and !_is_valid):
		_formatted_text += "[i]"
		_formatted_text += "[color=RED]"
		_formatted_text += "(NOT %s)" % trials[last_trial]
		_formatted_text += "[/color]"
		_formatted_text += "[/i]"

func able_to_show() -> bool:
	return ((flags >> 0) & 1) and not _is_valid

func is_valid() -> bool:
	return _is_valid
