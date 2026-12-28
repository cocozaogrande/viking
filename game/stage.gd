extends Node3D
const Finish=preload("res://finish.gd")
var actors=[]
var shadows=[]
var trails=[[],[]]
var ribbons=[]
var fires=[]
var mats={}
var particles=[]
var shore
var sky
var sun=DirectionalLight3D.new()
func shape(p,pos,r,h,c,top=1.,n=16):
	var obj=MeshInstance3D.new()
	var mesh=CylinderMesh.new()
	mesh.height=h
	mesh.top_radius=r*top
	mesh.bottom_radius=r
	mesh.radial_segments=n
	mesh.rings=1
	obj.mesh=mesh
	if not c in mats:
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(c)
		if c in ["ffab40","ffe79c"]:
			m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		if c=="110e1d8a":m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mats[c]=m
	obj.material_override=mats[c]
	p.add_child(obj)
	obj.position=pos
	return obj

func build():
	seed(8047)
	var world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky=ShaderMaterial.new()
	sky.shader=Shader.new()
	sky.shader.code="""
shader_type sky;
uniform sampler2D fjord : source_color, repeat_enable, filter_linear_mipmap;
void sky(){
 vec2 uv=vec2(atan(EYEDIR.x,-EYEDIR.z)/6.2831853+.5, .685-asin(EYEDIR.y)*.96);
 vec3 c=texture(fjord,vec2(uv.x,clamp(uv.y,.001,.998))).rgb;
 COLOR=mix(c,vec3(.047,.11,.143),smoothstep(.91,1.09,uv.y));
}
"""
	sky.set_shader_parameter("fjord",preload("res://sky.png"))
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a6b5d8")
	env.ambient_light_energy=.72
	world.environment=env
	add_child(world)
	sun.rotation_degrees=Vector3(-42,-142,0)
	sun.light_color=Color("ffce95")
	sun.light_energy=1.27
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=26
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)
	shore=preload("res://shore.gd").new(self)
	var ground=shore.ground()
	var shader=ShaderMaterial.new()
	Finish.apply(shader,preload("res://ground.gdshader"),["soil","soil_ar","soil_nh","grit","grit_ar","grit_nh"])
	shader.set_shader_parameter("drain",shore.DRAIN)
	shader.set_shader_parameter("flow",shore.FLOW)
	shader.set_shader_parameter("field",shore.NOISE)
	shader.set_shader_parameter("eddies",shore.GUST)
	shore.surfaces.append(shader)
	ground.material_override=shader
	var oak=ShaderMaterial.new()
	Finish.wood(oak,0)
	shore.surfaces.append(oak)
	for c in ["36343f","483026","896047","372331","1e1b23"]:
		var mat=ShaderMaterial.new()
		Finish.wood(mat,2 if c in ["896047","1e1b23"] else 1)
		mats[c]=mat
		shore.surfaces.append(mat)
	for spot in [Vector3(-4.8,.68,1.3),Vector3(4.8,.68,1.3),Vector3(0,.86,-5.9),Vector3(0,.52,6)]:
		shape(self,Vector3(spot.x,spot.y*.5,spot.z),1.76,spot.y,"36343f",.91,12)
		for k in 3:
			var radius=1.64+k*.049
			shape(self,spot-Vector3.UP*(.088+k*spot.y*.366),radius,.042,"896047",1.,12)
		for k in 18:
			var angle=TAU*k/18.
			var pillar=shape(self,spot+Vector3(1.638*cos(angle),-spot.y*.535,1.638*sin(angle)),.092,spot.y*.967,"483026",1.02,8)
			pillar.rotation.y=-angle
		for j in range(-7,8):
			var plank=MeshInstance3D.new()
			var mesh=BoxMesh.new()
			mesh.size=Vector3(.192,.07,2.*sqrt(2.56-.04*j*j))
			plank.mesh=mesh
			plank.material_override=oak
			add_child(plank)
			plank.position=spot+Vector3(j*.2,-.034,0)
	shore.scatter()
	var gneiss=ShaderMaterial.new()
	Finish.apply(gneiss,preload("res://rock.gdshader"),["gneiss","gneiss_nh","gneiss_ar"])
	shore.stone_node.material_override=gneiss
	shore.surfaces.append(gneiss)
	for j in 10:
		var a=j*TAU/10+randf_range(-.067,.067)
		var p=Vector3(sin(a),0,cos(a))*8.87
		p.y=shore.height(p)
		shore.fire_nodes.append(p)
		shape(self,p,.079,1.82,"372331")
		shape(self,p+Vector3.UP*.849,.125,.34,"1e1b23",1.7)
		for k in 6:
			var flame=shape(self,p+Vector3(randf_range(-.112,.112),1.18,randf_range(-.099,.099)),.088,.49,"ffab40" if k%2 else "ffe79c",0.,6)
			fires.append(flame)
	for i in 2:
		var actor=preload("res://warrior.gd").new()
		add_child(actor)
		actor.build(i)
		shore.surfaces.append_array([actor.material,actor.skin_material])
		actors.append(actor)
		shadows.append(shape(self,Vector3.ZERO,.467,.003,"110e1d8a",1.,24))
		var ribbon=MeshInstance3D.new()
		ribbon.mesh=ImmediateMesh.new()
		add_child(ribbon)
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo=true
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		ribbon.material_override=mat
		ribbons.append(ribbon)
	for i in 18:
		var spark=shape(self,Vector3.ZERO,.015,.19,"ffe79c" if i%2 else "ffab40",0.,4)
		spark.visible=false
		particles.append(spark)

func pose(i,pos,target,state,frame,time,air,chain):
	var actor=actors[i]
	actor.animate(pos,target,state,frame,time,air,chain)
	shadows[i].position=Vector3(pos.x,.012 if air else pos.y+.012,pos.z)
	var history=trails[i]
	var ribbon=ribbons[i].mesh
	ribbon.clear_surfaces()
	var start=38 if state==8 else [[8,18],[17,29]][i][0 if state==1 else 1]
	if state in [1,2,8] and frame>=start-4 and frame<start+7:
		history.append([actor.weapon.global_position,actor.tip.global_position])
		if history.size()>5:history.pop_front()
		if history.size()>=2:
			ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for j in history.size():
				var color=Color("ff9557" if i else "93eeff")
				color.a=.7*j/history.size()
				ribbon.surface_set_color(color)
				ribbon.surface_add_vertex(history[j][1])
				color.a=0
				ribbon.surface_set_color(color)
				ribbon.surface_add_vertex(history[j][0].lerp(history[j][1],.37))
			ribbon.surface_end()
	else:history.clear()
	if not i:
		for k in fires.size():
			fires[k].scale.y=.91+.37*sin(time*.31+k*35)
			fires[k].rotation.z=.3*cos(time*.14+k)
