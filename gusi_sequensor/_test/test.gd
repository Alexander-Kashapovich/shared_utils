@tool
extends Node2D

@export var deep:int = 150
@export var simple:bool = 1
@export var simple_lines:int = 3

@export var seq:GusiSeq
@export var template:GusiSeqTemplate
@export var seed:int = 0

@export_tool_button("seeds") var _sdf = count_diff_seeds_and_steps
@export var tries:int = 50

const ANONYMOUS:Font = preload("uid://cejb0sfwco2kg")

func count_diff_seeds_and_steps() -> void:
	var fs:Dictionary[int,int]
	for i in tries:
		seq.start(seed + i,template)
		var step = 0
		while step < deep:
			#var x = step * 200
			#var y = step * 0
			#var pos = Vector2(x,y)
			var r := seq._get_next_step()
			if r.is_finish():
				var fin = r.step
				if fs.has(fin):fs[fin] += 1
				else:fs[fin] = 1
				break
			var s = "\n".join(r.to_lines())
			step += 1
			if step == deep:
				print("overstep")
	#print(UtilsStr.str_dict(fs))
	var acc = 0
	for i in fs:
		acc += i * i
	print("av: ",sqrt(float(acc) / fs.size()))
	

func _draw() -> void:
	if simple:_draw_simple()
	else:_draw_total()

func _draw_simple() -> void:
	for i in simple_lines:
		_draw_simple_line(i)

func _draw_simple_line(id:int) -> void:
	var f = ANONYMOUS
	seq.start(seed + id,template)
	var y_off = 60 * id
	var i = 0
	while i < deep:
		var r := seq._get_next_step()
		if r.is_finish():return
		var s = "[%d]%s" % [i,str(r.best).left(4)]
		var pos = Vector2.ONE * i * Vector2(60,0)
		pos.y += 20 * (i%2)
		pos.y += y_off
		draw_multiline_string_outline(f,pos,s,0,-1,16,-1,4,"000")
		draw_multiline_string(f,pos,s,0,-1,16,-1,_color(r))
		i += 1

func _draw_total() -> void:
	var f = ANONYMOUS
	seq.start(seed,template)
	var i = 0
	while i < deep:
		var r := seq._get_next_step()
		if r.is_finish():return
		var s = "\n".join(r.to_lines())
		var pos = Vector2.ONE * i * Vector2(400,0)
		draw_multiline_string_outline(f,pos,s,0,-1,16,-1,8,"000")
		draw_multiline_string(f,pos,s,0,-1,16,-1,_color(r))
		i += 1

func _color(s:GusiSeqStep) -> Color:
	if "Main"		in s.best.flags: return Color("f0f")
	#if "Fight" 		in s.best.flags: return Color("c33")
	#if "EliteFight"	in s.best.flags: return Color("860")
	#if "Boss"		in s.best.flags: return Color("fa0")
	if "Quest"		in s.best.flags: return Color("ff0")
	#if "Heal"		in s.best.flags: return Color("0f0")
	#if "Shop"		in s.best.flags: return Color("00f")
	return Color("fff")
