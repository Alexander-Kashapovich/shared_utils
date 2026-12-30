extends Node
class_name UtilsStr

static func bb_color(color:Color,s:String) -> String:
	return "[color=%s]%s[/color]" % [color.to_html(0),s]

static func bb_i(s:String) -> String:
	return "[i]%s[/i]" % s

static func get_percent(f:float) -> String:
	return "%d%%" % (f * 100)

static func get_padding(line:String) -> int:
		var pad:int = 0
		while pad < line.length() and line[pad] == "\t":
			pad += 1
		return pad

static func get_closest(s:String, cands:PackedStringArray,thres:float = 0.1) -> String:
	var best := ""
	var best_score := 0.1
	for c in cands:
		var score := s.similarity(c)
		if score > best_score:
			best_score = score
			best = c
	return best

static func str_float_exp(val:float) -> String:
	var aval:float = abs(val)
	if aval >= 1e3:
		var orders:int = log(aval)/log(10) / 3
		var res:float = val / pow(1e3,orders)
		return "%.0f" % res + "k".repeat(orders)
	elif aval >= 1e1:
		return "%.0f" % val
	elif aval == 0.0:
		return "0"
	elif aval >= 1e-1:
		return "%.1f" % val
	elif aval >= 1e-4:
		return "%.2f" % val
	else:
		return "."

static func str_dict(dict:Dictionary,tab:String = "") -> String:
	var s:String = ""
	for k in dict.keys():
		var val = dict[k]
		if val is Dictionary:
			s += tab + "|%-10s : \n" % [k]
			s += str_dict(val,tab + "    ")
		else:
			s += tab + "|%-10s : %s| \n" % [k,val]
		
	return s

static func str_dict_f(dict:Dictionary,tab:String = "") -> String:
	var s:String = ""
	for k in dict.keys():
		s += tab + "|%-12s : %.2f| \n" % [k,dict[k]]
	return s

static func str_dict_packed_f(dict:Dictionary,tab:String = "") -> String:
	var s:String = ""
	var max_in_column:int
	for k in dict.keys():
		var line:PackedStringArray
		for n:float in dict[k]:
			line.append("%3.2f" % n)
		s += tab + "|%-6s  %s\n" % [str(k).left(5),"|".join(line)]
	return s

static func str_dict_bool(dict:Dictionary) -> String:
	return "\n".join(dict.keys())

static func str_scene_path(s:String) -> String:
	var id := ResourceUID.text_to_id(s)
	if ResourceUID.has_id(id):
		return ResourceUID.get_id_path(id).get_file()
	return s.get_file()
