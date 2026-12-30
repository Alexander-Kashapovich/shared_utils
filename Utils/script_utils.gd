extends Node
class_name ScriptUtils

static var _clss:Dictionary[StringName,String]

## presupposed that it is all inheritance tree
static func get_scripts(pref:String,suff:String) -> Array[GDScript]:
	var res:Array[GDScript]
	var clss = ProjectSettings.get_global_class_list()
	for cls:Dictionary in clss:
		var nom:String = cls.class
		if (nom.length() > pref.length() + suff.length() and
			nom.left(pref.length()) == pref and
		 	nom.right(suff.length()) == suff
			):
			res.append(load(cls.path) as GDScript)
	return res

## presupposed that it is all inheritance tree
static func get_names(pref:String,suff:String) -> PackedStringArray:
	var res:PackedStringArray
	var clss = ProjectSettings.get_global_class_list()
	
	var pl = pref.length()
	var sl = suff.length()
	
	for cls:Dictionary in clss:
		var nom:String = cls.class
		if (nom.length() > pl + sl and
			nom.left(pl) == pref and
		 	nom.right(sl) == suff
			):
			res.append(nom)
	return res

static func cls_db_setup() -> void:
	var clss = ProjectSettings.get_global_class_list()
	for cls in clss:
		_clss[cls.class] = cls.path

static func cls_db_exit() -> void:
	_clss.clear()

static func create(nom:String) -> Object:
	return (load(_clss[nom]) as GDScript).new()

static func is_able_to_create(nom:StringName) -> bool:
	if _clss.is_empty():return 0
	return _clss.has(nom)

static func get_arg_name_list(obj:Object) -> PackedStringArray:
	var res:PackedStringArray
	for prop in obj.get_property_list():
		res.append(prop.name)
	return res

static func get_scene_scipt(scene:PackedScene) -> GDScript:
	var state = scene.get_state()
	for i in state.get_node_property_count(0):
		var n = state.get_node_property_name(0,i)
		if n == &"script":
			return state.get_node_property_value(0,i)
	return null

static func call_static_from_packed(scene:PackedScene,nom:StringName) -> Variant:
	var script := get_scene_scipt(scene)
	#script.has_method() not works with static
	return script.call(nom)

static func is_standalone(who:Node) -> bool:
	return who.get_tree().current_scene == who
