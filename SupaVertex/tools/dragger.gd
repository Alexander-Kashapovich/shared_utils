@tool
extends SupaBaseTool
class_name SupaDragger

var noise:FastNoiseLite

func _ready() -> void:
	noise = FastNoiseLite.new()
func exec(move:Vector2) -> void:
	for v:MorphVertex in vertexes:
		
		var sql:float = (global_position - v.global_position).length_squared()
		
		var w:float = 1.0 - sql/sqr
		
		v.move(move * w * f)


func alt_exec(move:Vector2) -> void:
	for v:MorphVertex in vertexes:
		
		var sql:float = (global_position - v.global_position).length_squared()
		
		var w:float = 1.0 - sql/sqr
		var l:float = move.length()
		var dir:Vector2 = Vector2(
			noise.get_noise_1d(hash(v) + global_position.x),
			noise.get_noise_1d(hash(v) + global_position.y + 12384)
			)
		
		v.move(dir * l * w * f)
