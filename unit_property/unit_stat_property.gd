extends Resource
class_name UnitStatProperty

@export var _prop:UnitProperty
@export var _max:UnitStat

func init() -> void:
	_max.init()
	_max.modified.connect(_prop.set_max)

func p() -> UnitProperty:return _prop
func s() -> UnitStat:return _max
