extends Node
class_name FSM
## Common FSM, equal states. Transition from state.

var states:Dictionary[int,State]
var _state:State

var _log:String

var _locker:Timer
# == 0 - not locked
# > 0 - was locked
var interrupt_threshold:int = 0

signal transited(info:String)
signal performed(i:int)

func _ready() -> void:
	set_physics_process(0)

func init(init_state:int) -> void:
	_locker = Timer.new()
	_locker.timeout.connect(_timeout_unlock)
	_locker.one_shot = 1 
	add_child(_locker)

	for st:State in states.values():
		connect_state(st)

	_state = states[init_state]
	_state.enter()
	
	set_physics_process(1)

func connect_state(st:State) -> void:
	st.request_transition.connect(transition_to)
	st.request_transition_custom.connect(transition_custom)
	st.performed.connect(performed.emit)
	st.fsm_init()

func transition_to(new_state_id:int,interrupt:int) -> void:
	transition_custom(states[new_state_id],interrupt)
	
func transition_custom(new_state:State,interrupt:int) -> void:
	var s:String = "TRY %s -> %s\n" % [_state.nom(),new_state.nom()]
	s += "   [%s] v [%s]\n" % [interrupt_threshold,interrupt]
	
	if interrupt >= interrupt_threshold:
		if is_locked():
			_force_unlock()
			s += "   UNLOCK\n"
		else:
			s += "   WAS FREE\n"
		_log += s
	else:
		s += "   FAIL\n"
		_log += s
		return
		
	_state.exit()
	transited.emit(s)
	_state = new_state
	_state.enter()

func _physics_process(delta: float) -> void:
	_state.exec(delta)

##Only from current state
func lock(val:float,callback:Callable,interrupt:int = 1) -> void:
	interrupt_threshold = interrupt
	_locker.timeout.connect(callback,CONNECT_ONE_SHOT)
	assert(_locker.is_inside_tree())
	assert(is_inside_tree())
	_locker.start(val)
	
	_log += "---LOCK for [%s]\n" % interrupt

func is_locked() -> bool:
	return interrupt_threshold > 0

func _force_unlock() -> void:
	interrupt_threshold = 0
	_locker.stop()
	#this timeout and another timeout in state, exactly 2
	assert(_locker.timeout.get_connections().size() == 2)
	_locker.timeout.disconnect(_locker.timeout.get_connections()[1].callable)

func _timeout_unlock() -> void:
	interrupt_threshold = 0
	_log += "---UNLOCK from time\n"
