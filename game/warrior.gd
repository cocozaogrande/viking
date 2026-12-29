extends Node3D
# Original segmented character geometry. One mesh per articulated segment.
const STEEL="657381"
const EDGE="d9e1df"
const DARK="161826"
const LEATHER="4b2922"
const GOLD="aa875a"
const SKIN="e1a078"
var hair
var cloth
var trim
var rival=0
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
var airborne=false
var compression=0.
var mantle_pitch=0.
var follow=0.
var last_pose=-1
var blend=0.
var previous=[]
var parts_to_blend=[]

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

func build(id,style=0):
	rival=style if id else 0
	enemy=id
	cloth="783a29" if id else "34534e"
	trim="b07746" if id else "9e895a"
	hair="863e24" if id else "ad793e"
	if id:
		cloth=["783a29","285572","4c334e","826228"][style]
		hair=["863e24","563a28","a59c88","291f21"][style]
		trim=["b07746","c7b689","dfbd7f","8b3622"][style]
	torso=bone(self,Vector3(0,.96,0))
	head=bone(torso,Vector3(0,.568,0))
	cloak=bone(torso,Vector3(0,.464,.118))
	sculpt(torso,cloth,[[-.23,.255,.18],[-.16,.244,.164],[0,.177,.123],[.14,.163,.124],[.32,.224,.154],[.445,.264,.133],[.506,.167,.104],[.53,.09,.084]],18)
	# Woven tunic, loose gathers at the belt.
	for j in 3:
		var y=.109+j*.026
		sculpt(torso,cloth,[[y,.183,.138],[y+.021,.196,.146],[y+.037,.172,.125]],18)
	for j in 3:
		var y=.018+j*.035
		sculpt(torso,LEATHER if j!=1 else "301f24",[[y,.196,.151],[y+.038,.191,.151]],18)
	rod(torso,GOLD,Vector3(0,.07,-.145),Vector3(0,.07,-.17),.052)
	rod(torso,DARK,Vector3(0,.07,-.168),Vector3(0,.07,-.178),.035)
	rod(torso,LEATHER,Vector3(.186,.452,-.106),Vector3(-.119,.097,-.148),.023,.022,7)
	sculpt(torso,trim,[[-.212,.256,.181],[-.202,.256,.181]],18)
	# A continuous wind-weighted wool mantle with an irregular hem.
	var mantle=parts[cloak]
	var rows=[]
	for j in 9:
		var t=j/8.
		var strip=[]
		for k in 29:
			var u=(k-14)/14.
			strip.append(Vector3(u*(.231+.089*t),.018-t*(.67-.099*u*u+.019*cos(14.*u)),.057+t*.134+.024*sin(u*16.+t*.84)-.059*u*u))
		if rows:
			for k in 28:
				mantle.set_color(Color(trim if j==8 else cloth).darkened(.14))
				for v in [rows[k],strip[k],strip[k+1],rows[k],strip[k+1],rows[k+1]]:
					mantle.set_uv(Vector2(0,.126*pow(maxf(0.,-v.y),2)))
					mantle.add_vertex(v)
		rows=strip
	rod(torso,SKIN,Vector3(0,.448,0),Vector3(0,.59,0),.073,.063)
	# Folded hood and cloak pin.
	sculpt(torso,cloth,[[.437,.161,.144,0,-.024],[.517,.151,.148,0,-.023],[.557,.101,.109,0,-.021]],28,Vector3.ZERO,Vector3(-.09,0,-.12))
	for j in 4:
		var y=.409+j*.039
		var r=.291-j*.042
		sculpt(torso,cloth,[[y,r,.179-j*.012,0,.029],[y+.034,r+.011,.195-j*.015,0,.022],[y+.077,r-.041,.163-j*.015,0,.024]],26,Vector3.ZERO,Vector3(.17,0,.071*(j-1)))
	rod(torso,GOLD,Vector3(.153,.436,-.132),Vector3(.153,.436,-.165),.036)
	rod(torso,LEATHER,Vector3(.153,.436,-.165),Vector3(.153,.436,-.169),.023)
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
	if id:scale=[Vector3(1.17,1.085,1.12),Vector3(.91,1.,.93),Vector3(1.06,1.03,1.04),Vector3(.99,.97,1.)][rival]

