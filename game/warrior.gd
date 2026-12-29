extends Node3D
# Original segmented character geometry. One mesh per articulated segment.
const STEEL="657381"
const EDGE="d9e1df"
const DARK="161826"
const LEATHER="4b2922"
const GOLD="dc9a44"
const SKIN="e1a078"
var hair
var cloth
var trim
var enemy
var torso
var head
var cloak
var hands=[]
var thighs=[]
var shins=[]
var boots=[]
var anchors=[Vector3.ZERO,Vector3.ZERO]
var planted=[false,false]
var stride_weight=0.
var travel=Vector3.ZERO
var arms=[]
var elbows=[]
var weapon
var buckler
var tip
var parts={}
var material=ShaderMaterial.new()
var skin_material=ShaderMaterial.new()
var stride=0.
var prev=Vector3.ZERO
var facing=0.
var first=true

func bone(p,at):
	var n=MeshInstance3D.new()
	p.add_child(n)
	n.position=at
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	parts[n]=st
	return n

# Each row is height, half-width, half-depth and local offsets.
func sculpt(p,c,rows,segments=12,origin=Vector3.ZERO,rot=Vector3.ZERO):
	var st=parts[p]
	var basis=Basis.from_euler(rot)
	var last=[]
	for row in rows:
		var ring=[]
		var center=Vector3(row[3] if row.size()>3 else 0,row[0],row[4] if row.size()>4 else 0)
		for j in segments:
			var a=TAU*j/segments
			ring.append(origin+basis*(center+Vector3(row[1]*sin(a),0,row[2]*cos(a))))
		if last:
			st.set_color(Color(c))
			var kind=0
			if c in [GOLD,STEEL,EDGE,"414052","414659","69727b","464559"]:kind=1
			elif c in [LEATHER,"2d2026","352024","935333","16141a","43272a","9f653b"]:kind=2
			elif p==head or p==torso and c!=cloth and c!=trim:kind=3
			if c in ["9d9286","48636a","1d1820"]:kind=4
			st.set_uv(Vector2(kind,0))
			for j in segments:
				var k=(j+1)%segments
				for point in [last[j],ring[j],ring[k],last[j],ring[k],last[k]]:
					if p==cloak:st.set_uv(Vector2(kind,.106*pow(maxf(0.,-point.y),2)))
					st.add_vertex(point)
		last=ring

func rod(p,c,a,b,r,r2=-1.,sides=9):
	var length=a.distance_to(b)
	if r2<0:r2=r
	var rot=Quaternion(Vector3.UP,(b-a).normalized()).get_euler()
	sculpt(p,c,[[0,0,0],[.0001,r,r],[length,r2,r2],[length+.0001,0,0]],sides,a,rot)

func oval(p,c,center,scale3,rot=Vector3.ZERO):
	var rows=[]
	for j in 9:
		var a=PI*(j/8.-.5)
		rows.append([scale3.y*sin(a),scale3.x*cos(a),scale3.z*cos(a)])
	sculpt(p,c,rows,12,center,rot)

