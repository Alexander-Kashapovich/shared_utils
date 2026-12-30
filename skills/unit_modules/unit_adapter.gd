@abstract
extends Node
class_name DiaUnitAdapt

signal died

var last_apply_point:Vector2
var last_cast_point:Vector2

##Positions
@abstract func get_current_cast_point() -> Vector2
@abstract func get_current_apply_point() -> Vector2

##Health
@abstract func is_alive() -> bool
@abstract func apply_hurt(val:float) -> void

##Utils
@abstract func apply_buff(buff:DiaBuffProcessor) -> void
@abstract func get_fx_root() -> Node2D
