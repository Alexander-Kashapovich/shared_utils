extends Timer
class_name DiaBuffHandler
## Manage [BuffSkill]'s of owner

var _alive:bool = 1

var _buffs:Array[DiaBuffProcessor]

signal updated(vals:Dictionary[String,String])

func _ready() -> void:
	timeout.connect(tick)

func append(buff:DiaBuffProcessor) -> void:
	_buffs.append(buff)
	buff.execute()
	_upd()
	#forgeted whai is it for
	if _alive and _buffs.size() == 1:
		start()
	_set_tick()

## When die
func off() -> void:
	_alive = 0
	stop()

func tick() -> void:
	var itodel:PackedInt32Array
	var delta:float = wait_time

	for i in _buffs.size():
		var p = _buffs[i]
		p.tick_time += delta
		p.total_time += delta
		
		if p.tick_time >= p.tick:
			p.execute()
			p.tick_time -= p.tick
			
		if p.total_time >= p.time:
			itodel.append(i)
	

	if not itodel.is_empty():
		itodel.reverse()
		for i in itodel:
			var p = _buffs[i]
			p.execute_on_end()
			_buffs.remove_at(i)
		_set_tick()
	
	if _buffs.is_empty():
		stop()
	_upd()

func _upd() -> void:
	var res:PackedStringArray
	for b in _buffs:
		var nom := str(b)
		var time:String = " %s/%s :: %.2f/%2.f" % [
			b.current_ticks(), b.total_ticks(),
			b.total_time, b.time
			]
		res.append(nom + time)
	updated.emit(res)

func _set_tick() -> void:
	var m:float = INF
	for b in _buffs:
		m = min(b.tick,m)
	stop()
	wait_time = m
	start()
		
