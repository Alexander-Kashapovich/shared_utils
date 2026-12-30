extends Node2D

@export var p:Node
@export var t:Node

@export var skills:Array[DiaSkill]

@onready var logger: RichTextLabel = $Logger

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.is_echo():
			if event.keycode >= KEY_1 and event.keycode <= KEY_9:
				click(event.keycode - KEY_1)

func click(i:int) -> void:
	if i < skills.size():
		var s := skills[i]
		var ctx := DiaExecCtx.new()
		if t.dia_adapter.is_alive():
			ctx.setup(p.dia_adapter,t.dia_adapter,get_global_mouse_position())
			s.execute(ctx)
		logger.append_text("%s executed\n" % s.nom)

func _physics_process(delta: float) -> void:
	var mov = 500 * delta
	var m = get_global_mouse_position()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		p.global_position += mov * p.global_position.direction_to(m)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		t.global_position += mov * t.global_position.direction_to(m)
