extends Node3D
const Finish=preload("res://finish.gd")
var actors=[]
var shadows=[]
var trails=[[],[]]
var ribbons=[]
var wind=preload("res://wind.gd").new()
var mats={}
var batches={}
func batch(key,node):
	if not batches.has(key):batches[key]=[]
	batches[key].append(node)
func bake():
	for group in batches.values():
		var obj=MultiMeshInstance3D.new()
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=group[0].mesh
		mesh.instance_count=group.size()
		obj.multimesh=mesh
		obj.material_override=group[0].material_override
		add_child(obj)
		for j in group.size():
			mesh.set_instance_transform(j,group[j].transform)
			group[j].free()
	batches.clear()

var particles=[]
var shore
var sky
var env=Environment.new()
var cloudy=false
var grade=ColorRect.new()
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
	if c in ["483026","372331","1e1b23","896047"]:batch([c,r,h,top],obj)
	else:p.add_child(obj)
	obj.position=pos
	return obj

var region=0
var ledges=[]
func build(id=0,style=0):
	region=id
	DuelCore.io(-1-id)
	for j in 4:
		var key=41+j*3
		var height=DuelCore.io(key+2)
		if height>0.:ledges.append(Vector3(DuelCore.io(key),height,DuelCore.io(key+1)))
	seed(8047)
	var world=WorldEnvironment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky=ShaderMaterial.new()
	env.sky.radiance_size=Sky.RADIANCE_SIZE_128
	sky.shader=preload("res://fjord.gdshader")
	sky.set_shader_parameter("field",preload("res://surfaces/noise.png"))
	sky.set_shader_parameter("fjord",preload("res://sky.png"))
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	world.environment=env
	add_child(world)
	overcast("--overcast" in OS.get_cmdline_user_args())
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=24
	sun.shadow_bias=.058
	sun.shadow_normal_bias=.82
	sun.shadow_blur=1.6
	sun.light_angular_distance=.53
	sun.directional_shadow_split_1=.34
	sun.directional_shadow_blend_splits=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
	shore=preload("res://shore.gd").new(self)
	var ground=shore.ground()
	ground.visible=region not in [1,4]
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
	for spot in ledges:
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
			batch(absi(j),plank)
			plank.position=spot+Vector3(j*.2,-.034,0)
	shore.scatter()
	var gneiss=ShaderMaterial.new()
	Finish.apply(gneiss,preload("res://rock.gdshader"),["gneiss","gneiss_nh","gneiss_ar"])
	shore.stone_node.material_override=gneiss
	shore.surfaces.append(gneiss)
	for j in (0 if region else 10):
		var a=j*TAU/10+randf_range(-.067,.067)
		var p=Vector3(sin(a),0,cos(a))*12.87
		p.y=shore.height(p)
		shore.fire_nodes.append(p)
		shape(self,p,.079,1.82,"372331")
		shape(self,p+Vector3.UP*.849,.125,.34,"1e1b23",1.7)
	bake()
	for i in 2:
		var actor=preload("res://warrior.gd").new()
		add_child(actor)
		actor.build(i,style)
		shore.surfaces.append_array([actor.material,actor.skin_material])
		actors.append(actor)
		shadows.append([penumbra(.51,.73,.69),penumbra(.51,.73,.69),penumbra(1.37,1.37,.28)])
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
	wind.build(self)
	if region==4:
		shore.plant_node.hide()
		shore.stone_node.hide()
		wind.lake.mesh.size=Vector2(310,310)
		wind.lake.position.y=-.52
		sun.directional_shadow_max_distance=46
		env.fog_density=.007
	if region in [1,2,3]:
		preload("res://region.gd").new().dress(self)
	grade.material=ShaderMaterial.new()
	grade.material.shader=preload("res://print.gdshader")
	grade.material.set_shader_parameter("cloudy",cloudy)
	grade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(grade)
	grade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func pose(i,pos,target,state,frame,time,air,chain):
	var actor=actors[i]
	actor.animate(pos,target,state,frame,time,air,chain)
	tracks(i,time)
	var pad=shadows[i]
	for j in 3:
		var center=pos if j==2 else actor.boots[j].global_position-actor.global_basis.z*.044
		var floor_y=deck_height(center)
		pad[j].rotation.y=actor.rotation.y
		pad[j].position=Vector3(center.x,floor_y+.006+j*.001,center.z)
		var gap=maxf(0.,center.y-floor_y-(0. if j==2 else .105))
		pad[j].material_override.set_shader_parameter("density",(.31 if j==2 else .78)*exp(-gap*(1.45 if j==2 else 6.5)))
	var history=trails[i]
	var ribbon=ribbons[i].mesh
	ribbon.clear_surfaces()
	var start=actor.start_frame(state)
	if state in [1,2] and frame>=start-4 and frame<start+7:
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
	if i:wind.step(time)

