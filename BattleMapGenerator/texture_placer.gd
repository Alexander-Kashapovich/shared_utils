@tool
extends Node2D
class_name MapTexturePlacer

##real size
@export var tex_size:float = 256

@export var h_grad:GradientTexture2D
@export var tex_map:TextureMap

var step:float

class TData:
	var t:Texture2D
	var pos:Vector2
	var color:Color

var tex_data:Array[TData]

func place_textures_and_draw(points:PackedVector3Array,_step:int) -> void:
	tex_data.clear()
	step = _step

	for p in points:
		var data = TData.new()
		data.t = tex_map.get_texture(p.z)
		data.pos = Vector2(p.x,p.y)
		data.color = get_color(p.z)
		tex_data.append(data)
	queue_redraw()

##height [0,1]
func get_color(h:float) -> Color:
	return h_grad.gradient.sample(h)

func _draw() -> void:
	var scaler:Vector2 = Vector2.ONE * step*2/tex_size
	for p:TData in tex_data:
		var rotor = randfn(0,PI)
		var mx = Transform2D(0,Vector2.ZERO)
		mx = mx.translated(Vector2.ONE * -tex_size/2)
		mx = mx.rotated(rotor)
		mx = mx.translated(Vector2.ONE * tex_size/2)
		mx = mx.scaled(scaler)
		
		mx = mx.translated(p.pos - Vector2(step/2,step/2))
		
		draw_set_transform_matrix(mx)
		draw_texture(p.t,Vector2.ZERO,p.color)

func reset() -> void:
	tex_data = []
	queue_redraw()
