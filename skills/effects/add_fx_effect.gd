@tool
extends DiaSkillEffect
class_name AddFXEffect

@export var fx_scene:PackedScene

func execute(c:DiaExecCtx) -> void:
	var fx:EffectFxScene = fx_scene.instantiate()
	c._t.get_fx_root().add_child(fx)
	fx.start(c)
	
func _to_string() -> String:
	return "FX"