func overcast(enabled):
	cloudy=enabled
	if grade.material:grade.material.set_shader_parameter("cloudy",enabled)
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=1.01 if enabled else .84
	env.fog_enabled=true
	env.fog_light_color=Color("a5b9d1" if enabled else "a0adbb")
	env.fog_light_energy=.79
	env.fog_density=.017 if enabled else .006
	env.fog_height=.26
	env.fog_height_density=.075
	env.fog_sun_scatter=.24
	env.fog_sky_affect=.13 if enabled else .076
	sun.rotation_degrees=Vector3(-36 if enabled else -19,-31,0)
	sun.light_color=Color("d5e6ff" if enabled else "ffbf80")
	sun.light_energy=.47 if enabled else 1.29
	env.ambient_light_sky_contribution=.75
	env.ambient_light_color=Color("a6bfd9")
	env.ambient_light_energy=1.57 if enabled else 1.51
	sky.set_shader_parameter("sunlight",sun.basis.z)
	sky.set_shader_parameter("cloudiness",.97 if enabled else .13)

func penumbra(w,h,opacity):
	var node=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(w,h)
	node.mesh=plane
	node.material_override=ShaderMaterial.new()
	node.material_override.shader=preload("res://contact.gdshader")
	node.material_override.set_shader_parameter("density",opacity)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func deck_height(p):
	for spot in ledges:
		if Vector2(p.x-spot.x,p.z-spot.z).length_squared()<2.56:return spot.y
	return 0.

var marks=[]
var planted=[false,false,false,false]
var next_mark=0
var stamp_time=-1
func tracks(i,t):
	if stamp_time>t:
		for mark in marks:mark[0].hide()
		planted.fill(false)
	stamp_time=t
	if not i:
		for mark in marks:
			if not mark[0].visible:continue
			var fade=1.-smoothstep(220.,420.,t-mark[1])
			if fade<=0.:mark[0].hide()
			else:mark[0].material_override.set_shader_parameter("density",fade*.51)
	var actor=actors[i]
	for j in 2:
		var slot=i*2+j
		var down=actor.planted[j]
		var step=down and not planted[slot]
		planted[slot]=down
		if not step or region==1:continue
		var p=actor.boots[j].global_position-actor.global_basis.z*.048
		if deck_height(p)>0. or p.y>.21 or Vector2(p.x,p.z).length()>11.88:continue
		if next_mark>=marks.size():
			var plane=penumbra(.185,.368,.5)
			plane.material_override.shader=preload("res://sole.gdshader")
			plane.material_override.set_shader_parameter("field",shore.NOISE)
			marks.append([plane,t])
		var obj=marks[next_mark][0]
		obj.position=Vector3(p.x,.003+next_mark*.00004,p.z)
		obj.rotation.y=actor.rotation.y
		obj.show()
		marks[next_mark][1]=t
		next_mark=(next_mark+1)%36

var narrow=false
func _process(_delta):
	var cam=get_viewport().get_camera_3d()
	if not cam:return
	var portrait=cam.fov<36.
	if narrow!=portrait:
		narrow=portrait
		sky.set_shader_parameter("focus_bias",3. if narrow else .65)

var clouds=[null,null]
func dust(i,p):
	if p.y>.12:return
	if not clouds[i]:
		var burst=CPUParticles3D.new()
		burst.emitting=false
		burst.one_shot=true
		burst.explosiveness=.96
		burst.amount=21
		burst.lifetime=.42
		burst.direction=Vector3.UP
		burst.spread=72
		burst.initial_velocity_min=.61
		burst.initial_velocity_max=2.15
		burst.scale_amount_min=.27
		burst.scale_amount_max=1.
		burst.mesh=BoxMesh.new()
		burst.mesh.size=Vector3(.021,.027,.024)
		var m=StandardMaterial3D.new()
		m.albedo_color=Color("684939")
		m.roughness=.94
		burst.mesh.material=m
		burst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(burst)
		clouds[i]=burst
	clouds[i].position=p+Vector3.UP*.039
	clouds[i].gravity=Vector3(wind.speed*2.,-8.,wind.speed*.65)
	clouds[i].restart()

func swap_rival(style):
	var old=actors[1]
	if old.rival==style:return
	wind.flowing.erase(old.material)
	shore.surfaces.erase(old.material)
	shore.surfaces.erase(old.skin_material)
	old.free()
	var actor=preload("res://warrior.gd").new()
	add_child(actor)
	actor.build(1,style)
	actors[1]=actor
	wind.attach(actor.material)
	shore.surfaces.append_array([actor.material,actor.skin_material])
