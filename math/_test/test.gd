@tool
extends Node2D
class_name DBGMathFunc


@export var fnc:MathFunc
@export_tool_button("go") var __asdasfasf = go

func go() -> void:
	for i in 10:
		var res := fnc.at(i)
		print(res)
