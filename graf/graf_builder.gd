@tool
extends Node2D
class_name GrafBuilder

@export var data:GrafBuilderData

func build() -> Graf:
	assert(data,"NO GRAF DATA")
	var pts := data.sampler.build()
	for ppsor in data.pts_ppsors:ppsor.use(pts)
	var graf := data.creator.create(pts)
	for ppsor in data.graf_ppsors:ppsor.use(graf)
	return graf
