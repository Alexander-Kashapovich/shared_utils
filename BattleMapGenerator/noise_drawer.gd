@tool
extends MultiMeshInstance2D
class_name DBGNoiseDrawer
##Dbg tool. Test Height and Height Map

@export_range(0,1,1e-5) var threshold:float = 0.5:
	set(val):
		if not Engine.is_editor_hint():
			return
		threshold = val
		if not multimesh:
			return
		recolor()

func fill(points:PackedVector3Array,grid_size:Vector2i,step:int) -> void:
	multimesh = MultiMesh.new()
	multimesh.use_colors = true
	
	multimesh.mesh = SphereMesh.new()
	(multimesh.mesh as SphereMesh).height = step
	(multimesh.mesh as SphereMesh).radius = step/2
	(multimesh.mesh as SphereMesh).radial_segments = 4
	(multimesh.mesh as SphereMesh).rings = 8
	
	multimesh.instance_count = grid_size.x * grid_size.y
	for x in grid_size.x:
		for y in grid_size.y:
			var id = x + y* grid_size.x
			var z = points[id].z
			multimesh.set_instance_transform_2d(id,Transform2D(0,Vector2(step*x,step*y)))
			
			var col:Color
			if z > threshold:
				col = Color(z,z,z)
			else:
				col = Color(z,0,0)
			multimesh.set_instance_color(id,col)

func recolor() -> void:
	for id in multimesh.instance_count:
		var z = multimesh.get_instance_color(id).r
		var col:Color
		if z > threshold:
			col = Color(z,z,z)
		else:
			col = Color(z,0,0)
		multimesh.set_instance_color(id,col)
	
func reset() -> void:
	multimesh = null
