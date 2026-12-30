extends Area2D
class_name Radar
##Look around and collect bodies.
##Provide data for RadarDrawer. Iclude Platforms

signal observed(b:PhysicsBody2D)
signal exited(b:PhysicsBody2D)

var objects:Array[Unit]

func _ready() -> void:
	body_entered.connect(on_observed)
	body_exited.connect(on_exited)
	
func on_observed(b:Node2D) -> void:
	observed.emit(b)
	if b is Unit:
		objects.append(b)

func on_exited(b:Node2D) -> void:
	exited.emit(b)
	if b is Unit:
		objects.erase(b)

func get_r() -> float:
	return get_child(0).shape.radius
