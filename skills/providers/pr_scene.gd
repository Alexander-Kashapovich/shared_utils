@abstract
extends Node2D
class_name DiaProjectile

var ctx:DiaExecCtx

signal target_reached(c:DiaExecCtx)

@abstract
func start(c:DiaExecCtx) -> void

@abstract
func finish() -> void
