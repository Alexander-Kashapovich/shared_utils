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
