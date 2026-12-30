@icon("res://assets/guso_icons/diagram(1).svg")
@tool
extends GusoPage
class_name GusoMultiPage

@export_category("Pages")
@export_multiline var _textes:PackedStringArray

func get_counter_key() -> String:
	return resource_path.get_file().get_basename() +":mp_c"

func setup(bb:GusoBB) -> void:
	var counter = bb.try_get(get_counter_key())
	if counter == null:
		bb.set_or_add(get_counter_key(),0)
	
	counter = bb.get(get_counter_key())
	if counter == _textes.size():
		super.setup(bb)
	else:
		_formatted_text = _textes[counter].format(bb.formator())
		bb.set(get_counter_key(),counter + 1)

#return Text : clickable
func get_answers(bb:GusoBB) -> Array[GusoAnswer]:
	var counter:int = bb.get(get_counter_key())
	#last getter
	if counter == _textes.size():
		bb.erase(get_counter_key())
		return super.get_answers(bb)
	else:
		return [GusoAnswer.create_next(self)]
