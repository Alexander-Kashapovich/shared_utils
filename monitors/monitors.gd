@tool
extends PanelContainer
class_name MoniMonitors

func _process(_delta: float) -> void:
	$"1/VBoxContainer2/FPS".text = str(Performance.get_monitor(Performance.TIME_FPS)).pad_decimals(5)
	$"1/VBoxContainer2/DRAW".text = str(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	$"1/VBoxContainer2/MEM".text = str(Performance.get_monitor(Performance.MEMORY_STATIC)/(1024*1024)).pad_decimals(2)
	$"1/VBoxContainer2/OBJS".text = str(Performance.get_monitor(Performance.OBJECT_COUNT))
	$"1/VBoxContainer2/PROC".text = str(Performance.get_monitor(Performance.TIME_PROCESS)*1000).pad_decimals(4)
	$"1/VBoxContainer2/PHYS".text = str(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000).pad_decimals(4)
	$"1/VBoxContainer2/NAV".text = str(Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS)*1000).pad_decimals(4)
