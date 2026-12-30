@tool
extends GrafPtsSampler
class_name GridSampler

@export var step:float = 20
@export var jitter:FastNoiseLite
@export var jitter_step:float = 10

var _cells:Dictionary[Vector2i,bool]

func build() -> PackedVector2Array:
	var res:PackedVector2Array
	_fill_cells()
	
	var count:Vector2i = Vector2i(size / step) + Vector2i.ONE
	for x in count.x:
		for y in count.y:
			var p = Vector2(x,y) * step
			if jitter:
				p.x += jitter_step * jitter.get_noise_2dv(p + Vector2(y,-x) * step)
				p.y += jitter_step * jitter.get_noise_2dv(p + Vector2(-y,y) * step)
				
			res.append(p)
	return res

func is_clear(p:Vector2) -> bool:
	return _cells[Vector2i(p/step)]

func fill(p:Vector2) -> void:
	_cells[Vector2i(p/step)] = true

func _fill_cells() -> void:
	_cells.clear()
	var grid = size / (Vector2.ONE * step)
	for x in grid.x:
		for y in grid.y:
			_cells[Vector2i(x,y)] = 0
