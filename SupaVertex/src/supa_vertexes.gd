@icon("res://addons/supa/assets/skeleton.svg")
@tool
extends Polygon2D
class_name SupaVertexes



@export var vertex_visible:bool = 1:
	set(val):
		if val != vertex_visible:
			vertex_visible = val
			for m in morphers: m.visible = val

@export_group("build")
@export_range(0,1,0.01) var alpha_threshold:float = 0.1
@export var epsilon:float = 4.0
## in px
@export var step:int = 30
@export var rest_polygon:PackedVector2Array
@export var morph_polygon:PackedVector2Array
@export var morphers:Array[MorphVertex]
@export_tool_button("Build") var __asdasf = build_polygon

@export_group("skeleton")

@export var skeleton_enabled:bool = 1:
	set(val):
		skeleton_enabled = val
		set_process(val)

@export var root:SupaBone:
	set(val):
		root = val
		if val:
			calc_bones()
			set_rest()
			attach_bones()
		else:
			supabons.clear()
			supa_weights.clear()

@export var supa_weights:Dictionary[SupaBone,PackedFloat32Array]
@export var supabons:Array[SupaBone]

@export_tool_button("calc bones") var __safhaohg = calc_bones
@export_tool_button("set_rest") var _asfasgag = set_rest
@export_tool_button("attach_bones_and_weights") var __asdasfag = attach_bones
@export_tool_button("to_rest") var _asfasgdfhag = to_rest

func _ready() -> void:
	skeleton_enabled = 0
	calc_bones()
	rebuild_morph_vertexes()
	PhysicsServer2D.set_active(1)

func build_polygon() -> void:
	var bm:BitMap = BitMap.new()
	bm.create_from_image_alpha(texture.get_image(),alpha_threshold)
	
	var pre_polygons:Array[PackedVector2Array] = bm.opaque_to_polygons(
		Rect2(Vector2.ZERO,texture.get_size()),
		epsilon)
	
	var max_polygon:PackedVector2Array
	var max_area:float = -1
	for pol in pre_polygons:
		var a:float = area(pol)
		if a > max_area:
			max_area = a
			max_polygon = pol
		
	polygon = max_polygon
	
	var pts:Vector2 = texture.get_size() / step
	var internal_polygon:PackedVector2Array
	for x:int in pts.x:
		for y:int in pts.y:
			var point:Vector2 = Vector2(
				x * step,
				y * step
				)
			if Geometry2D.is_point_in_polygon(point,polygon):
				internal_polygon.push_back(point)
	
	polygon = polygon + internal_polygon
	internal_vertex_count = internal_polygon.size()
	rest_polygon = polygon.duplicate()
	morph_polygon = polygon.duplicate()
	
	polygons.clear()
	var s:PackedInt32Array = Geometry2D.triangulate_delaunay(polygon)
	
	if s.is_empty():
		print("CANT TRIANGULATE")
	
	for i in range(0, s.size(), 3):
		var a = s[i]
		var b = s[i + 1]
		var c = s[i + 2]
		polygons.append([a,b,c])
	uv = polygon.duplicate()
	
	rebuild_morph_vertexes()
	if not supabons.is_empty():
		attach_bones()

func area(polygon: PackedVector2Array) -> float:
	var res:float = 0.0
	var n:int = polygon.size()
	for i:int in n:
		var x1:float = polygon[i].x
		var y1:float = polygon[i].y
		var x2:float = polygon[(i + 1) % n].x
		var y2:float = polygon[(i + 1) % n].y
		res += x1 * y2 - x2 * y1
	res = abs(res) / 2.0
	return res

func rebuild_morph_vertexes() -> void:
	for ch in morphers:
		if is_instance_valid(ch):
			ch.queue_free()
	morphers.resize(polygon.size())
	
	for i in polygon.size():
		var mv:MorphVertex = MorphVertex.new()
		add_child(mv)
		morphers[i] = mv
		mv.vertex_id = i
		mv.set_pos(polygon[i])

func set_rest() -> void: for b in supabons: b.set_rest()
func to_rest() -> void: for b in supabons: b.to_rest()

func calc_bones() -> void:
	if not root:
		print("no root")
		return
	else:
		root.name = "root"
	
	supabons = _get_bones_rec(root)
	for b in supabons:
		b.request_to_recalc.connect(attach_bone)

func _get_bones_rec(from:SupaBone) -> Array[SupaBone]:
	var res:Array[SupaBone] = [from]
	for ch in from.get_children():
		if ch is SupaBone:
			res.append_array(_get_bones_rec(ch))
	return res
	
func attach_bones() -> void:
	supa_weights.clear()
	for b in supabons:
		attach_bone(b)

##when ATTACH_BONES and bone change self properties
func attach_bone(b:SupaBone) -> void:
	print("calculation " + b.name)
	var w:PackedFloat32Array
	w.resize(polygon.size())
	
	for i in polygon.size():
		var p:Vector2 = rest_polygon[i]
		var l:float = (to_global(p) - b.rest.origin).length()
		var weight:float
		if l > b.weight_radius:
			weight = 0
		else:
			weight = b.min_weight + (1 - b.min_weight) * b.weight * (1 - l/b.weight_radius)
		w[i] = weight
	
	supa_weights[b] = w

func _process(delta: float) -> void:
	apply_supa_skeleton()
	
func apply_supa_skeleton() -> void:
	for i in polygon.size():
		var vertex : Vector2 = morph_polygon[i]
		
		for bon in supa_weights.keys():
			var w: float = supa_weights[bon][i]
			if w <= 0.0: continue
			
			# пивот - трансформ - разпивот - xform
			vertex = (
				bon.rest * 
				Transform2D.IDENTITY.interpolate_with(bon.get_offset(),w) * 
				bon.rest.affine_inverse() * 
				vertex
				)

		polygon[i] = vertex
		morphers[i].set_pos(polygon[i])

#func _draw() -> void:
	#for i in polygon.size():
		#var rest:Vector2 = rest_polygon[i]
		#var morphed:Vector2 = morph_polygon[i]
		#var result:Vector2 = polygon[i]
		#draw_rect(Rect2(Vector2(rest.x - 1,rest.y - 1),Vector2(2,2)),Color.GRAY,0,1)
		#draw_rect(Rect2(Vector2(morphed.x - 1,morphed.y - 1),Vector2(2,2)),Color.INDIAN_RED,0,1)
		#draw_rect(Rect2(Vector2(result.x - 1,result.y - 1),Vector2(2,2)),Color.GREEN_YELLOW,0,1)
		
