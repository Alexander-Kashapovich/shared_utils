@tool
extends Node2D
class_name MoniMemory

@export_tool_button("GO") var _asd = start
@export_tool_button("FORCE") var _asdvsv = _tick
@export_tool_button("STOP") var _assdd = stop

@export var threshold:float = 0.8
#Sec
@export var time_thershold:int = 60 * 60 * 3

@onready var timer: Timer = $Timer
var data:PackedFloat64Array

func _ready() -> void:
	timer.timeout.connect(_tick)

func start() -> void:
	data.clear()
	MoniUtils.notify("OOM START","")
	timer.start()
	visible = 0
	_tick()

func stop() -> void:
	timer.stop()
	queue_redraw()

func _tick() -> void:
	var res = MoniUtils.get_free_mem()
	data.append(res.percentage)
	if res.percentage > threshold:
		MoniUtils.notify_crit("OVER MEM %","%.2f%%" % (res.percentage * 100))
	if data.size() * timer.wait_time > time_thershold:
		MoniUtils.notify("TIME","")
	queue_redraw()
	print(data.size())

func _draw() -> void:
	var x_m = 1000.0
	var y_m = 500.0
	var n = data.size()
	draw_rect(Rect2(Vector2.ZERO,Vector2(x_m,-y_m)),Color.DARK_GRAY)
	var pts:PackedVector2Array
	for i in n:
		var x = float(i) / (n-1) * x_m
		var y = -data[i] * y_m
		pts.append(Vector2(x,y))
	draw_polyline(pts,Color.BLACK,5)
	
		
		
		
