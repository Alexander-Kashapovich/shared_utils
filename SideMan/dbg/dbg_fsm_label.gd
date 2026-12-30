extends Label

@export var who:FSM
func _ready() -> void:
	setup(who)

func setup(fsm:FSM) -> void:
	who = fsm
	if who:
		who.transited.connect(_a)
	
func _a(s:String) -> void:
	text = s
