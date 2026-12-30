@tool
extends UnitPropertyBarBase
class_name UnitPropertyLabel

@export var label:Label
@export var show_cur:bool = true
@export var show_max:bool = true
@export var show_percent:bool = true
@export var num_format:String = "%d"

func _set_cur(new_val:float) -> void:
	_cur = new_val

	var values:PackedStringArray = []
	if show_cur:
		values.append(num_format % _cur)
	if show_max:
		values.append(num_format % _max_val)

	var lines:PackedStringArray = []
	if not values.is_empty():
		lines.append(" / ".join(values))
	if show_percent:
		var percent:float = _cur / _max_val * 100.0 if _max_val != 0 else 0.0
		lines.append(num_format % percent + "%")

	label.text = "\n".join(lines)
