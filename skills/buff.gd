@tool
extends Resource
class_name DiaBuffProcessor

## Executed after total time passed. Called from [BuffHandler].
## Cancelling the increasing for example
@export var end_skill:DiaSkillProvider

@export var buff:DiaSkillProvider
@export var tick:float = 1.0
@export var time:float = 2.0

var tick_time:float = 0
var total_time:float = 0
	
var ctx:DiaExecCtx

func execute() -> void:
	buff.start(ctx)

func base_evaluate() -> float:
	return buff.base_evaluate() * (1 + total_ticks())

func execute_on_end() -> void:
	if end_skill:end_skill.execute(ctx)

func total_ticks() -> int:
	return time/tick + 1

func current_ticks() -> int:
	return 1 + (total_time / time) * total_ticks()

func _to_string() -> String:
	return "Buff: " + str(buff) + (" -> " + str(end_skill) if end_skill else "")
