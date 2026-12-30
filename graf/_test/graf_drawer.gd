@tool
extends Node2D
class_name DBGGrafDrawer

var g:Graf
var size:Vector2

var locus_outlines:Array[PackedVector2Array]
var clusters_polyx:Array[PackedVector2Array]

func draw(_g:Graf,sz:Vector2) -> void:
	if not Engine.is_editor_hint():
		return
	g = _g
	size = sz
	queue_redraw()
	_create_clusters()
	
func _draw() -> void:
	if not g:return
	draw_rect(Rect2(Vector2.ZERO,size),Color.DARK_SLATE_GRAY)
	_draw_clusters()
	
	#points
	for n in g.get_nodes():
		var p = n.pos
		var psz = sqrt(n.traffic) + 1
		assert(n.traffic != -1,"NO TRAFIC")
		draw_circle(p,psz + 2,Color.BLACK)
		draw_circle(p,psz,Color.RED)
	
	#links	
	for n in g.get_nodes():
		for to in n.links.values():
			var psz = sqrt(n.traffic) + 4
			assert(n.traffic != -1)
			_draw_arrow(to, Color.BLACK,3,psz)
			_draw_arrow(to, Color.WHITE,1,psz)
	
	#names
	for n in g.get_nodes():
		_draw_s("%.1f" % n.traffic,n.pos + Vector2.UP * 10)

func _draw_arrow(e:GrafEdge, color: Color,w:float,shrink:float) -> void:
	var from := e.from.pos
	var to := e.to.pos
	
	var dir := (to - from).normalized()
	var right := Vector2(-dir.y, dir.x)

	var offset := right * 2.0
	
	var start := from + dir * shrink + offset
	var end := to - dir * shrink + offset

	draw_line(start, end, color,w)
	var arrow_size := 8
	var angle := 0.5
	
	var al := end - dir.rotated(angle) * arrow_size
	var ar := end - dir.rotated(-angle) * arrow_size
	
	draw_line(end, al, color, w)
	draw_line(end, ar, color, w)

func _draw_s(s:String,where:Vector2) -> void:
	draw_string_outline(
		ThemeDB.fallback_font,where,s,
		HORIZONTAL_ALIGNMENT_CENTER,-1,16,4,
		Color.BLACK)
	draw_string(ThemeDB.fallback_font,where,s)

func _draw_clusters() -> void:
	for h in clusters_polyx:
		draw_colored_polygon(
			h,
		Utils.rand_color(Utils.hash_point(h[0]) ^ h.size()))
	for out in locus_outlines:
		draw_polyline(out,Color.BLACK,2)

func _create_clusters() -> void:
	clusters_polyx.clear()
	locus_outlines.clear()
	var locuses:Dictionary[GrafNode,PackedVector2Array] = _calc_voronoi()
	
	var i:int = 0
	for cls:Array in g.get_all_clusters():
		i += 1
		assert(not cls.is_empty(),"EMPTY CLUSTER")
		var polyx:Array[PackedVector2Array]
		for node:GrafNode in cls:
			var l := locuses[node]
			var out := l.duplicate()
			SupaGeometry.lock_polyline(out)
			locus_outlines.append(out)
			SupaGeometry.grow_poly(l,1)
			polyx.append(l)
		
		var h = SupaGeometry.merge_polyx(polyx)
		SupaGeometry.grow_poly(h,-1)
		clusters_polyx.append(h)


func _calc_voronoi() -> Dictionary[GrafNode, PackedVector2Array]:
	var locuses: Dictionary[GrafNode, PackedVector2Array]
	var pts: PackedVector2Array
	for node in g.get_nodes():
		pts.append(node.pos)
	
	var voronoi = VoronoiMaster.new()
	voronoi.setup(pts,size)
	
	for i in g.size():
		var locus = voronoi.get_locus(i)
		locuses[g.at(i)] = locus
	return locuses
