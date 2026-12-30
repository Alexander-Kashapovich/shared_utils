@tool
extends Resource
class_name GusiSeqChain

enum Mode
{
	Seq,
	Cycle,
	Random
}
## Main content
@export var nom:String = "FORGOT_CHAIN"
@export var _conts:Array[GusiSeqContainer]
@export var mode:Mode = Mode.Random
@export var max_cycles:int = 1

var _id:int = 0
var _cycles:int = 0

func front() -> GusiSeqContainer:
	return _conts[_id]

func left() -> int:
	return _conts.size() - _id

func is_finish() -> bool:
	return _id == _conts.size()

func advance() -> void:
	match mode:
		Mode.Seq:
			_id += 1
		Mode.Cycle:
			_id += 1
			if is_finish():
				_cycles += 1
				if _cycles != max_cycles:
					_id = 0

func _to_string() -> String:
	return nom
