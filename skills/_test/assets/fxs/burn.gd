extends EffectFxScene
class_name BurnEffectFX

@export var time:float = 2.0

func start(ctx:DiaExecCtx) -> void:
	var p:GPUParticles2D = $GPUParticles2D
	p.restart()
	var tw = create_tween()
	tw.tween_method(func(t:float)-> void:p.amount_ratio = t,1.0,0.0,time)
	tw.tween_callback(finish_and_die)

func finish_and_die() -> void:
	var p:GPUParticles2D = $GPUParticles2D
	p.one_shot = 1
	await  p.finished
	queue_free()
