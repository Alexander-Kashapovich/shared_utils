@tool
extends Node2D


@onready var parabola_cast: ParabolaCast = $ParabolaCast
@onready var parabola_drawer: ParabolaDrawer = $ParabolaCast/ParabolaDrawer


func _enter_tree() -> void:
	PhysicsServer2D.set_active(1)
	
func _exit_tree() -> void:
	PhysicsServer2D.set_active(0)
	
