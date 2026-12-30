@tool
extends Area2D
class_name MorphVertex

## from [SupaPolygon]
@export var vertex_id:int

@onready var pol:SupaVertexes = get_parent()

func _init() -> void:
	var cs = CollisionShape2D.new()
	cs.shape = CircleShape2D.new()
	cs.shape.radius = 1
	add_child(cs)

##local
func move(amount:Vector2) -> void:
	position += amount
	pol.morph_polygon[vertex_id] = pol.morph_polygon[vertex_id] + amount

func move_to_rest(amount:float) -> void:
	var vec:Vector2 = pol.rest_polygon[vertex_id] - pol.morph_polygon[vertex_id]
	var dir:Vector2 = vec.normalized()
	var val:float = vec.length() * 1e-1
	move(dir * amount * val)

func set_to_rest() -> void:
	var rest:Vector2 = pol.rest_polygon[vertex_id]
	position = rest
	pol.morph_polygon[vertex_id] = rest

##local
func set_pos(val:Vector2) -> void:
	position = val

func _draw() -> void:
	draw_line(Vector2(-1,-1), Vector2(1,1),Color.WHITE,0.5)
	draw_line(Vector2(-1,1), Vector2(1,-1),Color.WHITE,0.5)
