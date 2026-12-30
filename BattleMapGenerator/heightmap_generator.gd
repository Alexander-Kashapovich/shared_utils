@tool
extends Node
class_name HeightMapGenerator

@export var noise_big:FastNoiseLite
@export var noise_small:FastNoiseLite

##p.z  [0,1]
func generate_grid(grid:Vector2i,step:int) -> PackedVector3Array:
	var points:PackedVector3Array
	points.resize(grid.x * grid.y)

	for j in range(grid.y):
		for i in range(grid.x):
			var offset_x = (j % 2) * step * 0.5
			var pos = Vector2(
				i * step + offset_x,
				j * step
			)
			var hb: float = noise_big.get_noise_2d(pos.x, pos.y)
			var hs: float = noise_small.get_noise_2d(pos.x,pos.y)
			var h:float = hb + hs
			h = (h + 2)/4.0
			points[i + j * grid.x] = Vector3(pos.x, pos.y, h)
	return points

## packed vector is ref
func smooth_heightmap(passes:int,points:PackedVector3Array,grid:Vector2i) -> void:
	for _p in passes:
		for j in range(grid.y):
			for i in range(grid.x):
				var sum = points[i + j * grid.x].z
				var count = 1
				for n in get_hex_neighbors(i + j*grid.x, grid):
					sum += points[n].z
					count += 1
				points[i + j * grid.x].z = sum / count

## TopLeft,TopRight,Left,Right,BotLeft,BotRight
## gut tested
static func get_hex_neighbors(idx:int,grid:Vector2i) -> Array[int]:
	var x := idx % grid.x
	var y := idx / grid.x
	var even:bool = 1 if y %2 else 0
	var offsets = [
		Vector2i(0 if even else -1, -1),
		Vector2i(1 if even else 0, -1),
		Vector2i(-1, 0),
		Vector2i(1, 0),
		Vector2i(0 if even else -1,1), 
		Vector2i(1 if even else 0, 1)
	]
	var neighbors:Array[int]
	for offset in offsets:
		var nx = x + offset.x
		var ny = y + offset.y
		if (nx >= 0 && 
			nx < grid.x &&
			 ny >= 0 && 
			ny < grid.y):
			neighbors.append(nx + ny * grid.x)
	return neighbors

## id of near point in hex grid
## gut tested
func find_near_cell_id(target:Vector2,grid_size:Vector2,step:int) -> int:
	var x := snappedi(target.x,step)
	var y := snappedi(target.y,step)
	var ix = clamp((x/step),0,grid_size.x)
	var iy = clamp((y/step),0,grid_size.y)
	var res = ix + iy * grid_size.x
	return res
