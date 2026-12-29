extends RefCounted
var scene
var flowing=[]
var bodies=[Vector2.ZERO,Vector2.ZERO]
var velocities=[Vector2.ZERO,Vector2.ZERO]
var lights=[]
var clock=0.
var speed=0.
var lake
var reeds
var field
var audio

func attach(mat):
	mat.set_shader_parameter("field",scene.shore.NOISE)
	mat.set_shader_parameter("eddies",scene.shore.GUST)
	flowing.append(mat)

func build(root):
	scene=root
	field=scene.shore.NOISE.get_image()
	if field.is_compressed():field.decompress()
	reeds=ShaderMaterial.new()
	reeds.shader=preload("res://reeds.gdshader")
	attach(reeds)
	scene.shore.plant_node.material_override=reeds
	scene.shore.surfaces.append(reeds)
	lake=MeshInstance3D.new()
	var grid=PlaneMesh.new()
	grid.size=Vector2(86,86)
	grid.subdivide_width=78
	grid.subdivide_depth=78
	lake.mesh=grid
	lake.position.y=-1.23
	lake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lake.material_override=ShaderMaterial.new()
	lake.material_override.shader=preload("res://lake.gdshader")
	attach(lake.material_override)
	scene.add_child(lake)
	for actor in scene.actors:attach(actor.material)
	for p in scene.shore.fire_nodes:
		var flame=MeshInstance3D.new()
		var q=QuadMesh.new()
		q.size=Vector2(.97,.86)
		flame.mesh=q
		flame.position=p+Vector3.UP*1.23
		flame.material_override=ShaderMaterial.new()
		flame.material_override.shader=preload("res://torch.gdshader")
		flame.material_override.set_shader_parameter("phase",randf())
		flame.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		attach(flame.material_override)
		scene.add_child(flame)
		var light=OmniLight3D.new()
		light.position=p+Vector3.UP*1.38
		light.light_color=Color("ff923b")
		light.omni_range=2.56
		light.light_energy=.91
		light.shadow_enabled=true
		light.visible=false
		lights.append(light)
		scene.add_child(light)

func step(t):
	clock=t/60.
	var direction=Vector2.from_angle(.35+.23*sin(clock*.29))
	for mat in flowing:
		mat.set_shader_parameter("wind_clock",clock)
		mat.set_shader_parameter("direction",direction)
	var uv=(-direction*clock*6.1/122.).posmod(1.)
	var n=field.get_pixelv(Vector2i(uv*field.get_width())).a
	speed=.38+.85*smoothstep(.35,.75,n)
	if audio:audio.volume_db=lerpf(audio.volume_db,-19.+speed*7.,.046)
	for i in 2:
		var p=scene.actors[i].position
		velocities[i]=(velocities[i]+(Vector2(p.x,p.z)-bodies[i])*.23)*.57
		bodies[i]+=velocities[i]
		reeds.set_shader_parameter("body_a" if not i else "body_b",bodies[i])
	var camera=scene.get_viewport().get_camera_3d()
	for l in lights:
		var dist=l.position.distance_to(camera.position)
		l.visible=dist<4.8 and scene.sun.shadow_enabled and scene.get_parent().quality==3
		l.light_energy=(1.1+.18*sin(clock*17.+l.position.x))*(1.-smoothstep(3.3,4.8,dist))

func start_air():
	audio=AudioStreamPlayer.new()
	audio.stream=preload("res://sfx/fjord.ogg")
	audio.stream.loop=true
	audio.volume_db=-24
	scene.add_child(audio)
	audio.play()
