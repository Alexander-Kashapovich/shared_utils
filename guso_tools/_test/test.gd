extends Node2D

@export_file("*.tres") var event:String
@onready var event_gui: GusoEventHandler = $EventGUI

@export var s:PackedScene

func _ready() -> void:
	event_gui.event_end.connect(enter)
	enter()
	
func enter() -> void:
	event_gui.enter(load(event))
