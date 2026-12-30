@tool
extends Resource
class_name GusiSeqStep
##Data/Verbose only

enum StepType
{
	Random,
	Quest,
	Mandatory
}

## ctx
var step:int
var intens:float
var target_intens:float
var path_percent:float

## aviable
var mandatory:GusiSeqChain
var pool:Array[GusiSeqChain]

#selection ctx
var candidates:Array
var skips:Dictionary
var evals:Array[GusiSeqEvalRule]
var filters:Array[GusiSeqFilterRule]

## select result
var passed:Array
var weights:Dictionary[GusiSeqContainer,float]
#verbose
var v_weights:Dictionary[GusiSeqContainer,PackedFloat64Array]
var tweights:Dictionary[GusiSeqContainer,float]
var fweights:Dictionary[GusiSeqContainer,float]

##result
var best:GusiSeqContainer
var type:StepType

func is_finish() -> bool:
	return best == null

func to_lines() -> PackedStringArray:
	var out:PackedStringArray
	out.append("-> %s :%s" % [best,"|".join(best.flags)])
	out.append("== step %d ==" % step)
	out.append("--inten %.1f -- " % (intens * 100))
	out.append("--target %.1f -- " % (target_intens * 100))
	out.append("--path_percent %.1f%% -- " % (path_percent * 100))
	out.append("========================")
	out.append("F:\n"+"\n".join(filters))
	out.append("E:\n"+"\n".join(evals))
	out.append("========================")
	out.append("SKIPS\n" + UtilsStr.str_dict(skips, "-"))
	out.append("VWEIGHTS\n" + UtilsStr.str_dict_packed_f(v_weights, "."))
	out.append("WEIGHTS\n" + UtilsStr.str_dict_f(weights, "."))
	out.append("TWEIGHTS\n" + UtilsStr.str_dict_f(tweights, "."))
	out.append("FWEIGHTS\n" + UtilsStr.str_dict_f(fweights, "."))
	return out

func _section(title:String, items:Array) -> String:
	if items.is_empty():
		return "%s: (empty)" % title
	return "%s:\n  %s" % [title, "\n  ".join(items.map(str))]