func add_child_skin(skin):
	head.add_child(skin)
	skin_material.shader=preload("res://skin.gdshader")
	skin_material.set_shader_parameter("pores",preload("res://surfaces/hide_nh.webp"))
	skin_material.set_shader_parameter("copper",enemy==1 and rival!=1)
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
	for j in 165:
		var a=fleece.randf()*TAU
		var x=sin(a)
		var z=cos(a)
		var base=.125-.063*z-.019*abs(x)+fleece.randf_range(-.011,.011)
		var extent=1.-.17*maxf(0.,-z)
		var start=Vector3(.09*x,base,.12*z*extent+.002)
		var middle=Vector3(.127*x,.266+.025*(-z)+.021*sin(j*.73),z*.16*extent+.002)
		var end=Vector3(.039*x,.267+fleece.randf_range(-.015,.014),.066+z*.018)
		var shade=Color(hair).lightened(fleece.randf_range(.002,.151)).to_html(false)
		lock(head,shade,start,middle,end,.006+fleece.randf()*.006)
	oval(head,hair,Vector3(0,.197,.022),Vector3(.101,.086,.126))
	# Stubble follows the actual chin mesh. Sparse strands break the outline.
	var verts=skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if not enemy:
		# Asymmetrical swept fringe, clear of the eye line.
		for j in 105:
			var u=fleece.randf_range(-1.,1.)
			var a=Vector3(u*.069,.238,-.063)
			var b=Vector3(u*.114+.017,.269+fleece.randf_range(-.014,.024),-.149)
			var end=Vector3(.107*u-.026,.172+.031*cos(6.*u)-.056*abs(u)+fleece.randf_range(-.014,.024),-.121+.048*u*u)
			var tint=Color(hair).lerp(Color("f2c47c"),fleece.randf())
			lock(head,tint.to_html(false),a,b,end,.002+fleece.randf()*.004)
	for v in verts:
		if not enemy or rival==1:break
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
		lock(head,"563621",Vector3(.011*s,.136,-.12),Vector3(.045*s,.151,-.116),Vector3(.068*s,.138,-.089),.0035)
		if enemy and rival!=1:lock(head,hair,Vector3(.001*s,.073,-.122),Vector3(.022*s,.068,-.128),Vector3(.039*s,.039,-.097),.005)
		for j in 9:
			lock(head,hair,Vector3(.094*s,.19,-.054),Vector3(.084*s,.116,-.062+j*.003),Vector3(.072*s,.064,-.033-j*.002),.007)
	if enemy and rival!=1:
		oval(head,hair,Vector3(0,.31,.061),Vector3(.062,.072,.067))
		rod(head,GOLD,Vector3(0,.255,.046),Vector3(0,.283,.054),.047)
	else:
		for k in 6:
			oval(head,hair,Vector3(.014*(1 if k%2 else -1),.216-k*.047,.139+k*.009),Vector3(.036,.045,.033))
		rod(head,GOLD,Vector3(0,-.048,.211),Vector3(0,-.012,.195),.038)

func limbs(s):
	var thigh=bone(self,Vector3(.119*s,.928,0))
	thighs.append(thigh)
	var shin=bone(thigh,Vector3(0,-.427,0))
	shins.append(shin)
	sculpt(thigh,"272635",[[-.46,.073,.075],[-.379,.082,.093],[-.22,.104,.121],[-.092,.114,.129],[.02,.086,.08]])
	sculpt(shin,LEATHER,[[-.45,.056,.071],[-.32,.069,.079],[-.16,.094,.11],[-.025,.074,.084],[.028,.057,.065]])
	for j in 6:
		var y=-.35+.047*j
		var r=.075+.005*j
		sculpt(shin,"665544" if j%2 else "564839",[[y,r,r+.011],[y+.026,r,r+.011]])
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
	sculpt(arm,cloth,[[-.323,.076,.078],[-.282,.086,.089],[-.267,.066,.073],[-.235,.088,.089]])
	sculpt(elbow,LEATHER,[[-.29,.05,.053],[-.165,.069,.073],[-.087,.077,.078],[0,.061,.069],[.039,.041,.041]])
	for j in 4:
		var y=-.255+.057*j
		var r=.06+.008*j
		sculpt(elbow,"43272a" if j in [0,3] else LEATHER,[[y,r,r],[y+.025,r,r]])
	oval(hand,"352024",Vector3.ZERO,Vector3(.058,.078,.061))
	for j in 4:
		oval(hand,LEATHER,Vector3(.03*s,-.037+j*.022,-.026),Vector3(.039,.014,.041))

