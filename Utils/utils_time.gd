extends Node
class_name UtilsTime

const  months:PackedStringArray = [
	"NULL",
	"Jan","Feb",
	"Mars","Apr","May",
	"Jun","Jul","Aug",
	"Sept","Oct","Nov",
	"Dec"
]
static func tg_time_to_unix(dt:String) -> int:
	var p = dt.split(" ")
	var d = p[0].split(".")
	var datetime = "%s-%s-%sT%s:00" % [d[2], d[1], d[0], p[1]]
	return Time.get_unix_time_from_datetime_string(datetime)

static func unix_to_human_d(u:int) -> String:
	var d = Time.get_date_dict_from_unix_time(u)
	return "%d %s %s" % [d.day,months[d.month],d.year]
