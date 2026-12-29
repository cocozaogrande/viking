extends RefCounted
var stage
var rng=RandomNumberGenerator.new()
func dress(s):
	stage=s
	var id=s.region
	rng.seed=452+id
	s.overcast(id==1)
	s.sky.set_shader_parameter("region",id)
	s.sky.set_shader_parameter("coast",preload("res://coasts.png"))
	for m in s.shore.surfaces.slice(0,8):m.set_shader_parameter("region",id)
	s.wind.lake.material_override.set_shader_parameter("region",id)
	s.wind.lake.position.y=[0.,-.55,-.19,-.24][id]
	s.sun.rotation_degrees=Vector3([-19,-38,-29,-34][id],[-31,37,-61,18][id],0)
	s.sun.light_energy=[1.29,.62,1.54,1.13][id]
	s.sun.light_color=Color(["ffffff","dae6f5","ffdb91","fff6eb"][id])
	s.sky.set_shader_parameter("sunlight",s.sun.basis.z)
	s.env.fog_light_color=Color(["ffffff","c6d5df","e4c980","bad6f0"][id])
	s.env.fog_density=[.006,.012,.009,.006][id]
	s.env.ambient_light_energy=[1.5,1.29,1.55,1.26][id]
	s.env.tonemap_exposure=[1.,.93,.83,.71][id]
	s.shore.plant_node.visible=id==2
	if id==1:ship()
	elif id==2:forest()
	else:passage()
	weather(id)

func beam(a,b,width,mat):
	var obj=stage.shape(stage,(a+b)*.5,width,a.distance_to(b),"503728",.93,10)
	obj.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	obj.material_override=mat
	return obj

func ship():
	stage.shore.stone_node.hide()
	# A raft of lashed hulls with a clear combat deck.
	var deck=MultiMeshInstance3D.new()
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	var board=BoxMesh.new()
	board.size=Vector3(.193,.32,1.)
	mesh.mesh=board
	mesh.instance_count=125
	for j in 125:
		var x=(j-62)*.2
		var length=2.*sqrt(161.-x*x)+rng.randf_range(.05,.33)
		mesh.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3(1,1,length)),Vector3(x,-.159,0)))
	deck.multimesh=mesh
	deck.material_override=stage.shore.surfaces[1]
	stage.add_child(deck)
	var wood=stage.shore.surfaces[3]
	for j in 28:
		var v=Vector3.FORWARD.rotated(Vector3.UP,TAU*j/28.)
		var a=v*12.55
		var b=a.rotated(Vector3.UP,TAU/28.)
		beam(a-Vector3.UP*.45,a+Vector3.UP*.63,.069,wood)
		beam(a+Vector3.UP*.49,b+Vector3.UP*.49,.065,wood)
		if j%2:continue
		var disc=stage.shape(stage,a-v*.093+Vector3.UP*.31,.369,.044,"72372d" if j%4 else "283c41",1.,28)
		disc.quaternion=Quaternion(Vector3.UP,v)
		var boss=stage.shape(stage,disc.position-v*.041,.114,.085,"47484b",.77)
		boss.quaternion=disc.quaternion

func forest():
	var wood=stage.shore.surfaces[3]
	for j in 28:
		var angle=(j+rng.randf())*TAU/28.
		var p=Vector3(sin(angle),0,cos(angle))*rng.randf_range(15.2,21.6)
		var radius=rng.randf_range(.15,.52)
		var end=p+Vector3(rng.randf_range(-.83,.83),10,rng.randf_range(-.83,.83))
		var tree=beam(p-Vector3.UP,end,radius,wood)
		tree.mesh.top_radius=radius*.57
		beam(p-Vector3.UP*.35,p+Vector3.UP*1.32,radius*1.71,wood).mesh.top_radius=radius
	var carpet=MultiMeshInstance3D.new()
	var leaves=MultiMesh.new()
	leaves.transform_format=MultiMesh.TRANSFORM_3D
	leaves.use_colors=true
	var leaf=PrismMesh.new()
	leaf.size=Vector3(.065,.021,.123)
	leaves.mesh=leaf
	leaves.instance_count=1650
	for j in leaves.instance_count:
		var p=Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)*rng.randf_range(1.,12.5)
		p.y=stage.shore.height(p)+.009
		leaves.set_instance_transform(j,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.47,1.21)),p))
		leaves.set_instance_color(j,Color("915022").lerp(Color("fbc548"),rng.randf()))
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	carpet.material_override=mat
	carpet.multimesh=leaves
	carpet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(carpet)

func passage():
	for j in 44:
		var v=Vector3.FORWARD.rotated(Vector3.UP,TAU*(j+rng.randf())/44.)
		var h=rng.randf_range(.53,2.19)
		var rock=stage.shape(stage,v*rng.randf_range(14.4,16.2)+Vector3.UP*(h*.5-.51),rng.randf_range(.42,1.14),h,"484849",.64,6)
		rock.rotation.z=rng.randf_range(-.41,.41)
		rock.material_override=stage.shore.stone_node.material_override

func weather(id):
	var p=CPUParticles3D.new()
	p.amount=[0,510,105,550][id]
	p.lifetime=[0.,1.2,6.,5.][id]
	p.preprocess=p.lifetime
	p.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents=Vector3(14.,3.,14.)
	p.direction=Vector3.DOWN
	p.initial_velocity_min=[0.,9.,1.,1.57][id]
	p.initial_velocity_max=p.initial_velocity_min*1.3
	p.gravity=Vector3(.36,0,.14)
	p.spread=12.
	p.scale_amount_min=.48
	p.scale_amount_max=1.
	p.mesh=BoxMesh.new()
	p.mesh.size=[Vector3.ZERO,Vector3(.008,.31,.008),Vector3(.092,.014,.063),Vector3.ONE*.036][id]
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(["ffffff","aec8d9","ed9c33","ffffff"][id])
	p.mesh.material=mat
	p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(p)
	p.position=Vector3(-2,6,0)
