@tool
extends GusiReq
class_name GusiReqStep

@export var _step:int = 0

func respond(ctx:GusiSeqCtx) -> bool:
	return ctx.step >= _step

func _to_string() -> String:
	return "Step >= %s" % _step
