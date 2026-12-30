@tool
extends Node
class_name DBGEventDispatcher

@export var event:GusoEvent
@export_tool_button("go") var __asd = dispatch

var dispatched:String
var pad:int = 0
var bb:GusoBB

func dispatch() -> void:
	dispatched = ""
	pad = 0
	bb = GusoBB.new()
	add("=".repeat(10))
	add(event.resource_path.get_file().get_basename())
	add("=".repeat(10))
	
	if event.pre_action:
		add("Pre action")
		pad += 1
		add(str(event.pre_action))
		add(str(event.pre_actiob_ctx))
		pad -= 1
	
	var stack:Array[GusoPage] = [event.start_page]
	while not stack.is_empty():
		_dispath_page(stack.pop_back(),stack)
	
	$RichTextLabel.clear()
	$RichTextLabel.append_text(dispatched)

func _dispath_page(page:GusoPage,stack:Array[GusoPage]) -> void:
	add("-".repeat(5))
	add(page.DBG_get_nom())
	add("-".repeat(5))
	pad += 1
	page.setup(bb)
	add("\"" + page.get_main_text() + "\"")
	add(str(page.bb_update))
	add(":::Answers:::")
	pad += 1
	for ans in page.get_answers(bb):
		_dispatch_answer(ans,stack)
		add("")
	pad -= 1
	pad -= 1

func _dispatch_answer(ans:GusoAnswer,stack:Array[GusoPage]) -> void:
	add("\"" + ans.get_text() + "\"")
	if ans.action:
		add("Action:" + str(ans.action))
	
	pad += 1
	if not ans.get_result(0):
		add("[EXIT]")
	else:
		add("Results:")
		if ans.action:
			var res_names = ans.action.get_results()
			for res in res_names.size():
				var res_name = res_names[res]
				var next_page:GusoPage = ans.get_result(res)
				var ress = "%s: %s" %[res_name, next_page.DBG_get_nom()]
				add(ress)
				stack.append(next_page)
		else:
			var res_name = "Next"
			var next_page:GusoPage = ans.get_result(0)
			var ress = "%s: %s" %[res_name, next_page.DBG_get_nom()]
			add(ress)
			stack.append(next_page)
	pad -= 1
		

func add(s:String) -> void:
	for ss in s.split("\n"):
		dispatched += "%s%s\n" %[" ".repeat(pad * 4),ss]
