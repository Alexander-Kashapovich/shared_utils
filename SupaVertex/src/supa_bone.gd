@icon("res://addons/supa/assets/bone.svg")
@tool
extends Node2D
class_name SupaBone

@export_range(0,500,1) var weight_radius:float = 50.0:
	set(val):
		weight_radius = val
		recalc_weights()
		queue_redraw()
		
##[0,1]
@export_range(0,1,0.01) var min_weight:float = 0.0:
	set(val):
		min_weight = val
		if weight < min_weight:
			weight = min_weight
		else:
			recalc_weights()
			
@export_range(0,1,0.01) var weight:float = 0.5:
	set(val):
		weight = val
		recalc_weights()
		queue_redraw()

@export_tool_button("to_rest") var __asgpjapjg = to_rest
@export_tool_button("set_rest") var __asgpjapjasfg = set_rest
@export_tool_button("recalc_weights") var __asgpjapjgafs = recalc_weights
##global
@export var rest:Transform2D

signal request_to_recalc(b:SupaBone)
##for selecting
var c:Control

func _ready() -> void:
	set_notify_transform(1)

##local
func get_offset() -> Transform2D:
	return rest.affine_inverse() * global_transform

func to_rest() -> void: global_transform = rest
func set_rest() -> void: rest = global_transform
func recalc_weights() -> void: request_to_recalc.emit(self)
	
func get_color() -> Color:
	var c = Color.ANTIQUE_WHITE
	var a = 0.05 + weight * 0.05
	c.a = a
	return c

func _draw() -> void:
	draw_circle(Vector2.ZERO,weight_radius,get_color())
	draw_circle(Vector2.ZERO,weight_radius,get_color(),0,0.5)
	draw_line(Vector2.ZERO,Vector2.RIGHT * weight_radius,Color.ANTIQUE_WHITE,3)
	
	for ch in get_children():
		draw_line(Vector2.ZERO,ch.position,Color.ANTIQUE_WHITE,1.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		if get_parent() is SupaBone:
			get_parent().queue_redraw()
