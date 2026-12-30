@tool
extends ColorRect
class_name TensorView

func _init() -> void:
	color = Color.DIM_GRAY
	size = Vector2(250,400)

@export var tns:Tensor3f
func setup(t:Tensor3f) -> void:
	tns = t
	t.modified.connect(queue_redraw)
	name = t.nom
	queue_redraw()

func _draw() -> void:
	var result: Array[PackedStringArray]
	var sz = tns.sz
	for i in sz.x:
		var layer_str:PackedStringArray
		for j in sz.y:
			var row_str := "| "
			for k in sz.z:
				var val = tns.at(i,j,k)
				row_str += UtilsStr.str_float_exp(val) + " "
			row_str += "|"
			layer_str.append(row_str)
		result.append(layer_str)
	
	var y:int = 18
	var y_step:int = 18
	drow_str(name,Vector2(size.x / 2,0),size.x)
	y += y_step * 2
	for lay in result:
		for row:String in lay:
			var words:PackedStringArray = row.split(" ")
			var step = size.x / (words.size() -1)
			for word_i in words.size():
				var pos_x = word_i * step
				var word: = words[word_i]
				drow_str(word,Vector2(pos_x,y),step)
			y += y_step
		y += y_step
	size.y = y - y_step * 2

func drow_str(s:String,pos:Vector2,w:float) -> void:
	var font = ThemeDB.fallback_font
	var sz = font.get_string_size(s)
	draw_string_outline(ThemeDB.fallback_font,pos - sz/2,s,0,
	w,16,3,Color.BLACK)
	draw_string(ThemeDB.fallback_font,pos - sz/2,s)
