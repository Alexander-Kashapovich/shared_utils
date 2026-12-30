extends EffectFxScene
class_name ParticleEffectFX

func start(data:float,ctx:DiaExecCtx) -> void:
	var p:CPUParticles2D = $CPUParticles2D
	if data != 0:
		p.lifetime = data
	assert(p.one_shot)
	p.finished.connect(queue_free)
	p.restart()
	
