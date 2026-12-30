extends EffectFxScene
class_name ParticleEffectFX

func start(ctx:DiaExecCtx) -> void:
	var p:CPUParticles2D = $CPUParticles2D
	assert(p.one_shot)
	p.finished.connect(queue_free)
	p.restart()
	
