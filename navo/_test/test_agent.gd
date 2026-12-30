extends Node2D
class_name DBGNavoAgent

@onready var nav_comp: Navo_Comp = $NavComp

func _ready() -> void:
	nav_comp.on()

func _process(delta: float) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var dir = position.direction_to(get_global_mouse_position())
		position += dir * 800 * delta
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		nav_comp.set_target_manual(get_global_mouse_position())
	if Engine.get_frames_drawn() % 20:
		queue_redraw()

func _draw() -> void:
	var pts = nav_comp._res.path.duplicate()
	for i in pts.size():
		pts[i] = pts[i] - global_position
	draw_polyline(pts,Color.BLACK,4)
