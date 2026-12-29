extends RefCounted
var batches={}
var walls=[]
var rng=RandomNumberGenerator.new()
const POST="543925"
const OAK="916846"
const DARK="392920"
const BRASS="d9a660"
const FIRE="ffaa26"
const FLAGS=["98362a","276064","884727","38445b"]
func part(p,size,tint,angle=0.,kind=0):
	var key=Vector3i(floori(p.x/32.),kind,floori(p.z/32.))
	if not batches.has(key):batches[key]=[]
	var rot=angle if angle is Vector3 else Vector3(0,0,angle)
	batches[key].append([Transform3D(Basis.from_euler(rot).scaled_local(size),p),Color(tint).srgb_to_linear()])

func hall(pos,s,flag):
	walls.append(Rect2(pos.x-3.6*s,pos.z-4.7*s,7.2*s,9.4*s).grow(.42))
	part(pos+Vector3.UP*1.45*s,Vector3(7,2.9,9)*s,OAK)
	part(pos+Vector3.UP*4.36*s,Vector3(7,3,9)*s,POST,0.,1)
	for j in 9:
		part(pos+Vector3.UP*(.16+j*.32)*s,Vector3(7.09,.26,9.08)*s,["825a40","775337","916846"][j%3])
	for a in [-1,1]:
		part(pos+Vector3(a*2,4.13,0)*s,Vector3(5.35,.36,10.6)*s,["4b4430","66553a","393c35"][rng.randi_range(0,2)],-a*.69)
		for z in [-4.52,-1.5,1.5,4.52]:
			part(pos+Vector3(a*3.5,1.49,z)*s,Vector3(.32,3.16,.32)*s,POST)
		for side in [-1,1]:
			var c=pos+Vector3(0,0,4.62*side)*s
			part(c+Vector3(0,1.18,0)*s,Vector3(1.64,2.36,.12)*s,DARK)
			part(c+Vector3(.93*a,1.32,0)*s,Vector3(.21,2.64,.38)*s,POST)
			part(c+Vector3(0,2.77,0)*s,Vector3(7.5,.34,.34)*s,DARK)
			part(c+Vector3(1.55*a,4.57,.68*side)*s,Vector3(6.94,.24,.27)*s,POST,-a*.69)
			part(c+Vector3(a*2.17,1.72,0)*s,Vector3(1.14,1.19,.18)*s,DARK)
			for j in 3:
				part(c+Vector3(a*2.17+(j-1)*.31,1.72,.1*side)*s,Vector3(.218,.85,.1)*s,FIRE)
			if a==1:
				for disc in [[1.51,BRASS],[1.37,flag],[.42,DARK]]:
					part(c+Vector3(0,3.91,side*(.25-disc[0]*.1))*s,Vector3(disc[0],.15,disc[0])*s,disc[1],Vector3(PI/2,0,0),2)
	part(pos+Vector3.UP*5.86*s,Vector3(.34,.36,11.6)*s,DARK)

func build(root):
	rng.seed=957
	hall(Vector3(0,0,-21),1.85,FLAGS[0])
	for x in [-41,-27,-14,14,27,41]:
		for z in [-39,-23,-7,9,25,40]:
			if abs(x)==14 and z==25:continue
			hall(Vector3(x,0,z),rng.randf_range(.78,1.14),FLAGS[rng.randi()%4])
	for a in [-1,1]:
		for j in 101:
			for p in [Vector3(50*a,0,j-50),Vector3(j-50,0,-50)]:
				if p.z==-50 and a==1:continue
				var h=rng.randf_range(3.,4.)
				part(p+Vector3.UP*h*.5,Vector3(1.08,h,1.08),POST,0.,2)
				part(p+Vector3.UP*(h+.34),Vector3(1.08,.7,1.08),OAK,0.,3)
		for j in 14:
			var p=Vector3(a*rng.randf_range(10.,18.),0,20+j*.8)
			var h=rng.randf_range(6.,12.)
			walls.append(Rect2(p.x-.54,p.z-.54,1.08,1.08))
			part(p+Vector3.UP*h*.33,Vector3(.45,h*.66,.45),POST)
			for k in 4:
				part(p+Vector3.UP*h*(.4+k*.14),Vector3(.51-.079*k,.45,.51-.079*k)*h,["243c30","405336","414e2a","526338"][k],0.,3)
		for z in [-10,10,33]:
			var p=Vector3(8*a,0,z)
			walls.append(Rect2(p.x-.55,z-.55,1.1,1.1))
			part(p+Vector3.UP*3.4,Vector3(.17,6.8,.17),DARK)
			part(p+Vector3.UP*6,Vector3(2.2,.13,.13),BRASS)
			part(p+Vector3.UP*4.44,Vector3(1.76,3,.065),FLAGS[int(a>0)])
			for x in [-.74,.74]:part(p+Vector3(x,4.44,.042),Vector3(.06,3,.02),BRASS)
			for b in [-1,1]:part(p+Vector3(0,4.56,.05),Vector3(.12,1.47,.04),BRASS,b*.67)
		for z in [16,32]:
			var p=Vector3(a*6,0,z)
			walls.append(Rect2(p.x-2.5,z-1.45,5,2.9))
			part(p+Vector3.UP*.55,Vector3(4.4,1.1,1.9),POST)
			for x in [-2,2]:
				for v in [-.9,.9]:part(p+Vector3(x,1.36,v),Vector3(.14,2.72,.14),DARK)
			for j in 9:
				part(p+Vector3((j-4)*.54,2.76,0),Vector3(.54,.12,2.84),FLAGS[int(a>0)] if j%2 else "d7bb89",Vector3(.15,0,0))
				part(p+Vector3((j-4)*.45,1.22,0),Vector3(.4,.31,1.44),["a34b2e","db9c3c","80934a"][j%3],0.,2)
		# Curved clinker hull, mast and striped sail beyond the quay.
		var boat=Vector3(a*13,0,55)
		for j in range(-15,16):
			var u=j/15.
			part(boat+Vector3(j*.56,u*u*2,0),Vector3(.59,1.91,4.7-4.45*u*u),POST)
			if j%2:part(boat+Vector3(j*.56,.73+u*u*2,-2.4+2.22*u*u),Vector3(.92,.2,.92),FLAGS[j%4],Vector3(PI/2,0,0),2)
		part(boat+Vector3.UP*6,Vector3(.25,12,.25),POST)
		part(boat+Vector3.UP*10,Vector3(11,.25,.25),DARK)
		for j in 11:part(boat+Vector3((j-5)*.86,7,.3),Vector3(.86,6,.13),FLAGS[0] if j%2 else "d7bb89")
	part(Vector3(0,-.56,0),Vector3(102,1.1,102),DARK)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://timber.gdshader")
	mat.set_shader_parameter("wood",preload("res://surfaces/oak.webp"))
	var shapes=[BoxMesh.new(),PrismMesh.new(),CylinderMesh.new(),CylinderMesh.new()]
	for i in [2,3]:
		shapes[i].height=1
		shapes[i].radial_segments=10
		shapes[i].rings=0
	shapes[3].top_radius=0
	for key in batches:
		var node=MultiMeshInstance3D.new()
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.use_colors=true
		mesh.mesh=shapes[key.y]
		mesh.instance_count=batches[key].size()
		for i in mesh.instance_count:
			var entry=batches[key][i]
			mesh.set_instance_transform(i,entry[0])
			mesh.set_instance_color(i,entry[1])
		node.multimesh=mesh
		node.material_override=mat
		root.add_child(node)
	return walls
