@tool
extends Node
class_name NavoMng

@export var _plain:NavoPlain

func go() -> void:
	_plain.rebake()
