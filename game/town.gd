extends Node3D
var d
var walls=[]
var names=["Sigrun","Torvald","Haldor","Ketil","Runa","Bjorn","Ivar","Solveig","Harald","Tove","Ulf","Freydis"]
const STYLE=[1,0,2,3,1,0,3,2,0,3,2,1]
const HOME=[Vector2(1,3),Vector2(-3,-9),Vector2(8,-2),Vector2(-8,5),Vector2(3,18),Vector2(-3,30),Vector2(-20,1),Vector2(20,-15),Vector2(0,45),Vector2(-20,-29),Vector2(20,24),Vector2(1,-36)]
var residents=[]
var places=[]
var pos=Vector3(0,0,5.3)
var facing=Vector3.FORWARD
var target=-1
var near_id=-1
var talking=false
var tick=0
var vy=0.
var air=0
var medals=0
var silver=0
var quest=false
var paid=false
var note=""
var delay=0
var yaw=0.
var file="user://hrafn.cfg"

func setup(game):
	d=game
	file=d.town_file
	var soil=MeshInstance3D.new()
	soil.mesh=PlaneMesh.new()
	soil.mesh.size=Vector2(102,102)
	soil.material_override=d.stage.shore.surfaces[0]
	soil.material_override.set_shader_parameter("region",4)
	add_child(soil)
	walls=preload("res://harbor.gd").new().build(self)
	var cfg=ConfigFile.new()
	if cfg.load(file)==OK:
		medals=cfg.get_value("town","medals",0)
		silver=cfg.get_value("town","silver",0)
		quest=cfg.get_value("town","quest",false)
		paid=cfg.get_value("town","paid",false)
		var p=cfg.get_value("town","pos",pos)
		if p is Vector3 and clear_at(p):pos=p
		yaw=cfg.get_value("town","yaw",0.)
	var styles={}
	for i in names.size():
		var actor=preload("res://warrior.gd").new()
		add_child(actor)
		if styles.has(STYLE[i]):actor.copy_rig(styles[STYLE[i]])
		else:
			actor.build(1,STYLE[i])
			styles[STYLE[i]]=actor
			d.stage.wind.attach(actor.material)
		for mesh in actor.find_children("*","MeshInstance3D",true,false):
			mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pad=d.stage.penumbra(1.25,1.18,.46)
		pad.reparent(actor,false)
		pad.name="ContactPad"
		pad.position=Vector3.UP*.015
		pad.material_override.set_shader_parameter("density",.42)
		actor.hide()
		residents.append(actor)
		places.append(Vector3(HOME[i].x,0,HOME[i].y))

func save():
	var cfg=ConfigFile.new()
	for key in ["medals","silver","quest","paid","yaw"]:cfg.set_value("town",key,get(key))
	cfg.set_value("town","pos",Vector3(pos.x,0,pos.z))
	if cfg.save(file+".tmp")==OK:DirAccess.rename_absolute(file+".tmp",file)

func enter():
	d.exploring=true
	d.camera.orbit=yaw
	d.stage.actors[1].hide()
	for shadow in d.stage.shadows[1]:shadow.hide()
	step(0)

func challenge():
	target=near_id
	talking=false
	d.exploring=false
	d.rival=STYLE[target]
	for actor in residents:actor.hide()
	d.stage.swap_rival(d.rival)
	d.stage.actors[1].show()
	for shadow in d.stage.shadows[1]:shadow.show()
	d.camera.orbit=0.
	d.reset()
	save()

func finish(won):
	if won and not medals&(1<<target):
		medals|=1<<target
		silver+=10
		note="PRIZE"
		delay=180
	save()

func tally():
	var count=0
	for i in names.size():
		if medals&(1<<i):count+=1
	return count

func clear_at(p):
	if abs(p.x)>49 or p.z < -49 or p.z>50:return false
	var flat=Vector2(p.x,p.z)
	for r in walls:
		if r.has_point(flat):return false
	return true

