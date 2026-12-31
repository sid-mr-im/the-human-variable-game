extends RefCounted
## Projectors use metres. Colour textures are sRGB, other channels are linear.
const SURFACE := preload("res://assets/shaders/surface.gdshader")
const DIR := "res://assets/materials/terrace/"

var paving := _map("large_floor_tiles_02",3.0,Vector3(1.14,1.07,1.0),0.65,0.11)
var concrete := _map("brushed_concrete_03",2.0,Vector3(1.84,2.02,2.31),0.83)
var timber := _map("fine_grained_wood",1.35,Vector3(3.4,2.7,2.15),0.72,0.12)
var soil := _map("dirt",1.85,Vector3(0.48,0.39,0.32),1.0)
var aluminium := _map("Metal001",0.52,Vector3(0.88,0.84,0.78),0.24,0.1,0.88)
var powder := _map("Metal001",0.34,Vector3(0.072,0.081,0.094),0.32,0.02,0.31)


func _map(id: String, metres: float, tint: Vector3, strength: float, gloss := 0.0, metal := 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SURFACE
	var size := "2k" if id=="large_floor_tiles_02" else "1k"
	var suffix := "col" if id=="fine_grained_wood" else "diff"
	var channels := [suffix,"nor_gl","arm"]
	var uniforms := ["base_map","normal_map","packed_map"]
	for i in 3:
		var file := "%s_%s_%s.jpg" % [id,channels[i],size]
		if id=="Metal001":
			file = "Metal001_1K-JPG_%s.jpg" % ["Color","NormalGL","Roughness"][i]
		if ResourceLoader.exists(DIR+file):
			mat.set_shader_parameter(uniforms[i],load(DIR+file))
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("period",metres)
	mat.set_shader_parameter("strength",strength)
	mat.set_shader_parameter("gloss",gloss)
	mat.set_shader_parameter("metal",metal)
	mat.set_shader_parameter("steel",id=="Metal001")
	mat.set_shader_parameter("paving",id=="large_floor_tiles_02")
	return mat