func build(id):
	enemy=id
	cloth="852232" if id else "16344e"
	trim="ed5540" if id else "32c5d4"
	hair="81381e" if id else "26202a"
	torso=bone(self,Vector3(0,.96,0))
	head=bone(torso,Vector3(0,.568,0))
	cloak=bone(torso,Vector3(0,.464,.118))
	sculpt(torso,cloth,[[-.23,.255,.18],[-.16,.244,.164],[0,.177,.123],[.14,.163,.124],[.32,.224,.154],[.445,.264,.133],[.506,.167,.104],[.53,.09,.084]],18)
	for row in 7:
		var y=.113+row*.045
		var w=.172+row*.008
		sculpt(torso,STEEL if row%2 else "414052",[[y,w+.01,.15],[y+.052,w,.136]],18)
	for j in 3:
		var y=.018+j*.035
		sculpt(torso,LEATHER if j!=1 else "301f24",[[y,.196,.151],[y+.038,.191,.151]],18)
	rod(torso,GOLD,Vector3(0,.07,-.145),Vector3(0,.07,-.17),.052)
	rod(torso,DARK,Vector3(0,.07,-.168),Vector3(0,.07,-.178),.035)
	for s in [-1,1]:
		rod(torso,LEATHER,Vector3(.18*s,.453,-.101),Vector3(-.119*s,.113,-.136),.034,.029,6)
		rod(torso,GOLD,Vector3(.146*s,.406,-.158),Vector3(.146*s,.406,-.181),.038)
		for n in 4:
			rod(torso,GOLD,Vector3(.18*s,.14+n*.054,-.064),Vector3(.18*s,.14+n*.054,-.082),.011)
	sculpt(torso,GOLD,[[-.216,.255,.181],[-.202,.254,.18]],18)
	# Split mantle with contrasting welts and central spear motif.
	for j in 13:
		var x=(j-6)*.044
		var bottom=-.74+.21*abs(x)+.061*sin(3.5*j)
		sculpt(cloak,trim if j in [0,12] else cloth,[[bottom,.032,.019,x*1.26,.174],[bottom+.1,.037,.029,x*1.19,.166],[-.37,.03,.03,x,.1],[-.12,.039,.031,x,.041],[.035,.035,.036,x*.85,0]],7)
	for s in [-1,1]:
		for j in 3:
			var y=-.19-.09*j
			rod(cloak,GOLD,Vector3(0,y-.138,.123+.022*j),Vector3(s*(.112-j*.018),y,.098+.022*j),.012,.002)
	rod(cloak,GOLD,Vector3(0,-.117,.091),Vector3(0,-.66,.193),.013,.001)
	rod(torso,SKIN,Vector3(0,.448,0),Vector3(0,.591,0),.069,.059)
	var fuzz=RandomNumberGenerator.new()
	fuzz.seed=3868
	for j in 6:
		var collar=.455+j*.021
		sculpt(torso,"43302c" if id else "363238",[[collar-.018,.232-.02*j,.159-.01*j],[collar+.014,.245-.02*j,.17-.01*j],[collar+.034,.182-.017*j,.119-.006*j]],27)
	for j in 1080:
		var a=fuzz.randf()*TAU
		var r=fuzz.randf()
		var at=Vector3(sin(a)*(.224-r*.094),.474+r*.107+.018*cos(a),cos(a)*(.164-r*.044))
		var end=at+Vector3(sin(a)*fuzz.randf_range(.05,.129),fuzz.randf_range(-.129,-.054),cos(a)*fuzz.randf_range(.042,.09))
		var fur=Color("47332c" if id else "514940").lerp(Color("87674d" if id else "b3a48f"),fuzz.randf())
		lock(torso,fur.to_html(false),at,(at+end)*.5+Vector3(.013,.046,.0),end,fuzz.randf_range(.002,.007))
	face()
	for s in [-1,1]:
		limbs(s)
	gear()
	preload("res://finish.gd").apply(material,preload("res://gear.gdshader"),["weave_ar","weave_nh","hide_ar","hide_nh","iron_ar","iron_nh"])
	for p in parts:
		var st=parts[p]
		st.generate_normals()
		st.index()
		p.mesh=st.commit()
		p.material_override=material
	parts.clear()
	if id:scale=Vector3(1.17,1.085,1.12)

func add_child_skin(skin):
	head.add_child(skin)
	skin_material.shader=preload("res://skin.gdshader")
	skin_material.set_shader_parameter("pores",preload("res://surfaces/hide_nh.webp"))
	skin_material.set_shader_parameter("copper",enemy==1)
	skin.material_override=skin_material

func lock(p,c,a,b,d,w):
	var st=parts[p]
	st.set_color(Color(c))
	st.set_uv(Vector2(3,0))
	var normal=(d-a).normalized()
	var side=normal.cross(Vector3.FORWARD)
	if side.length_squared()<.02:side=normal.cross(Vector3.RIGHT)
	side=side.normalized()*w
	var up=normal.cross(side)*.66
	var steps=5 if p==head and a.y>.14 else 3 if p==torso else 2
	var left=a-side
	var right=a+side
	for i in range(1,steps+1):
		var t=float(i)/steps
		var center=a.lerp(b,t).lerp(b.lerp(d,t),t)
		var width=side*(1.-t*t)
		var l=center-width
		var r=center+width
		for point in [left,l,r,left,r,right]:
			st.set_uv(Vector2(3,.004*t*t if p==head and a.y>.14 else 0.))
			st.add_vertex(point)
		left=l
		right=r