func step(keys):
	tick+=1
	var pressed=keys
	if delay>0:delay-=1
	if tick%600==0:save()
	var cam=d.camera
	var turn=Input.get_joy_axis(0,JOY_AXIS_RIGHT_X)
	if abs(turn)>.18:cam.orbit-=turn*.054
	cam.orbit+=.046*(int(Input.is_key_pressed(KEY_LEFT))-int(Input.is_key_pressed(KEY_RIGHT)))
	yaw=cam.orbit
	var ahead=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var move=Vector3(int(bool(keys&8))-int(bool(keys&4)),0,int(bool(keys&2))-int(bool(keys&1))).normalized().rotated(Vector3.UP,yaw)
	if talking:
		move=Vector3.ZERO
		if pressed&128:talking=false
	if move.length_squared()>.1:
		facing=move
		var fast=Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_RIGHT_SHOULDER) or d.knob.length()>70
		var delta=move*(.205 if fast else .111)
		for part in [Vector3(delta.x,0,0),Vector3(0,0,delta.z)]:
			var p=pos+part
			if not clear_at(p):continue
			var blocked=false
			for npc in places:
				if npc.distance_squared_to(p)<.65 and npc.distance_squared_to(p)<npc.distance_squared_to(pos):blocked=true;break
			if not blocked:pos=p
		if tick%14==0 and not air:d.play("stride",1.23,-16)
	if pressed&1024 and not air and not talking:vy=.245;air=1
	if air:
		pos.y+=vy
		vy-=.014
		air+=1
		if pos.y<=0:pos.y=0;air=0
	var best=3.45
	near_id=-1
	for i in residents.size():
		var actor=residents[i]
		var p=places[i]
		var dist=p.distance_to(pos)
		if dist>4 and i!=0:
			var walk=Vector3(HOME[i].x,0,HOME[i].y)+Vector3.RIGHT*sin(tick*.012+i)*1.55
			if clear_at(walk):places[i]=p.move_toward(walk,.023)
		if dist<best:best=dist;near_id=i
		actor.visible=dist<24 and (dist<6 or (p-pos).dot(ahead)>-3.)
		if actor.visible and dist>9:
			var a=Vector2(pos.x,pos.z)
			var b=Vector2(p.x,p.z)
			for rect in walls:
				if rect.size.x>5 and crossing(rect.grow(-.55),a,b):
					actor.hide()
					break
		if not actor.visible:continue
		if dist>9 and tick%5!=i%5 and not actor.first:continue
		var look=pos if dist<4 else places[i]+Vector3.BACK
		actor.animate(places[i],look,0,0,tick+i*39,0,0)
	if near_id<0:talking=false
	elif not air:
		if pressed&512:challenge();return
		if pressed&16:
			talking=not talking
			if talking and near_id==0:
				quest=true
				if tally()>=4 and not paid:silver+=50;paid=true
				save()
		if talking:facing=(places[near_id]-pos).normalized()
	d.stage.pose(0,pos,pos+facing,0,0,tick,air,0)
	d.stage.wind.step(tick)
	var focus=pos+Vector3.UP*1.38
	var reach=3.3 if talking else 4.25
	for j in 17:
		if not clear_at(focus-ahead*(j*.25)):
			reach=minf(reach,maxf(.48,j*.25-.15))
			break
	cam.position=focus-ahead*reach+Vector3.UP*(.48+reach*.21)
	cam.look_at(focus+ahead*1.2)
	cam.fov=59.
	d.hud.queue_redraw()

func draw_ui():
	var h=d.hud
	d.box(32,27,384,109,"07141cee")
	d.label(tr("TOWN")+"    ·    "+tr("SILVER")%silver,224,60,23,"f3cf91")
	d.label(tr("CHAMP" if paid else "REPORT" if tally()>=4 else "TASK" if quest else "FIND"),224,91,17)
	d.label(tr("WINS")%tally(),224,118,16,"8ad8cd")
	var hub=Vector2(1150,132)
	h.draw_circle(hub,101,Color("08151ee0"))
	h.draw_arc(hub,101,0,TAU,64,Color("cfab72"),2)
	for i in places.size():
		var v=Vector2(places[i].x-pos.x,places[i].z-pos.z).rotated(yaw)
		var tint=Color("ffcb6d" if i==0 and not paid else "70bba6" if medals&(1<<i) else "fff5d6")
		h.draw_circle(hub+(v*1.65).limit_length(93),5 if not i else 3.7,tint)
		var loc=places[i]+Vector3.UP*2.23
		if residents[i].visible and not d.camera.is_position_behind(loc) and i!=near_id:
			var pt=d.camera.unproject_position(loc)
			if pt.y>148 and pt.y<490 and pt.x>70 and pt.x<1200 and pt.distance_to(hub)>148:
				d.box(pt.x-55,pt.y-21,110,28,"08151ec9")
				d.label(names[i],pt.x,pt.y,16,tint,1,108)
	h.draw_colored_polygon(PackedVector2Array([hub+Vector2(0,-10),hub+Vector2(7,6),hub+Vector2(-7,6)]),Color("ed764a"))
	if near_id>=0:
		var i=near_id
		var y=401 if d.touch_mode else 530
		d.box(245,y,790,110 if talking else 61,"06121cee")
		d.label(names[i]+"    ·    "+tr("ROLE"+str(i))+"    ·    "+tr("GEAR"+str(STYLE[i])),640,y+38,23,"ffda93",1,780)
		if talking:d.label(tr("REWARD" if i==0 and paid else "SAY"+str(i)),640,y+81,20,"f5efde",1,770)
	elif delay>0:d.label(tr(note),640,97,24)
	if delay>0 and near_id>=0:d.label(tr(note),640,97,24)
	if d.touch_mode:
		h.draw_circle(d.origin,79,Color("07151c80"))
		h.draw_circle(d.origin+d.knob,33,Color("ffe1abc9"))
		for i in 4:
			d.box(785+122*i,526,116,97,"061621dc")
			d.label(tr(["SPEAK","BRAWL","BACKOUT","HOP"][i]),843+122*i,581,18,"ffe1ab",1,116)
	else:
		d.box(128,651,1024,46,"07141ce6")
		d.label(tr("ROAMPAD" if d.gamepad else "ROAM"),640,681,19,"f5deb9",1,1000)


func crossing(rect,a,b):
	if not rect.intersects(Rect2(a,b-a).abs().grow(.001)):return false
	var tl=rect.position
	var br=rect.end
	var tr=Vector2(br.x,tl.y)
	var bl=Vector2(tl.x,br.y)
	return Geometry2D.segment_intersects_segment(a,b,tl,br)!=null or Geometry2D.segment_intersects_segment(a,b,tr,bl)!=null
