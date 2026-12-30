extends PanelContainer
class_name MoniTemperature


func _ready() -> void:
	$Timer.timeout.connect(_upd)
	$Timer.start()
	_upd()

func _upd() -> void:
	$Label.text = "CoreAv: %.2f°C" % MoniUtils.get_av_temperature()
