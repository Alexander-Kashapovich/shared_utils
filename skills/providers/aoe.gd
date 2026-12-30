extends DiaSkillProvider
class_name DiaAOEProvider
## Physic provider. Collect targets in area

@export var radius:float = 25
@export var max_units:int = 100
@export var place_effects:Array[DiaSkillEffect]

func _apply_to_target(ctx:DiaExecCtx) -> void:
	for t:DiaUnitAdapt in get_targets_aoe_circle(ctx).slice(0,max_units):
		var new_ctx := ctx.with_target(t)
		for e:DiaSkillEffect in target_effects:
			e.execute(new_ctx)
		_next(new_ctx)

	#land's burn, spawn, etc
	for e:DiaSkillEffect in place_effects:
		e.execute(ctx)
		
func get_targets_aoe_circle(ctx:DiaExecCtx) -> Array[DiaUnitAdapt]:
	var q := PhysicsShapeQueryParameters2D.new()
	q.collide_with_areas = 1
	q.collide_with_bodies = 0
	q.transform = Transform2D(0,ctx.get_start_aim())
	
	var c = CircleShape2D.new()
	c.radius = radius
	q.shape = c
	
	var res:Array[DiaUnitAdapt]
	var bds = ctx.target.get_fx_root().get_world_2d().direct_space_state.intersect_shape(q)
	for b in bds:
		if b.collider is DiaAOECollider:
			res.append(b.collider.get_adapter())
		
	return res
