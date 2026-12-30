@tool
extends Node2D
class_name DBGGrafBuilder

@export_tool_button("clear c") var __asdaf = func():hc.hashes.clear()

@export_tool_button("go") var __asdf = build
@export var is_pts_process_only:bool = 0
@export var is_pts_processors_active:bool = 1
@export var is_graf_processors_active:bool = 1

@export var data:GrafBuilderData

var sampled_pts:PackedVector2Array
var pts:PackedVector2Array

var created_graf:Graf
var graf:Graf

var hc:StepHashCache = StepHashCache.new()

func build() -> void:
	print("\n -==Graf==--")
	
	##every step required external state
	hc.start()
	
	if not hc.is_step_valide(data.sampler):
		sampled_pts = data.sampler.build()
		
		print("SAMPLED by %s:%d" % [
			data.sampler.get_script().get_global_name(),
			sampled_pts.size()])
	
	
	if (
		not hc.is_step_valide([is_pts_processors_active,sampled_pts,data.pts_ppsors]) and
		is_pts_processors_active
		):
		pts = sampled_pts.duplicate()
		for ppsor in data.pts_ppsors:
				ppsor.use(pts)
				
				print("%s:%s" % [
					ppsor.get_script().get_global_name(),
				pts.size()]
				)
	
	if not is_pts_processors_active:
		pts = sampled_pts.duplicate()
		
	if is_pts_process_only: 
		$PtsDrawer.visible = 1
		$GrafDrawer.visible = 0
		$PtsDrawer.draw(pts)
		return
	
	if not hc.is_step_valide([data.creator,pts]):
		created_graf = data.creator.create(pts)
		
		print("CREATED by %s : %s" % [
			data.creator.get_script().get_global_name(),created_graf]
			)
		
	created_graf.validate()
	
	if (not hc.is_step_valide([created_graf,is_graf_processors_active,data.graf_ppsors]) and
		is_graf_processors_active
		):
		graf = created_graf.duplicate(1)
		for ppsor in data.graf_ppsors:
				ppsor.use(graf)
				print("%s:%s" % [
					ppsor.get_script().get_global_name(),
					graf]
					)
				graf.validate()
	
	if not is_graf_processors_active:
		graf = created_graf.duplicate(1)
		
	$PtsDrawer.visible = 0
	$GrafDrawer.visible = 1
	$GrafDrawer.draw(graf,data.size)
