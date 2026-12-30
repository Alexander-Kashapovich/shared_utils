extends Node2D
class_name DBGSounderDraw

@onready var ray_cast_radar: Sounder = $".."

func _ready() -> void:
	await  ray_cast_radar.ready
	ray_cast_radar.new_echo.connect(_new)

var pts:PackedVector2Array
var mark:PackedByteArray

func _new(p:PackedVector2Array,m:PackedByteArray) -> void:
	pts = p
	mark = m
	queue_redraw()

func _draw() -> void:
	
	#for i in pts.size():
		#var p = pts[i] - global_position
		#var c = Color.RED if mark[i] else Color.WHITE
		#draw_circle(p,4,c)
	
	for i in pts.size():
		var p := pts[i] - global_position
		var c := Color.RED if mark[i] else Color.WHITE
		c.a = 1.0 - (p.length_squared() / ray_cast_radar.r ** 2)
		var r := 4 * c.a
		draw_circle(p,r,c)
		c.a = c.a * c.a
		draw_line(p * 0.1,p,c,1)
