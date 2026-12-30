@tool
extends Node2D
class_name TerrainGenerator
##all builders compositor. Emit TerrainDrawer as the one required item.

@export_tool_button("generate") var ___asdkjadj = generate
@export_tool_button("draw height") var ___asdj = _draw_heightmap

##in px
@export var map_size:Vector2i = Vector2i(6 * 1024, 3 * 1024)

##one textured quad cell size
@export var step:int = 64

##arr(vec3(x,y,z))
var height_points:PackedVector3Array

##size of heightmap
var grid_size:Vector2i

@onready var h_gener:HeightMapGenerator = $HeightMapGenerator
@onready var h_drawer:DBGNoiseDrawer = $NoiseDrawer
@onready var texture_placer:MapTexturePlacer = $Renderer/MapTexturePlacer
@onready var renderer:TerrainRenderer = $Renderer

@onready var terrain_drawer:TerrainDrawer = $TerrainDrawer

signal generation_complete(terrain:TerrainDrawer)

func generate() -> void:
	h_drawer.reset()
	
	_place_textures()
	var chunks = await renderer.render_chunks(map_size)
	terrain_drawer.set_draw(chunks)

##draw textures from heightmap
func _place_textures() -> void:
	_make_h()
	texture_placer.place_textures_and_draw(height_points,step)

## make heighmap vector<vec3(x,y,h)>
## z[0,1]
func _make_h() -> void:
	grid_size = Vector2(
		ceil(map_size.x / (step)) + 1,
		ceil(map_size.y / step) + 1
		)
	height_points = h_gener.generate_grid(grid_size,step)

func _draw_heightmap() -> void:
	texture_placer.reset()
	_make_h()
	h_drawer.fill(height_points,grid_size,step)
	
func generate_and_die() -> void:
	await generate()
	
	generation_complete.emit(terrain_drawer)
	
	if Engine.is_editor_hint():
		return
	
	terrain_drawer.reparent(get_parent())
	queue_free()
