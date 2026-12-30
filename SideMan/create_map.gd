extends Node2D
class_name DBGSideMan_MapCreator

@export var left:Array[InputEvent]
@export var right:Array[InputEvent]
@export var down:Array[InputEvent]
@export var up:Array[InputEvent]
@export var jump:Array[InputEvent]

func _ready() -> void:
	_upd_action("left",left)
	_upd_action("right",right)
	_upd_action("up",up)
	_upd_action("down",down)
	_upd_action("jump",jump)
	ProjectSettings.save()

func _upd_action(act: String, events: Array[InputEvent]) -> void:
	var action := {
		"deadzone": 0.5,
		"events": events
	}

	ProjectSettings.set("input/" + act, action)
	print("Updated action: ", act)
