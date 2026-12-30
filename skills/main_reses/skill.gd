@icon("res://assets/dia_icons/spell_icon.svg")
@tool
extends Resource
class_name DiaSkill
##Personal instance for Unit.
## Only Unit may use DiaSpell
## Stateless

##For DBG
@export var nom:String = "FORGET SPELL NOM"

@export var sound:AudioStream

## Const
@export var cd:float = 1.0
@export var cast_range:float = 50.0

@export var _provider:DiaSkillProvider

## Continue precast when target die or not
@export var is_blind:bool = 0

## From brain.
func execute(ctx:DiaExecCtx) -> void:
	_provider.start(ctx)
	
func range_sq() -> float: 
	return cast_range * cast_range
