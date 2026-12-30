extends Resource
class_name SoleGlobalCtx

@export var flags:Dictionary[String,bool]
@export var inventory:Dictionary[String,bool]
#shows in JournalFrame
@export var journal:PackedStringArray

@export_file("*.tscn") var last_location:String
#its Intro when game start
@export var intro_event:GusoEvent
#Shows in tip_frame
@export var current_tip:String

var main:SoleMain

signal flags_modified(s:String)
signal inventory_modified(s:String)
signal journal_updated

func setup(_main:SoleMain) -> void:
	main = _main

func set_flag(k:String,val:bool) -> void:
	_add_to_bool_dict(k,val,flags,flags_modified)

func add_item(s:String) -> void:
	_add_to_bool_dict(s,1,inventory,inventory_modified)

func remove_item(s:String) -> void:
	_add_to_bool_dict(s,0,inventory,inventory_modified)

func append_line_to_journal(s:String) -> void:
	assert(not s.is_empty())
	journal.append(s)
	journal_updated.emit()

func _add_to_bool_dict(
	k:String,val:bool,
	dict:Dictionary[String,bool],smod:Signal) -> void:
	if val:
		if not flags.has(k):
			dict[k] = 1
			smod.emit("%s=%s" %[k,val])
	else:
		if flags.has(k):
			flags.erase(k)
			smod.emit("%s=%s" %[k,val])

func _to_string() -> String:
	var s:String = ""
	s += "__FLAGS__\n"
	s += UtilsStr.str_dict_bool(flags)
	s += "\n"
	s += "__INV__\n"
	s += UtilsStr.str_dict_bool(inventory)
	s += "\n"
	s += "__INTRO_EVENT__\n"
	s += str(intro_event)
	s += "\n"
	s += "__LAST_LOC__\n"
	s += UtilsStr.str_scene_path(last_location)
	return s
