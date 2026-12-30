@tool
extends EditorPlugin
class_name SupaPlugin

enum 
{
	DRAG,
	RESTORE,
	ATTRACTOR,
	VORTEX,
	MAX_NULL
}
var tools:Array[SupaBaseTool]
var cur_tool:SupaBaseTool

var active:bool = 0

var radius:float = 50.0
var force:float = 0.6

var gui:SupaGUI

func _ready() -> void:
	set_physics_process(0)

func _enter_tree() -> void:
	gui = load("res://addons/supa/gui/gui.tscn").instantiate()
	
	gui.new_tool.connect(set_new_tool)
	
	tools.resize(MAX_NULL)
	tools[DRAG] = SupaDragger.new()
	tools[RESTORE] = SupaRestore.new()
	tools[ATTRACTOR] = SupaAttractor.new()
	tools[VORTEX] = SupaVortex.new()
	
	cur_tool = tools[DRAG]

func _exit_tree() -> void:
	stop()
	for t in tools:
		t.queue_free()

func set_new_tool(t:int) -> void:
	if not active: 
		active = 1
	elif cur_tool.get_parent():
		get_editor_interface().get_edited_scene_root().remove_child(cur_tool)
		set_physics_process(0)
	
	if t == MAX_NULL: 
		active = 0
		return
	
	var old_tool:SupaBaseTool = cur_tool
	cur_tool = tools[t]
	cur_tool.set_radius(old_tool.get_radius())
	cur_tool.set_force(old_tool.f)
	
	get_editor_interface().get_edited_scene_root().add_child(cur_tool)
	set_physics_process(1)

func _handles(object: Object) -> bool: return object is SupaVertexes

func _edit(object: Object) -> void:
	if object is SupaVertexes:
		start()
	else:
		stop()

func start() -> void:
	cur_tool = tools[DRAG]
	add_control_to_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU,gui)

func stop() -> void:
	remove_control_from_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU,gui)
	set_new_tool(MAX_NULL)

func _forward_canvas_gui_input(event: InputEvent) -> bool:
	return true if active else false

func _physics_process(delta: float) -> void:
	#input brush size
	if Input.is_key_label_pressed(KEY_SHIFT):
		cur_tool.add_radius(Input.get_last_mouse_velocity().x * delta)
		return
	
	#input brush force
	if Input.is_key_label_pressed(KEY_CTRL):
		cur_tool.add_force(Input.get_last_mouse_velocity().x * delta * 0.002)
		return
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		cur_tool.exec(Input.get_last_mouse_velocity() * delta)
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		cur_tool.alt_exec(Input.get_last_mouse_velocity() * delta)
	
	cur_tool.move_to_mouse()
