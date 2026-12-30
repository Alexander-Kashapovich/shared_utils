@abstract
extends State
class_name DefaultPlayerState

enum
{
	IDLE,
	MOVE,
	JUMP,
	FALL,
	DIE
}

var unit:CharacterBody2D
var ctx:FSMCtx
