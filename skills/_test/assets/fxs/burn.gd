extends EffectFxScene
class_name BurnEffectFX

@export var time:float = 2.0

var _acc:float = 0
func _ready() -> void:
	set_process(0)

func start(data:float,ctx:DiaExecCtx) -> void:
	var p:GPUParticles2D = $GPUParticles2D
	if data != 0:
		p.lifetime = data
	p.restart()
	set_process(1)

func finish_and_die() -> void:
	var p:GPUParticles2D = $GPUParticles2D
	p.one_shot = 1
	await  p.finished
	queue_free()

func _process(delta: float) -> void:
	_acc += delta
	if _acc > time:
		finish_and_die()
		
	$GPUParticles2D.amount_ratio = _acc/time
