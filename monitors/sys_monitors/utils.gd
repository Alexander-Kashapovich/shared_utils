extends Node
class_name MoniUtils

const sensors_syscall:String = "sensors"
const mem_syscall:String = "free"
const notify_syscall:String = "notify-send"

static func get_av_temperature() -> float:
	var output: Array = []
	var exit_code := OS.execute(sensors_syscall, [], output, true)

	if exit_code != 0 or output.is_empty():
		return -273

	var re := RegEx.new()
	##Ubuntu sensors
	re.compile("(?m)^Core\\s+\\d+:\\s*\\+?(-?\\d+(?:\\.\\d+)?)")

	var matches := re.search_all(str(output[0]))
	if matches.is_empty():
		return -273

	var total := 0.0
	for m in matches:
		total += m.get_string(1).to_float()

	return total / matches.size()


##Bytes
static func get_free_mem() -> Dictionary:
	var output: Array = []
	var exit_code := OS.execute(mem_syscall, ["-b"], output, true)

	if exit_code != 0 or output.is_empty():
		return {}
	var values := str(output[0]).split("\n")[1].split(" ", false)

	var total := values[1].to_int()
	var used := values[2].to_int()
	var free := values[3].to_int()
	var available := values[6].to_int()

	return {
		"total": total,
		"used": used,
		"free": free,
		"available": available,
		"percentage": (1.0 - float(available) / total)
	}

static func notify(nom:String,s:String) -> void:
	var exit_code := OS.execute(notify_syscall, ["-e",nom,s], [], true)
	if exit_code != 0:
		push_warning("notify broken")

static func notify_crit(nom:String,s:String) -> void:
	var exit_code := OS.execute(notify_syscall, ["-u","critical","-e",nom,s], [], true)
	if exit_code != 0:
		push_warning("notify broken",exit_code)
	
	
