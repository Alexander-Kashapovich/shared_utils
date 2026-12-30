@tool
extends SupaBaseTool
class_name SupaVortex

func exec(move:Vector2) -> void:
	to_vortex(-move.length())
	
func alt_exec(move:Vector2) -> void:
	to_vortex(move.length())
	
func to_vortex(vel:float) -> void:
	for v:MorphVertex in vertexes:
		
		var vec:Vector2 = global_position - v.global_position
		var sql:float = vec.length_squared()
		
		var w:float = 1.0 - sql/sqr
		
		var tdir:Vector2 = vec.normalized()
		var dir:Vector2 = Vector2(tdir.y,-tdir.x)
		
		v.move(dir * vel * w * f)