func gear():
	weapon=bone(hands[1],Vector3.ZERO)
	tip=Node3D.new()
	weapon.add_child(tip)
	tip.position=Vector3(0,0,-1.14)
	var z=Vector3.FORWARD
	if rival==1:
		rod(weapon,LEATHER,-z*.64,z*1.71,.028,.021)
		rod(weapon,GOLD,z*1.61,z*1.74,.036)
		rod(weapon,EDGE,z*1.72,z*2.12,.064,.001,5)
		tip.position=z*2.12
	elif rival==3:
		rod(weapon,LEATHER,-z*.18,z*.855,.026,.021)
		sculpt(weapon,STEEL,[[0,.078,.064],[.165,.12,.045],[.252,.207,.014]],9,z*.76)
		rod(weapon,EDGE,Vector3(0,.256,-.96),Vector3(0,.256,-.56),.019)
		tip.position=z*.97
	elif not enemy or rival==2:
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
		for j in 10:
			var a=j*TAU/10
			var d=Vector3(sin(a),cos(a),0)
			rod(shield,GOLD,d*.366+z*.034,d*.366+z*.045,.011)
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
	if parts_to_blend.is_empty():
		parts_to_blend=[torso,head,arms[0],arms[1],elbows[0],elbows[1],weapon,thighs[0],thighs[1],shins[0],shins[1]]
		previous.resize(parts_to_blend.size())
	var pose=state+int(air>0)*20
	if last_pose!=pose:
		if last_pose>=0:
			for k in parts_to_blend.size():previous[k]=parts_to_blend[k].quaternion
			blend=1.
		last_pose=pose
	var delta=pos-prev
	var moving=not first and delta.length()>.003
	if moving:
		stride+=minf(Vector2(delta.x,delta.z).length(),.19)*TAU/2.05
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
	if enemy and rival==1:
		blade=-1.22
		spread=.08
		raise_arm=.43
	elif enemy and rival==2:shield=.84
	elif enemy and rival==3:
		pitch-=.16
		raise_arm=.62
		crouch+=.063
	var kick=0.
	var snap=0.
	weapon.visible=state not in [10,13]
	if not state and moving and not air:
		raise_arm-=.53*stride_weight+.39*gait
		shield-=.27*stride_weight-.38*gait
		twist+=.26*gait
		elbow-=.27*stride_weight
	if state in [1,2]:
		var delay=start_frame(state)
		var wind=smoothstep(0.,delay*.7,f)
		var cut=smoothstep(delay-3.5,delay+2.,f)
		var weight=1.-smoothstep(delay+3.,delay+(12 if state==1 else 20),f)
		var high=state!=1 or enemy or chain in [3,5]
		var flip=-1 if chain%2==0 else 1
		twist+=flip*weight*(-1.18*wind+2.46*cut)
		raise_arm+=weight*((2.14 if high else .9)*wind-(1.39 if high else .29)*cut)
		elbow-=weight*.69*cut
		spread+=weight*(.66*wind-1.38*cut)
		blade+=weight*(.55*wind-2.03*cut)
		pitch+=weight*(.24*wind-.61*cut)
		crouch+=.119*weight*cut
		roll+=flip*.29*weight*sin(cut*PI)
		if chain>=4:blade+=.67*weight*flip
		if enemy and rival==1:
			twist=weight*(-.38*wind+.64*cut)
			spread=.08
			raise_arm=.46+weight*(1.08*cut-.39*wind)
			elbow=1.-.91*cut*weight
			blade=-raise_arm-elbow+.08
			pitch=-.12-.27*cut*weight
	elif state==8:
		kick=smoothstep(0.,5.,f)*(1.-smoothstep(13.,22.,f))
		snap=smoothstep(5.,9.,f)*(1.-smoothstep(10.,15.,f))
		pitch=.34*kick
		twist=-.31*kick
		roll=-.23*kick
		raise_arm=-.52*kick
		shield=.98*kick
		crouch=.041+.089*(1.-snap)*kick
	elif state==10:
		var take=smoothstep(1.,7.,f)*(1.-smoothstep(21.,32.,f))
		var cast=smoothstep(12.,20.,f)
		raise_arm=1.33*take
		shield=1.18*take
		elbow=.46+.37*sin(cast*PI)
		twist=take*(-.7+1.93*cast)
		pitch=take*(-.57+.59*sin(cast*PI))
		crouch+=.14*take*(1.-cast)
	elif state==11:
		pitch=-.65
		crouch=.16
		roll=-.38
	elif state==12:
		pitch=1.19
		twist=.92
		roll=.58
	elif state==13:
		var draw=smoothstep(0.,6.,f)
		var release=smoothstep(6.,11.,f)
		var weight=1.-smoothstep(12.,25.,f)
		raise_arm=(2.95*draw-2.11*release)*weight
		elbow=(.78-.62*release)*weight
		twist=(-.87*draw+1.83*release)*weight
		pitch=(.19*draw-.82*release)*weight
		spread=.31
	elif state==3:
		shield=1.33
		spread=.28
		crouch+=.097
	elif state in [4,5]:
		crouch+=.167
		pitch=-.92 if state==5 else -.51
		roll+=.46*sin(PI*f/18.) if state==4 else 0.
		raise_arm=-.7
		shield=-.12
	elif state==6:
		pitch+=.73*(1.-smoothstep(0.,13.,f))
		roll=.2
	elif state==7:
		pitch=-.94
		crouch+=.22
	if airborne and not air:compression=.185 if delta.y<-.14 else .087
	airborne=air>0
	compression=move_toward(compression,0.,.019)
	crouch+=compression
	var tuck=smoothstep(2.,11.,float(air))*(1.-smoothstep(.035,.216,-delta.y))
	if air and state!=12:
		crouch=.041+.089*tuck
		roll+=clampf(local.x*2.5,-.49,.49)
		if not state:
			raise_arm=.57+1.29*tuck
			shield=-.21+.83*tuck
			spread=.91
			pitch=-.17-lean-.29*tuck
			twist+=.41*tuck
			if not enemy and DuelCore.io(40)==2:
				twist+=TAU*smoothstep(0.,19.,float(air))
	torso.position.y=.96-crouch
	torso.rotation=Vector3(pitch,twist,roll)
	head.rotation=Vector3(-pitch*.55,-twist*.68 if abs(twist)<2.4 else 0.,0)
	var desired=-.13-.043*sin(time*.15)-minf(.89,delta.length()*3.65)-.17*abs(pitch)
	follow=(follow+(desired-mantle_pitch)*.29)*.65
	mantle_pitch+=follow
	cloak.rotation.x=mantle_pitch
	cloak.rotation.z=.08*sin(time*.12)
	for j in 2:
		var s=j*2-1
		thighs[j].position.y=.928-crouch
		if state==8 and j==1 and kick>.01:
			thighs[j].rotation=Vector3(1.69*kick+.57*snap,0.,.12)
			shins[j].rotation.x=-1.86*kick+1.73*snap
			boots[j].rotation.x=-.59*kick
			planted[j]=false
		elif air or state==9:
			var bend=.68+1.18*tuck+.29*s if air else .15
			thighs[j].rotation=Vector3(bend*.48+s*(.36+.69*tuck) if air else 0.,0.,s*.155+roll)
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
					anchors[j]=to_global(Vector3(.178*s,.094,.03*s)+plane*(.297-2.05*phase))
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
	if enemy and rival in [0,1]:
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
	if blend>0.:
		blend=maxf(0.,blend-.29)
		for k in parts_to_blend.size():
			var part=parts_to_blend[k]
			part.quaternion=part.quaternion.slerp(previous[k],blend*blend)
	if state==9:
		position.y+=.159
		rotate_object_local(Vector3.RIGHT,1.55)


func start_frame(state):
	return DuelCore.io(76+int(state==2)) if enemy else (18. if state==2 else 8.)

# Clone only the hierarchy. Meshes and shader resources are shared by style.
func copy_rig(source):
	for child in source.get_children():
		if child.name!="ContactPad":add_child(child.duplicate(0))
	for key in ["rival","enemy","material","skin_material","scale"]:set(key,source.get(key))
	for key in ["torso","head","cloak","weapon","buckler","tip"]:
		var part=source.get(key)
		if part:set(key,counterpart(source,part))
	for key in ["hands","thighs","shins","boots","arms","elbows"]:
		for part in source.get(key):get(key).append(counterpart(source,part))

func counterpart(source,part):
	if part==source:return self
	return counterpart(source,part.get_parent()).get_child(part.get_index())
