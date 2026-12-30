@tool
extends Node
class_name GusiSeq
## Mutable, IO

@export var _target_intens:Curve
@export_range(1e-2,2,1e-2) var temperature:float = 0.5
@export var intencity_f:float = 1.0

@export var unique_pity_penalty:float = 2.0
@export var random_pity_peanlty = 1.0
@export var pity_cap:float = 0.5
@export var pity_k:float = 0.5
@export var max_random_k:int = 32

var mandatory:GusiSeqChain
var pool:Array[GusiSeqChain]

var skips:Dictionary[String,float]

var rng:RandomNumberGenerator
var ctx:GusiSeqCtx
var _m_total:int = -1
var _r_total:int = 0

################# PUBLIC
func start(seed:int,template:GusiSeqTemplate) -> void:
	rng = RandomNumberGenerator.new()
	
	mandatory = template.mandatory.duplicate_deep()
	_m_total = mandatory.left()
	pool.clear()
	pool.append_array(template.unique.duplicate_deep())
	pool.append_array(template.random.duplicate_deep())
	
	rng.seed = seed
	ctx = GusiSeqCtx.new()
	skips.clear()
	_r_total = 0
	
func insert(c:GusiSeqChain) -> void:
	pool.append(c)

func next() -> GusiSeqContainer:
	if mandatory.is_finish():return null
	return _get_next_step().best

################ PRIVATE
func _get_next_step() -> GusiSeqStep:
	var s := GusiSeqStep.new()
	s.step = ctx.step
	s.intens = ctx.intens
	s.target_intens = get_target_intens(mandatory.left())
	s.mandatory = mandatory.duplicate()
	s.pool = pool.duplicate()
	s.evals = ctx.evaluators.keys()
	s.filters = ctx.filters.keys()
	s.skips = skips.duplicate()
	
	var parentale:Dictionary[GusiSeqContainer,GusiSeqChain]
	var typentale:Dictionary[GusiSeqContainer,int]
	
	var m = mandatory.front()
	parentale[m] = mandatory
	
	s.candidates = [m]
	s.passed = [m] if _in_reqs(m) else []
	
	var cands:Array[GusiSeqContainer]
	for chain in pool:
		var c = chain.front()
		cands.append(c)
		parentale[c] = chain
	
	var passed := cands.filter(_in_reqs)
	
	s.candidates.append_array(cands)
	s.passed.append_array(passed)
	
	assert(s.passed)
	
	#base eval
	for cand:GusiSeqContainer in s.passed:
		s.v_weights[cand] = _base_eval(cand,s.target_intens)
		var w = Utils.packed_sum(s.v_weights[cand])
		s.weights[cand] = w
			
	#t normalize
	s.tweights = MathUtils.heat_weights(s.weights,temperature)
	
	#post eval
	s.path_percent = float(_r_total) / max_random_k
	var cands_count:int = s.passed.size()
	for cand:GusiSeqContainer in s.passed:
		if cand == mandatory.front():
			s.fweights[cand] = s.tweights[cand]
			continue
		var w = s.tweights[cand] / cands_count
		var path_p = clampf(s.path_percent,0.0,1.0)
		w *= 1.0 - pow(path_p,12.0)
		s.fweights[cand] = w
	
	#random pick
	s.best = MathUtils.roulette(s.fweights,rng.randf())
	
	assert(s.best,UtilsStr.str_dict_f(s.fweights))
	
	_commit(s,parentale[s.best])
	return s

func _in_reqs(x: GusiSeqContainer) -> bool:
	return (_in_own_reqs(x) and 
	ctx.get_filters().all(func(f): return f.respond(x))
	)

func _in_own_reqs(x: GusiSeqContainer) -> bool:
	return x.reqs.all(func(r): return r.respond(ctx))

func _base_eval(cand:GusiSeqContainer,target_intens:float) -> PackedFloat64Array:
	var w:float = cand.freq_rate
	var ctx_w:float = ctx.evaluate(cand)
	
	var pity_w:float = pity_cap * tanh(pity_k * skips.get(cand.nom, 0.0))
	
	var intense_d:float = target_intens - ctx.get_next_intens(cand.intencity)
	var over:bool = intense_d > 0
	var intens_p:float = (1.0 if over else 0.25) * intense_d * intencity_f
	
	return [w,ctx_w,pity_w,-intens_p]

func _commit(s:GusiSeqStep,chain:GusiSeqChain) -> void:
	for cand in s.passed:
		if cand != s.best:
			skips[cand.nom] = skips.get(cand.nom, 0) + pity_k
		else:
			skips[cand.nom] = 0
	
	if chain == mandatory:
		s.type = GusiSeqStep.StepType.Mandatory
	elif chain.max_cycles == 1:
		s.type = GusiSeqStep.StepType.Mandatory
	else:
		s.type = GusiSeqStep.StepType.Random
	
	chain.advance()
	if chain.is_finish() and chain != mandatory:
		pool.erase(chain)
		skips.erase(s.best.nom)
		_r_total += 1
	
	ctx.next(s.best.intencity)
	ctx.set_flags(s.best.flags)
	ctx.append_filters(s.best.after_filters)
	ctx.append_evaluators(s.best.after_evaluators)

##Norm [0,1]
func get_target_intens(m:int) -> float:
	return _target_intens.sample(float(_m_total - m) / _m_total)
