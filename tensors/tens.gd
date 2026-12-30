@tool
extends Resource
class_name Tensor3f
##Cube

@export var nom:String = "FORGOT"

@export var sz:Vector3i
@export var data:PackedFloat64Array

@export_group("Gen")
@export_tool_button("to_latin") var _asdasd = latin
@export_tool_button("to_latinr") var _asdasds = latin_r
@export_tool_button("resize") var _assddasds = func():setup_from(self)
@export_group("")

@export_group("CSV")
@export_multiline var csv:String = ""
@export_tool_button("parse_csv") var _assdddasds = setup_from_csv
@export_group("")

signal modified()


func setup(x:int,y:int,z:int) -> void:
	sz = Vector3i(x,y,z)
	data.resize(x*y*z)
	modified.emit()

func setup_from(t:Tensor3f) -> void:
	setup(t.sz.x,t.sz.y,t.sz.z)

func setup_from_csv() -> void:
	var tmp:PackedStringArray = csv.split('\n')
	var flots:PackedFloat64Array
	for s in tmp:
		var numbas:PackedStringArray = s.split('\t')
		for num in numbas:
			flots.append(num.replace(",",".").to_float())
	assert(flots.size() == data.size())
	data = flots
	modified.emit()

#region  GET
func at(i:int,j:int,k:int) -> float:
	return data[_ijk(i,j,k)]

func at_idx(idx:PackedInt32Array) -> float:
	return at(idx[0],idx[1],idx[2])

func at_ij_k_matrix(ij:int,k:int) -> float:
	return data[_ij_k(ij,k)]
#endregion
#region SET
func sot(i:int,j:int,k:int,f:float) -> void:
	data[_ijk(i,j,k)] = f
	modified.emit()

func sot_ij_k_matrix(ij:int,k:int,f:float) -> void:
	data[_ij_k(ij,k)] = f
	modified.emit()
#endregion

#region IDX
func _ijk(i:int,j:int,k:int) -> int:
	return i * sz.x * sz.y + j * sz.y + k

func _ij_k(ij:int,k:int) -> int:
	return _ijk(ij / sz.x,ij % sz.x,k)
#endregion

#region const
func average() -> float:
	var acc:float = 0
	for i in data:
		acc += i
	return acc/data.size()
	
func slice_sum_k(k:int) -> float:
	var acc:float = 0
	for i in sz.x:
		for j in sz.y:
			acc += at(i,j,k)
	return acc

func slice_k(k:int) -> PackedFloat32Array:
	var res:PackedFloat32Array
	res.resize(16)
	for i in sz.x:
		for j in sz.y:
			res[i * 4 + j] = at(i,j,k)
	return res
#endregion

#region MUT
func add(rhs:Tensor3f) -> void:
	for i in data.size():
		data[i] = data[i] + rhs.data[i]
	modified.emit()

func copy(rhs:Tensor3f) -> void:
	data = rhs.data.duplicate()
	modified.emit()

func mul_f(f:float) -> void:
	for i in data.size():
		data[i] = data[i] * f
	modified.emit()

func mul_scalar(rhs:Tensor3f) -> void:
	for i in data.size():
		data[i] = data[i] * rhs.data[i]
	modified.emit()
#endregion

func get_copy() -> Tensor3f:
	var res:Tensor3f = duplicate(1)
	res.nom += " COPY "
	return res
	
func get_mul_scalar(rhs:Tensor3f) -> Tensor3f:
	var res = get_copy()
	res.mul_scalar(rhs)
	return res

#region GEN
func latin() -> void:
	var coll:PackedFloat32Array = [1,2,3,4]
	for i in 4:
		for j in 4:
			for k in 4:
				var c = (i - 0) % 4
				var r = (c + (4-j)) % 4
				var val = coll[(r + k + 0) % 4]
				data[_ijk(i,j,k)] = val
	modified.emit()

func latin_r() -> void:
	var coll:PackedFloat32Array = [1,2,3,4]
	for i in 4:
		for j in 4:
			for k in 4:
				var val:float
				if i == j and i== k:
					val = randi_range(100,110)
				else:
					var c = i
					var r = (c + j) % 4
					val = coll[(r + k) % 4]
				data[_ijk(i,j,k)] = val
	modified.emit()
#endregion

func symmetrycal(permut:PackedInt32Array) -> Tensor3f:
	var res:Tensor3f = Tensor3f.new()
	res.setup_from(self)
	res.make_symmetrical_from(self,permut)
	return res

func make_symmetrical_from(from:Tensor3f,permut:PackedInt32Array) -> void:
	for i in sz.x:
		for j in sz.y:
			for k in sz.z:
				var idx:PackedInt32Array = [i,j,k]
				var si = idx[permut[0]]
				var sj = idx[permut[1]]
				var sk = idx[permut[2]]
				sot(i,j,k, from.at(si,sj,sk))

#region UTILS
#only 444 tensor
func _get_property_list() -> Array[Dictionary]:
	var props:Array[Dictionary]
	var k:int = sz.z
	for i in sz.x:
		props.append({
			"name": "---==== L%s ====---" % [i],
			"type": TYPE_NIL,
			"usage" :PROPERTY_USAGE_GROUP
		})
		for j in sz.y:
			props.append({
				"name": "lay_%s%s" % [i,j],
				"type": TYPE_VECTOR4,
				"usage": PROPERTY_USAGE_DEFAULT
			})

	return props

#only 444 tensor
func _get(property: StringName):
	if property.begins_with("lay_"):
		var ij := property.trim_prefix("lay_")
		var i:int = int(ij[0])
		var j:int = int(ij[1])
		return Vector4(
			at(i,j,0),
			at(i,j,1),
			at(i,j,2),
			at(i,j,3),
			)
	return null

#only 444 tensor
func _set(property: StringName, value) -> bool:
	if property.begins_with("lay_"):
		var ij := property.trim_prefix("lay_")
		var i:int = int(ij[0]) 
		var j:int = int(ij[1])
		value = value as Vector4
		data[_ijk(i,j,0)] = value.x
		data[_ijk(i,j,1)] = value.y
		data[_ijk(i,j,2)] = value.z
		data[_ijk(i,j,3)] = value.w
		modified.emit()
		return true
	return false

func _to_string() -> String:
	var result := ""
	
	for i in sz.x:
		var layer_str := ""
		for j in sz.y:
			var row_str := "| "
			for k in sz.z:
				row_str += str(at(i, j, k)) + " "
			row_str += "|"
			layer_str += row_str + "\n"
		result += layer_str + "\n"
	
	return result
#endregion
