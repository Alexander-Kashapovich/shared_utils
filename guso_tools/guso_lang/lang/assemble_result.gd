extends RefCounted
class_name LGusoResult

var _all:Array[Resource]

func add(res:Resource,path:String,nom:String) -> void:
	assert(nom)
	res.resource_path = path + nom + ".tres"
	_all.append(res)

func save(where:String) -> void:
	var dir = DirAccess.open(where)
	
	for next in _all:
		next.resource_path = where.path_join(next.resource_path)
		print(next.resource_path)
		var folder = next.resource_path.get_base_dir()
		var err = dir.make_dir_recursive(folder)
		if err:
			push_error("ERR %s" % err)
			return
	
	for next in _all:
		ResourceSaver.save(next)