func face():
	var skin=MeshInstance3D.new()
	skin.mesh=preload("res://head.obj")
	add_child_skin(skin)
	var fleece=RandomNumberGenerator.new()
	fleece.seed=2873+enemy
	# Grow tapered locks from the brow towards the nape.
	# Sweep many slim staggered strands back from a receding hairline.
	for j in 365:
		var a=fleece.randf()*TAU
		var x=sin(a)
		var z=cos(a)
		var base=.147-.052*z-.019*abs(x)+fleece.randf_range(-.011,.011)
		var extent=1.-.17*maxf(0.,-z)
		var start=Vector3(.09*x,base,.12*z*extent+.002)
		var middle=Vector3(.127*x,.266+.025*(-z)+.021*sin(j*.73),z*.16*extent+.002)
		var end=Vector3(.039*x,.267+fleece.randf_range(-.015,.014),.066+z*.018)
		var shade=Color(hair).lightened(fleece.randf_range(.002,.151)).to_html(false)
		lock(head,shade,start,middle,end,.003+fleece.randf()*.005)
	oval(head,hair,Vector3(0,.197,.022),Vector3(.101,.086,.126))
	# Stubble follows the actual chin mesh. Sparse strands break the outline.
	var verts=skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in verts:
		if v.y<.002 or v.y>.08+abs(v.x)*.35 or v.z>-.041:continue
		if abs(v.x)<.033 and v.y>.026 and v.y<.077:continue
		if v.y>.075 and abs(v.x)<.064:continue
		for j in 2:
			var length=fleece.randf_range(.037,.077) if enemy else fleece.randf_range(.013,.033)
			var root=v+Vector3(fleece.randf_range(-.004,.004),fleece.randf_range(-.005,.004),-.001)
			var end=root+Vector3(-v.x*.19+fleece.randf_range(-.004,.004),-length,-.005)
			var color=Color(hair).lightened(fleece.randf_range(.0,.095))
			lock(head,color.to_html(false),root,root+Vector3(v.x*.071,-length*.4,-.009),end,.0021)
	for s in [-1,1]:
		var pos=Vector3(.0363*s,.129,-.0848)
		oval(head,"9d9286",pos,Vector3(.0175,.015,.0183))
		oval(head,"48636a",pos+Vector3(0,0,-.0178),Vector3(.0067,.0069,.0016))
		oval(head,"1d1820",pos+Vector3(0,0,-.0191),Vector3(.0036,.004,.001))
		oval(head,EDGE,pos+Vector3(.002,.002,-.0202),Vector3.ONE*.00097)
		lock(head,hair,Vector3(.011*s,.136,-.12),Vector3(.045*s,.151,-.116),Vector3(.068*s,.138,-.089),.0035)
		lock(head,hair,Vector3(.001*s,.073,-.122),Vector3(.022*s,.068,-.128),Vector3(.039*s,.039,-.097),.005)
		for j in 9:
			lock(head,hair,Vector3(.094*s,.19,-.054),Vector3(.084*s,.116,-.062+j*.003),Vector3(.072*s,.064,-.033-j*.002),.007)
	if enemy:
		oval(head,hair,Vector3(0,.31,.061),Vector3(.062,.072,.067))
		rod(head,GOLD,Vector3(0,.255,.046),Vector3(0,.283,.054),.047)
	else:
		for k in 10:
			oval(head,hair,Vector3(.014*(1 if k%2 else -1),.216-k*.047,.139+k*.009),Vector3(.036,.045,.033))
		rod(head,GOLD,Vector3(0,-.23,.229),Vector3(0,-.183,.219),.038)

func limbs(s):
	var thigh=bone(self,Vector3(.119*s,.928,0))
	thighs.append(thigh)
	var shin=bone(thigh,Vector3(0,-.427,0))
	shins.append(shin)
	sculpt(thigh,"272635",[[-.46,.073,.075],[-.379,.082,.093],[-.22,.104,.121],[-.092,.114,.129],[.02,.086,.08]])
	sculpt(shin,LEATHER,[[-.45,.056,.071],[-.32,.069,.079],[-.16,.094,.11],[-.025,.074,.084],[.028,.057,.065]])
	oval(shin,STEEL,Vector3(0,-.02,-.064),Vector3(.084,.097,.042))
	for j in 6:
		var y=-.35+.047*j
		var r=.075+.005*j
		sculpt(shin,"935333" if j%2 else "43272a",[[y,r,r+.011],[y+.026,r,r+.011]])
	var boot=bone(shin,Vector3(0,-.407,0))
	boots.append(boot)
	sculpt(boot,"2d2026",[[-.094,.077,.145,0,-.062],[-.071,.081,.154,0,-.063],[-.023,.078,.146,0,-.06],[.026,.064,.071]])
	sculpt(boot,"16141a",[[-.094,.079,.146,0,-.062],[-.074,.083,.156,0,-.063]])
	var arm=bone(torso,Vector3(.242*s,.419,0))
	arms.append(arm)
	var elbow=bone(arm,Vector3(0,-.314,0))
	elbows.append(elbow)
	var hand=bone(elbow,Vector3(0,-.289,0))
	hands.append(hand)
	sculpt(arm,cloth,[[-.345,.058,.064],[-.218,.088,.086],[-.129,.084,.087],[0,.099,.094],[.053,.046,.039]])
	for j in 3:
		var y=-.154+.063*j
		sculpt(arm,["414659","69727b","464559"][j],[[y,.11,.116],[y+.086,.093,.097],[y+.118,.045,.046]])
		sculpt(arm,GOLD,[[y,.111,.117],[y+.009,.11,.117]])
	sculpt(elbow,LEATHER,[[-.29,.05,.053],[-.165,.069,.073],[-.087,.077,.078],[0,.061,.069],[.039,.041,.041]])
	for j in 4:
		var y=-.255+.057*j
		var r=.06+.008*j
		sculpt(elbow,GOLD if j in [0,3] else STEEL,[[y,r,r],[y+.025,r,r]])
	oval(hand,"352024",Vector3.ZERO,Vector3(.058,.078,.061))
	for j in 4:
		oval(hand,LEATHER,Vector3(.03*s,-.037+j*.022,-.026),Vector3(.039,.014,.041))

