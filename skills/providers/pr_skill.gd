@tool
extends DiaSkillProvider
class_name DiaProjectileProvider
## Launch projectile and executing after target reached

@export var skill_scene:PackedScene

func start(c:DiaExecCtx) -> void:
	var inst:DiaProjectile = skill_scene.instantiate()
	c.dia_get_target().get_fx_root().add_sibling(inst)
	inst.target_reached.connect(_apply_to_target)
	inst.start(c)
