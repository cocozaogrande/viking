extends Node3D
# PLACEHOLDER procedural scenery and articulated fighters.
var mats = {}
var actors = []
var fires = []

func joint(p, pos):
	var n = Node3D.new()
	p.add_child(n)
	n.position = pos
	return n

func shape(p, pos, size, color, sides=0, top=1.0):
	var n = MeshInstance3D.new()
	if sides:
		var c = CylinderMesh.new()
		c.radial_segments = sides
		c.rings = 1
		c.top_radius = top * .5
		c.bottom_radius = .5
		c.height = 1
		n.mesh = c
	else:
		n.mesh = BoxMesh.new()
	if not color in mats:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = .82
		if color in ["ff982b","ffe29a","ff5630"]:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mats[color] = mat
	n.material_override = mats[color]
	n.scale = size
	p.add_child(n)
	n.position = pos
	return n

func build():
	seed(482)
	var world = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("30536d")
	sky.sky_horizon_color = Color("ffd7a4")
	sky.sun_angle_max = 10
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b1cde7")
	env.ambient_light_energy = .69
	env.fog_enabled = true
	env.fog_light_color = Color("9fb8c6")
	env.fog_density = .016
	world.environment = env
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34,-45,0)
	sun.light_color = Color("ffdaa0")
	sun.light_energy = 1.03
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 27
	add_child(sun)
	shape(self,Vector3(0,-1.6,0),Vector3(190,.2,190),"41647a")
	shape(self,Vector3(0,-1,0),Vector3(23,1.94,23),"4c5153",40)
	shape(self,Vector3(0,-.064,0),Vector3(17.7,.12,17.7),"887760",64)
	for i in 95:
		var a = randf()*TAU
		var r = randf_range(.5,8.5)
		shape(self,Vector3(sin(a)*r,-.006,cos(a)*r),Vector3(randf_range(.09,.63),.006,randf_range(.05,.25)),["77634e","937f63","a79577"][i%3],6).rotation.y = a
	for i in 56:
		var p = joint(self,Vector3.ZERO)
		p.rotation.y = TAU*i/56
		shape(p,Vector3(0,.003,8.37),Vector3(.91,.012,.077),"ebce92")
		if i%2==0:
			shape(p,Vector3(0,.38,9),Vector3(.34,1.05,.34),"513326",7,.92)
			shape(p,Vector3(0,.74,9),Vector3(.36,.09,.36),"252838",7)
			shape(p,Vector3(1,.38,8.91),Vector3(2.13,.18,.16),"563a2c").rotation.y = .112
		if i%7==0:
			shape(p,Vector3(0,1,9),Vector3(.34,.28,.34),"28262a",8,1.8)
			fires.append(shape(p,Vector3(0,1.39,9),Vector3(.43,.73,.43),"ff982b",6,0))
			shape(p,Vector3(0,1.26,8.88),Vector3(.31,.55,.3),"ffe29a",5,0)
		if i%14==4:
			shape(p,Vector3(0,2,9.7),Vector3(.1,4.7,.1),"492e23")
			shape(p,Vector3(0,3.94,9.7),Vector3(1.7,.1,.1),"402b20")
			shape(p,Vector3(0,2.83,9.62),Vector3(1.27,2.1,.06),"912e24")
			shape(p,Vector3(0,2.94,9.57),Vector3(.6,.6,.06),"efb456").rotation.z = PI/4
			shape(p,Vector3(0,2.94,9.52),Vector3(.4,.4,.06),"912e24").rotation.z = PI/4
		var h = randf_range(7,22)
		var r = randf_range(33,58)
		shape(p,Vector3(0,h*.5-2,r),Vector3(29,h,25),"38465a",6,.07)
		shape(p,Vector3(0,h*.87-2,r),Vector3(9.95,h*.29,9),"cedee5",6,.2)
		if i%14>4:
			for k in 2:
				var t = randf_range(3,8)
				shape(p,Vector3(k,t*.5-1.4,randf_range(12,23)),Vector3(2.6,t,2.6),"193e40",6,0)
	for i in 2:
		actors.append(fighter(i))

