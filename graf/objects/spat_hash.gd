extends RefCounted
class_name SpatialQuadOnePointHash

##Requires only ONE object per cell

## Repalce to dirty cache from avoid?

var pts_hash:Dictionary[Vector2i,Vector2]

var size:Vector2
var cell_size:Vector2
var _grid_size:Vector2i

const EMPTY:Vector2 = Vector2(-INF,-INF)

## build and fill EMPTY
func build(_size:Vector2,step:int) -> void:
	pts_hash.clear()
	cell_size = step * Vector2.ONE
	_grid_size = _size /cell_size
	size = Vector2(_grid_size) * cell_size
	
	for x in _grid_size.x:
		for y in _grid_size.y:
			pts_hash[Vector2i(x,y) ] = EMPTY

## cell must be EMPTY
func append_pt(point:Vector2) -> void:
	var pos:Vector2i = point/ cell_size
	assert(pts_hash[pos] == EMPTY)
	pts_hash[pos] = point

## false if cell not EMPTY
func can_append(point:Vector2) -> bool:
	var pos:Vector2i = point/ cell_size
	return  pts_hash[pos] == EMPTY

## return real pts
func get_pts_around(pos:Vector2,around:int = 1) -> PackedVector2Array:
	var res:PackedVector2Array
	
	var cell:Vector2i = pos / cell_size
	
	var x_start = cell.x - around
	var x_end = cell.x + around + 1
	
	x_start = 0 if x_start < 0 else x_start
	x_end = x_end if x_end < _grid_size.x else _grid_size.x

	for x in (range(x_start,x_end)):
	
		var y_start = cell.y - around
		var y_end = cell.y + around + 1
		
		y_start = 0 if y_start < 0 else y_start
		y_end = y_end if y_end < _grid_size.y else _grid_size.y
	
		for y in (range(y_start,y_end)):
				var p = pts_hash[Vector2i(x,y)]
				if p != EMPTY:
					res.append(p)
	return res

func get_indexes_around(pos:Vector2,around:int = 1) -> Array[Vector2i]:
	var res:Array[Vector2i]
	
	var cell:Vector2i = pos / cell_size
	
	var x_start = cell.x - around
	var x_end = cell.x + around + 1
	
	x_start = 0 if x_start < 0 else x_start
	x_end = x_end if x_end < _grid_size.x else _grid_size.x

	for x in (range(x_start,x_end)):
	
		var y_start = cell.y - around
		var y_end = cell.y + around + 1
		
		y_start = 0 if y_start < 0 else y_start
		y_end = y_end if y_end < _grid_size.y else _grid_size.y
	
		for y in (range(y_start,y_end)):
				res.append(Vector2i(x,y))
	return res
