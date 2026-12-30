@tool
extends Control
class_name GusoEventHandler
##Main and GUI

#UI
@export var _vis_block:GusoVisualBlock
@export var _text_block:GusoTextBlock
@export var _ans_block:GusoAnswerBlock

@export var _fallback_pic:Texture2D
@export var _gui_ctx:Dictionary[String,GusoGUINode]
#State
var _current_page:GusoPage

##only local ctx
var _bb:GusoBB

#control flow transit
signal event_end

func _ready() -> void:
	_ans_block.chosen.connect(_choose_from_labels)
	#assert(!visible or _current_page)

func _setup_new_page(new_page:GusoPage) -> void:
	_current_page = new_page
	_bb.merge(_current_page.bb_update)
	
	_current_page.setup(_bb)
	_vis_block.set_pic(_bb.main_pic)
	_text_block.setup(_current_page.get_main_text())
	_ans_block.set_new_answers(_current_page.get_answers(_bb))

func _choose_from_labels(choosen_answer:GusoAnswer) -> void:
	var res = await _execute_action(choosen_answer.action)
	_resolve_next(choosen_answer,res)

func _execute_action(action:GusoAction) -> int:
	var res:int = 0
	if action:
		#first off
		visible = 0
		#then exec
		action.setup(_bb)
		res = await action.execute()
		visible = 1
	return res

func _resolve_next(ans:GusoAnswer,res:int) -> void:
	var next_page:GusoPage = ans.get_result(res)
	if next_page:_setup_new_page(next_page)
	else:_exit()

#Global must be mutable, not copy
func enter(event:GusoEvent,_global_ctx:Variant = null) -> void:
	assert(event)
	_bb = GusoBB.new()
	_bb.set_or_add("main_pic",_fallback_pic)
	_bb.set_or_add("frame_root",get_parent())
	_bb.set_or_add("global",_global_ctx)
	_bb.set_or_add("gui",_gui_ctx)
	
	for node in _gui_ctx.values():
		node.reset()
	
	set_process_input(1)
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = 1
	
	if event.pre_action:
		if event.pre_action_ctx:
			_bb.merge(event.pre_actiob_ctx)
		var res = await _execute_action(event.pre_action)
		_setup_new_page(event.start_pages[res])
	else:
		_setup_new_page(event.start_page)
	
func _exit() -> void:
	set_process_input(0)
	process_mode = Node.PROCESS_MODE_DISABLED
	_bb.clear()
	_vis_block.set_pic(null)
	visible = 0
	event_end.emit()
