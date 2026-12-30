extends DiaProjectile
class_name DiaLanceProjectile
## Physic projectile. Collect targets in area


@export var speed:float = 1500

@export var time:float = 1.0
var dir:Vector2
var _acc:float = 0

func _ready() -> void:
	set_physics_process(0)
	$Area2D.area_entered.connect(_on_area_entered)

func start(c:DiaExecCtx) -> void:
	ctx = c
	dir = c.get_start_cast().direction_to(c.get_start_aim())
	rotation = dir.angle()
	global_position = c.get_start_cast()
	set_physics_process(1)

func _physics_process(delta: float) -> void:
	_acc += delta
	if _acc > time:
		finish()
		return
	
	global_position += dir * speed * delta

func finish() -> void:
	queue_free()

func _on_area_entered(a:Area2D) -> void:
	if a is DBGDiaCollider:
		target_reached.emit(ctx.with_target(a.get_adapter()))
