extends RefCounted
static func apply(mat,shader,names):
	mat.shader=shader
	for n in names:
		mat.set_shader_parameter(n,load("res://surfaces/"+n+".webp"))

static func wood(mat,kind):
	apply(mat,preload("res://wood.gdshader"),["oak","oak_ar","oak_nh"])
	mat.set_shader_parameter("kind",kind)