func gear():
	weapon=bone(hands[1],Vector3.ZERO)
	tip=Node3D.new()
	weapon.add_child(tip)
	tip.position=Vector3(0,0,-1.14)
	var z=Vector3.FORWARD
	if not enemy:
		rod(weapon,LEATHER,-z*.157,z*.147,.023)
		rod(weapon,GOLD,-z*.17,-z*.132,.046)
		rod(weapon,GOLD,Vector3(-.159,0,-.119),Vector3(.159,0,-.119),.023)
		sculpt(weapon,EDGE,[[.136,.049,.015],[.947,.037,.012],[1.115,0,0]],4,Vector3.ZERO,Vector3(-PI/2,0,0))
		rod(weapon,STEEL,z*.15,z*.929,.013,.009)
		var shield=bone(hands[0],Vector3(-.056,0,-.074))
		buckler=shield
		shield.rotation.y=.28
		for j in 5:
			rod(shield,["292b38",STEEL,cloth,trim,cloth][j],z*(.015*j),z*(.016*j+.015),[.386,.379,.356,.331,.32][j],-1,40)
		for j in 16:
			var a=j*TAU/16
			var d=Vector3(sin(a),cos(a),0)
			rod(shield,GOLD,d*.366+z*.034,d*.366+z*.045,.011)
			rod(shield,trim if j%2 else GOLD,d*.086+z*.087,d*.319+z*.087,.019,.002)
		oval(shield,STEEL,z*.078,Vector3(.113,.113,.079))
	else:
		rod(weapon,LEATHER,-z*.48,z*1.19,.032,.022)
		for j in 7:
			rod(weapon,GOLD,z*(.78+.034*j),z*(.79+.034*j),.029)
		for j in 12:
			var t=j/11.
			rod(weapon,STEEL,Vector3(0,.045,-1.087-t*.072),Vector3(0,.37,-.846-.392*t),.042,.025)
		rod(weapon,EDGE,Vector3(0,.375,-.823),Vector3(0,.375,-1.258),.029)
		rod(weapon,STEEL,Vector3(0,-.118,-1.123),Vector3(0,.089,-1.123),.067)

