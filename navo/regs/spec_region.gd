@tool
extends NavigationRegion2D
class_name NavoSpecialRegion
##Region with custom outlines. Region to cut from main Plain

@export_tool_button("create") var ___asdsad = create_outline
@export_tool_button("bake") var __asdasf = rebake

@export var _outline: PackedVector2Array


func create_outline() -> void:
	var pols: Array[PackedVector2Array]

	for ch in get_children():
		ch.rebake()
		pols.append(ch.get_polygon())

	_outline = pols.pop_back()

	for pol in pols:
		var s = Geometry2D.merge_polygons(_outline, pol)
		if not s.is_empty():
			_outline = s[0]

	_outline = global_transform.affine_inverse() * _outline


##Глобальные координаты, для NavoPlain
func get_outline() -> PackedVector2Array:
	if _outline.is_empty():
		create_outline()
	return global_transform * _outline


func rebake() -> void:
	var data := NavigationMeshSourceGeometryData2D.new()
	var p := navigation_polygon
	p.clear_polygons()
	p.clear_outlines()
	p.agent_radius = 0.0

	p.add_outline(_outline)

	var inv := global_transform.affine_inverse()
	for o in get_tree().get_nodes_in_group("nv_geom"):
		data.add_obstruction_outline(inv * (o.global_transform * o.vertices))

	NavigationServer2D.bake_from_source_geometry_data(p, data)
