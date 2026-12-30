@tool
extends NavigationRegion2D
class_name NavoPlain
##Main canvas

@export_tool_button("rebake") var __asdasf = rebake

@export var size:Vector2 = Vector2(1920,1080)

@export var special_regions:Array[NavoSpecialRegion]
@export var group_name:StringName

func rebake() -> void:
	#carve obstructions
	var data := NavigationMeshSourceGeometryData2D.new()
	var inv := global_transform.affine_inverse()

	var p := navigation_polygon
	p.clear_polygons()
	p.clear_outlines()
	p.agent_radius = 0.0

	p.add_outline(SupaGeometry.create_rectv(size))
	
	#Other regions
	var oth:Array[NavoSpecialRegion]
	oth.assign(get_tree().get_nodes_in_group(group_name))
	print(oth)
	for r:NavoSpecialRegion in special_regions + oth:
		data.add_obstruction_outline(inv * r.get_outline())
	
	#Default obstacles
	for o in get_tree().get_nodes_in_group("nv_geom"):
		data.add_obstruction_outline(inv * (o.global_transform * o.vertices))

	NavigationServer2D.bake_from_source_geometry_data(p, data)
