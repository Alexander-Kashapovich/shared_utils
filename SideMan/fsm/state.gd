@abstract
extends Resource
class_name State

#notify in fsm
signal request_transition(new_state:int, priority:int)
signal request_transition_custom(new_state:State,priority:int)

#notify external
signal performed(i:int)

#for fsm dispatcher
@abstract
func get_id() -> int
func fsm_init() -> void: pass

func enter() -> void:pass
func enter_update() -> void: pass
func exit() -> void:pass
func exit_update() -> void:pass
func exec(_delta:float) -> void: pass

func nom() -> String:
	return get_script().get_global_name()

func _request_transition(to:int,interrupt:int = 1) -> void:
	request_transition.emit(to,interrupt)

func _performed(i:int) -> void:
	performed.emit(i)
