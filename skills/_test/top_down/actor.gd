@tool
extends Area2D

@export var hp:UnitProperty
@export var s_handler:DiaSkillsHandler
@export var buffs:DiaBuffHandler

@export var dia_adapter:DiaUnitAdapt
@export var col:Color:
	set(val):
		col = val
		$ColorRect.color = col
		
func _ready() -> void:
	if Engine.is_editor_hint():return
	hp.fill()
	$UnitPropertyLabel.setup(hp)
	buffs.updated.connect((func(x): $BuffLabel.text = "\n".join(x)))
	hp.out.connect(_die)

func _die() -> void:
	dia_adapter.Actor_died()
	hp.fill()

func get_adapter() -> DiaUnitAdapt:
	return dia_adapter
