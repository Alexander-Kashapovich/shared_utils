@tool
extends MultiMeshInstance2D
class_name WaterLayer
@export var field_size:Vector2 = Vector2(1920,1080)
@export var grid_step:float = 64

@export_tool_button("go") var __asdasfasf = fill
func fill() -> void:
	z_index = -128
	#centered texture
	#position = -Vector2.ONE  * grid_step/2
	
	multimesh = MultiMesh.new()
	multimesh.mesh = QuadMesh.new()
	(multimesh.mesh as QuadMesh).size = grid_step * Vector2.ONE * 1.5
	
	var cells:Vector2i = ceil(field_size/grid_step)
	
	multimesh.instance_count = cells.x*cells.y
	for j:int in cells.y:
		for i:int in cells.x:
			var pos:Vector2
			pos = Vector2(i,j)*grid_step + Vector2(grid_step,grid_step)/2
			pos.x += grid_step/2 * (j%2)
			multimesh.set_instance_transform_2d(i + j*cells.x,Transform2D(0,pos))
