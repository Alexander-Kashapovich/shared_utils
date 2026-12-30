@abstract
extends Area2D
class_name SupaBaseTool

var vertexes:Array[MorphVertex]

var f:float = 1.0
var sqr:float = 45*45

func _init() -> void:
	area_entered.connect(enter)
	area_exited.connect(exit)
	monitorable = 0
	var cs = CollisionShape2D.new()
	add_child(cs)
	cs.shape = CircleShape2D.new()
	cs.shape.radius = 45
	cs.debug_color = Color(Color.AQUA,0.03)

func enter(a:MorphVertex) -> void: vertexes.append(a)
func exit(a:MorphVertex) -> void: vertexes.erase(a)

func set_radius(val:float) -> void:
	val = clampf(val,1,1024)
	get_child(0).shape.radius = val
	sqr = val * val

func get_radius() -> int:
	return get_child(0).shape.radius

func add_radius(val:float) -> void:
	set_radius(
		get_radius() + val
	)

func set_force(val:float) -> void: 
	val = clampf(val,0,1)
	f = val
	queue_redraw()

func add_force(val:float) -> void:
	set_force(f + val)

func move_to_mouse() -> void:
	global_position = get_global_mouse_position()


@abstract
func exec(move:Vector2) -> void

func alt_exec(move:Vector2) -> void: pass

func _draw() -> void:
	draw_string(ThemeDB.fallback_font,Vector2.UP * get_radius(),str(f).pad_decimals(2))
