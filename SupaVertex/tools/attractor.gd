@tool
extends SupaBaseTool
class_name SupaAttractor

func exec(move:Vector2) -> void:
	attract(move.length() * 0.5)

func alt_exec(move:Vector2) -> void:
	attract(-move.length() * 0.5)

func attract(vel:float) -> void:
	for v:MorphVertex in vertexes:
	
		var vec:Vector2 = global_position - v.global_position
		var sql:float = vec.length_squared()
		
		var w:float = 1.0 - sql/sqr
		
		var dir:Vector2 = vec.normalized()
		v.move(dir * vel * w * f)
