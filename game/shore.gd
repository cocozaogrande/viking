extends RefCounted
const DRAIN=preload("res://surfaces/drain.png")
const FLOW=preload("res://surfaces/flow.png")
const NOISE=preload("res://surfaces/noise.png")
const GUST=preload("res://surfaces/gust.png")
var terrain=DRAIN.get_image()
var channel=FLOW.get_image()
var rng=RandomNumberGenerator.new()
var groups={}
var root
var plant_node
var stone_node
var fire_nodes=[]
var surfaces=[]
var samples={}
func _init(scene):
	root=scene
	rng.seed=482
	if terrain.is_compressed():terrain.decompress()
	if channel.is_compressed():channel.decompress()

func field(p):
	var uv=(Vector2(p.x,p.z)/36.+Vector2(.5,.5))*terrain.get_width()
	var i=Vector2i(uv.floor())
	var w=uv-Vector2(i)
	var a=terrain.get_pixelv(i).lerp(terrain.get_pixelv(i+Vector2i.RIGHT),w.x)
	var b=terrain.get_pixelv(i+Vector2i.DOWN).lerp(terrain.get_pixelv(i+Vector2i.ONE),w.x)
	return a.lerp(b,w.y)

func height(p):
	var r=Vector2(p.x,p.z).length()
	if r<=12.07:return 0.
	var h=field(p)
	return smoothstep(12.07,12.95,r)*(.09+(h.r-.5)*1.56+h.g*.06)-smoothstep(13.07,14.6,r)*2.1

func ground():
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sectors=136
	for j in 26:
		var r=12.03 if not j else 12.03+j*.1
		for i in sectors:
			var a=i*TAU/sectors
			var p=Vector3(sin(a),0,cos(a))*r
			p.y=height(p)
			surface.add_vertex(p)
			var u=j*sectors+i
			var v=j*sectors+(i+1)%sectors
			if j:
				for k in [u-sectors,v-sectors,u,u,v-sectors,v]:surface.add_index(k)
	surface.add_vertex(Vector3.ZERO)
	for i in sectors:
		for k in [26*sectors,(i+1)%sectors,i]:surface.add_index(k)
	surface.generate_normals()
	var m=MeshInstance3D.new()
	m.mesh=surface.commit()
	root.add_child(m)
	return m

func stone(p,size,tint):
	var st=groups.rock
	var offset=rng.randf_range(0,TAU)
	var prev=[]
	for row in 4:
		var ring=[]
		var radius=[.83,1.,.78,.06][row]
		for j in 8:
			var angle=offset+j*TAU/8
			var r=radius*rng.randf_range(.78,1.24)
			ring.append(p+Vector3(cos(angle)*r,[-.58,.14,.69,.81][row]+rng.randf_range(-.135,.135),sin(angle)*r)*size)
		if prev:
			for j in 8:
				var k=(j+1)%8
				st.set_color(tint)
				for vert in [prev[j],ring[k],ring[j],prev[j],prev[k],ring[k]]:st.add_vertex(vert)
		prev=ring

func tuft(p,h):
	var st=groups.grass
	for j in 5:
		var a=rng.randf_range(0,TAU)
		var axis=Vector3(sin(a),0,cos(a))
		var width=Vector3(-axis.z,0,axis.x)*rng.randf_range(.007,.019)
		var stem=h*rng.randf_range(.48,1.15)
		var start=p+axis*rng.randf_range(0,.037)-Vector3.UP*.017
		var mid=start+Vector3.UP*stem*.56+axis*.044
		var end=start+Vector3.UP*stem+axis*rng.randf_range(.09,.19)
		var tint=Color("9c834a").lerp(Color("4a5633"),rng.randf())
		for vert in [start-width,mid-width,start+width,start+width,mid-width,mid+width,mid-width,end,mid+width]:
			var w=clampf((vert.y-start.y)/stem,0.,1.)
			st.set_color(tint.darkened(.46*(1.-w)))
			st.set_uv(Vector2(a,w))
			st.add_vertex(vert)

func accept(p,spacing):
	var cell=Vector2i(floor(p.x/spacing),floor(p.z/spacing))
	for x in range(-1,2):
		for z in range(-1,2):
			for q in samples.get(cell+Vector2i(x,z),[]):
				if p.distance_squared_to(q)<spacing*spacing:return false
	if not samples.has(cell):samples[cell]=[]
	samples[cell].append(p)
	return true

func scatter():
	if root.region==4:
		stone_node=MeshInstance3D.new()
		plant_node=MeshInstance3D.new()
		root.add_child(stone_node)
		root.add_child(plant_node)
		return
	for key in ["grass","rock"]:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		groups[key]=st
	for layer in 3:
		samples.clear()
		for j in [380,1040,500][layer]:
			var a=rng.randf()*TAU
			var r=rng.randf_range([12.62,12.11,.2][layer],[13.44,13.1,12.6][layer])
			var p=Vector3(sin(a),0,cos(a))*r
			var mask=field(p)
			if layer==1 and (mask.g>.75 or mask.a+rng.randf()<.76):continue
			if layer==2 and mask.a>.8 and rng.randf()>.26:continue
			if not accept(p,[.364,.123,.085][layer]):continue
			p.y=height(p)
			if layer==1:
				tuft(p,rng.randf_range(.18,.51)*(.71+mask.a*.6))
			else:
				var size=rng.randf_range(.21,.59) if not layer else rng.randf_range(.009,.038)
				var tint=Color("524d4b").lerp(Color("a29b89"),rng.randf()*.65)
				stone(p,Vector3(size,size*rng.randf_range(.48,1.06),size*rng.randf_range(.65,1.12)),tint)
	for key in groups:
		var st=groups[key]
		st.generate_normals()
		st.index()
		var node=MeshInstance3D.new()
		node.mesh=st.commit()
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		node.material_override=mat
		root.add_child(node)
		if key=="rock":stone_node=node
		else:plant_node=node