func animate(pos,target,state,f,time,air,chain):
	var delta=pos-prev
	var moving=not first and delta.length()>.003
	if moving:
		stride+=minf(delta.length(),.19)*TAU/1.8
		travel=Vector3(delta.x,0,delta.z).normalized()
	stride_weight=move_toward(stride_weight,1. if moving else 0.,.22)
	first=false
	prev=pos
	position=pos
	look_at(Vector3(target.x,pos.y,target.z))
	var local=basis.inverse()*delta
	var gait=sin(stride)*stride_weight
	var lean=clampf(-local.z*3.,-.22,.39)
	var crouch=.07+abs(gait)*.038 if moving else .055+.01*sin(time*.086)
	var twist=.24+gait*.13
	var pitch=-.11-lean
	var roll=clampf(local.x*2.,-.24,.24)
	var raise_arm=.07 if enemy else .27
	var spread=.18 if enemy else .47
	var blade=.17 if enemy else .42
	var shield=.56
	var elbow=1.03
	if state in [1,2,8]:
		var delay=38. if state==8 else [[8.,18.],[17.,29.]][enemy][state-1]
		var wind=smoothstep(0.,delay*.7,f)
		var cut=smoothstep(delay-3.5,delay+2.,f)
		var weight=1.-smoothstep(delay+3.,delay+(12 if state==1 else 20),f)
		var high=state!=1 or enemy
		var flip=-1 if chain==2 else 1
		twist+=flip*weight*(-1.18*wind+2.46*cut)
		raise_arm+=weight*((2.14 if high else .9)*wind-(1.39 if high else .29)*cut)
		elbow-=weight*.69*cut
		spread+=weight*(.66*wind-1.38*cut)
		blade+=weight*(.55*wind-2.03*cut)
		pitch+=weight*(.24*wind-.61*cut)
		crouch+=.119*weight*cut
	elif state==3:
		shield=1.33
		spread=.28
		crouch+=.097
	elif state in [4,5]:
		crouch+=.167
		pitch=-.82
		raise_arm=-.7
		shield=-.12
	elif state==6:
		pitch+=.61*(1.-f/13.)
		roll=.2
	elif state==7:
		pitch=-.94
		crouch+=.22
	if air:
		crouch=.124
		roll+=.17*sin(air*.13)
		if not state:
			raise_arm=1.46
			spread=.95
			pitch=-.34
	torso.position.y=.96-crouch
	torso.rotation=Vector3(pitch,twist,roll)
	head.rotation=Vector3(-pitch*.55,-twist*.68,0)
	cloak.rotation.x=-.18-.064*sin(time*.15)-minf(.84,delta.length()*3.8)-.35*abs(pitch)
	cloak.rotation.z=.08*sin(time*.12)
	for j in 2:
		var s=j*2-1
		thighs[j].position.y=.928-crouch
		if air or state==9:
			var bend=1.27+.36*s if air else .15
			thighs[j].rotation=Vector3(bend*.51+s*.81 if air else 0.,0.,s*.155+roll)
			shins[j].rotation.x=-bend
			boots[j].rotation.x=-.27
			planted[j]=false
		else:
			var phase=fposmod(stride/TAU+j*.5,1.)
			var stance=Vector3(.204*s,.094,.149*s)
			var lift=clampf((phase-.33)/.67,0.,1.)
			var reach=lerpf(-.297,.297,smoothstep(0.,1.,lift))
			var plane=(basis.inverse()*travel).normalized()
			var goal=stance.lerp(Vector3(.178*s,.094,.03*s)+plane*reach+Vector3.UP*.192*sin(PI*lift),stride_weight)
			if moving and phase<.33:
				if not planted[j]:
					anchors[j]=to_global(Vector3(.178*s,.094,.03*s)+plane*(.297-1.8*phase))
				goal=to_local(anchors[j])
				planted[j]=true
			else:
				planted[j]=false
			var offset=goal-thighs[j].position
			var length=clampf(offset.length(),.12,.83399)
			var angle=acos(clampf((.427*.427+length*length-.407*.407)/(.854*length),-1.,1.))
			var axis=offset.normalized()
			var pole=Vector3(.32*s,0,-1)
			var knee=axis*cos(angle)+(pole-axis*axis.dot(pole)).normalized()*sin(angle)
			thighs[j].quaternion=Quaternion(Vector3.DOWN,knee)
			var second=(offset-.427*knee).normalized()
			shins[j].quaternion=Quaternion(Vector3.DOWN,(thighs[j].basis.inverse()*second).normalized())
			boots[j].quaternion=(thighs[j].quaternion*shins[j].quaternion).inverse()*Quaternion(Vector3.UP,-.18*s)
	arms[1].rotation=Vector3(raise_arm,-.29,spread)
	elbows[1].rotation.x=elbow
	weapon.rotation=Vector3(blade,-.26 if enemy else .12,-.37)
	arms[0].rotation=Vector3(shield,-.25 if state==3 else .06,-.32)
	elbows[0].rotation.x=1.08
	hands[0].rotation.x=-shield-1.08
	if enemy:
		# Reach the haft with the off hand using a two-link solve.
		var goal=weapon.to_global(Vector3(0,0,-.329))
		var from=arms[0].global_position
		var v=goal-from
		var length=clampf(v.length()/1.1,.12,.60)
		var a=acos(clampf((.314*.314+length*length-.289*.289)/(.628*length),-1,1))
		var u=v.normalized()
		var pole=torso.global_basis*Vector3(-1,-1,0)
		var tangent=(pole-u*u.dot(pole)).normalized()
		var reach=u*cos(a)+tangent*sin(a)
		arms[0].quaternion=Quaternion(Vector3.DOWN,(torso.global_basis.inverse()*reach).normalized())
		elbows[0].quaternion=Quaternion(Vector3.DOWN,(arms[0].global_basis.inverse()*(goal-elbows[0].global_position)).normalized())
	if state==9:
		position.y+=.159
		rotate_object_local(Vector3.RIGHT,1.55)