func fighter(i):
	var root = joint(self,Vector3.ZERO)
	var body = joint(root,Vector3(0,.83,0))
	var cloth = ["175975","952e22"][i]
	var leather = "492e23"
	var fur = ["655447","493c36"][i]
	var steel = "89949c"
	var gold = "d6a65b"
	var skin = "cb855d"
	shape(body,Vector3(0,.21,0),Vector3(.55,.58,.37),cloth,8,1.22)
	shape(body,Vector3(0,-.07,0),Vector3(.72,.35,.51),cloth,9,.72)
	shape(body,Vector3(0,.055,0),Vector3(.63,.13,.455),leather,10)
	shape(body,Vector3(0,.06,-.23),Vector3(.16,.1,.04),gold)
	shape(body,Vector3(0,.44,0),Vector3(.88,.26,.57),fur,9,.67)
	shape(body,Vector3(0,.12,.22),Vector3(.57,.88,.09),cloth).rotation.x = -.15
	for s in [-1,1]:
		shape(body,Vector3(s*.18,.37,-.225),Vector3(.074,.37,.07),leather).rotation.z=s*.48
		shape(body,Vector3(s*.22,.435,-.27),Vector3(.09,.09,.05),gold,8).rotation.x=PI/2
		shape(body,Vector3(s*.24,.12,.275),Vector3(.024,.86,.02),gold).rotation.x=-.15
	shape(body,Vector3(0,.68,0),Vector3(.34,.36,.34),skin,9)
	shape(body,Vector3(0,.565,-.13),Vector3(.33,.31,.26),"69381e" if i else "40291e",7,.9).scale.x=.29
	shape(body,Vector3(0,.677,-.185),Vector3(.075,.08,.076),skin)
	for s in [-1,1]:
		shape(body,Vector3(.081*s,.705,-.167),Vector3(.062,.025,.03),"211c20")
	shape(body,Vector3(0,.835,0),Vector3(.42,.19,.41),steel,10,.5)
	shape(body,Vector3(0,.758,0),Vector3(.435,.065,.427),"333438",12)
	shape(body,Vector3(0,.814,0),Vector3(.043,.244,.437),gold)
	var legs=[]
	var arms=[]
	for s in [-1,1]:
		var leg=joint(root,Vector3(.176*s,.75,s*.115))
		legs.append(leg)
		shape(leg,Vector3(0,-.19,0),Vector3(.226,.43,.25),"36343a",7)
		shape(leg,Vector3(0,-.524,0),Vector3(.195,.39,.2),leather,7,1.19)
		shape(leg,Vector3(0,-.43,0),Vector3(.23,.062,.23),"936843",7)
		shape(leg,Vector3(0,-.674,-.05),Vector3(.215,.15,.35),"312523")
		var arm=joint(body,Vector3(.355*s,.42,0))
		arms.append(arm)
		shape(arm,Vector3(0,-.158,0),Vector3(.202,.38,.21),cloth,7)
		shape(arm,Vector3(0,-.01,0),Vector3(.29,.2,.31),fur,7,.73)
		shape(arm,Vector3(0,-.365,-.145),Vector3(.18,.362,.2),leather,7).rotation.x=1.04
		shape(arm,Vector3(0,-.432,-.286),Vector3(.172,.16,.18),skin,7)
	var weapon=joint(arms[1],Vector3(0,-.43,-.29))
	if i==0:
		shape(weapon,Vector3(0,.45,0),Vector3(.099,1,.052),"dee5e5",4,.56)
		shape(weapon,Vector3(0,.09,0),Vector3(.31,.055,.085),gold)
		shape(weapon,Vector3(0,-.06,0),Vector3(.06,.32,.065),leather)
		shape(weapon,Vector3(0,-.246,0),Vector3(.091,.083,.085),gold)
		var shield=joint(arms[0],Vector3(-.085,-.407,-.363))
		shield.rotation.y=.58
		for k in 4:
			var radius=[.91,.83,.73,.215][k]
			shape(shield,Vector3(0,0,-.027*k),Vector3(radius,.055,radius),["333840",gold,cloth,steel][k],20).rotation.x=PI/2
		for k in 8:
			var spoke=joint(shield,Vector3(0,0,-.091))
			spoke.rotation.z=k*PI/4
			shape(spoke,Vector3(0,.24,0),Vector3(.042,.25,.014),gold)
	else:
		root.scale=Vector3.ONE*1.13
		shape(weapon,Vector3(0,.34,0),Vector3(.071,1.73,.071),"9f653b",8)
		shape(weapon,Vector3(0,1.09,-.1),Vector3(.127,.245,.46),steel)
		shape(weapon,Vector3(0,1.044,-.343),Vector3(.103,.47,.22),"e6e6de",6,.65)
	return [root,body,arms,legs,weapon]

func pose(i,pos,target,state,frame,time,walk):
	var actor=actors[i]
	var root=actor[0]
	var body=actor[1]
	var arms=actor[2]
	root.position=pos
	root.look_at(target)
	var stride=sin(time*.24)*.52 if walk else 0.0
	actor[3][0].rotation.x=stride
	actor[3][1].rotation.x=-stride
	body.position.y=.83+.017*sin(time*.08)+abs(stride)*.1
	body.rotation=Vector3(-.09,.14,0)
	arms[0].rotation=Vector3(.48,.24,0)
	arms[1].rotation=Vector3(.36,-.36,.49)
	actor[4].rotation.x=-.92
	if state in [1,2,8]:
		var delay=38.0 if state==8 else [[12.,26.],[22.,36.]][i][state-1]
		var wind=clampf(frame/delay,0,1)
		var cut=clampf((frame-delay+3)/6,0,1)
		var weight=1-clampf((frame-delay-5)/14,0,1)
		body.rotation.y+=(-.95*wind+2.05*cut)*weight
		arms[1].rotation.x+=weight*(1.95*wind-1.45*cut)
		arms[1].rotation.z+=weight*(.56*wind-1.12*cut)
		actor[4].rotation.x+=weight*(-.64*wind+1.87*cut)
		if i: arms[0].rotation.x=arms[1].rotation.x*.82
	elif state==3:
		arms[0].rotation=Vector3(1.06,-.95,-.28)
		arms[1].rotation.x=.98
	elif state in [4,5]:
		body.rotation.x=-.46
		body.position.y-=.13
	elif state==6:
		body.rotation.x=.45*(1-frame/15.)
	elif state==7:
		body.rotation.x=-.86
		body.position.y=.54
	elif state==9:
		root.rotate_object_local(Vector3.RIGHT,1.49)
	for fire in fires:
		fire.scale.y=.69+.135*sin(time*.25+fire.position.z)
