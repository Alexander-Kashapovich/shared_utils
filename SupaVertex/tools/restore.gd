@tool
extends SupaBaseTool
class_name SupaRestore

func exec(move:Vector2) -> void:
	var vel:float = move.length() * 0.2
	
	for v:MorphVertex in vertexes:
		
		var sql:float = (global_position - v.global_position).length_squared()
		
		var w:float = 1.0 - sql/sqr
		
		v.move_to_rest(vel * w * f)

func alt_exec(move:Vector2) -> void:
	for v:MorphVertex in vertexes:
		v.set_to_rest()
