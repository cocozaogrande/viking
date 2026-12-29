extends Node3D
const Gallery=preload("res://gallery.gd")
var choice=1
var rival=0
var difficulty=2
var town
var town_file="user://hrafn.cfg"
var exploring=false
var destination=0
const RIVALS=["Torvald","Sigrun","Haldor","Ketil"]
func enemy_name():
	return town.names[town.target] if arena==4 and town and town.target>=0 else RIVALS[rival]

func cycle(slot,direction=1):
	if slot==0:rival=posmod(rival+direction,4)
	else:difficulty=posmod(difficulty+direction,4)
	hud.queue_redraw()

var loading=false
var pointer=Vector2(-1,-1)
const TITLE=preload("res://fonts/Cinzel.ttf")
var stage=preload("res://stage.gd").new()
var camera=preload("res://framing.gd").new()
var hud=Control.new()
var mode=0
var arena=0
var queued=0
var notice=0
var timer=0
var shake=0.
var sounds={}
var last_state=[-1,-1]
var last_air=[0,0]
var sparks=0
var last_tick=-1
var last_step=0
var cue=Vector3.ZERO
var position_cache=[Vector3.ZERO,Vector3.ZERO]
var quality=2
var quality_label=0
var debug_view=false
var frozen=false
var single_step=false
var immortal=false
var gamepad=false
var touch={}
var look_finger=-1
var remapping=false
var selected=-1
var layout=[0,1,2,3,4,5,6,7,8]
var opacity=.73
var tape=PackedInt32Array()
var checkpoint="user://fjord4.bin"
var thumb=-1
var origin=Vector2(164,542)
var knob=Vector2.ZERO
var battery=false
var lance=Node3D.new()
var language="pt_BR"
var controls=[KEY_J,KEY_K,KEY_L,KEY_Q,KEY_SHIFT,KEY_F,KEY_SPACE,KEY_G,KEY_R]
var pad=[JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_B,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_A,JOY_BUTTON_LEFT_STICK,JOY_BUTTON_DPAD_UP]
var touch_mode=DisplayServer.is_touchscreen_available()

func _ready():
	get_tree().auto_accept_quit=false
	TranslationServer.set_locale(language)
	add_child(stage)
	stage.build(arena)
	camera.vista=arena>0
	stage.add_child(lance)
	for part in [[.023,1.76,-.74,"69412b",.023],[.018,.29,.275,"b1bdc6",.0],[.046,.104,.108,"605852",.037]]:
		var piece=stage.shape(lance,Vector3(0,0,-part[2]),part[0],part[1],part[3],part[4]/part[0],8)
		piece.rotation.x=-PI/2
	lance.hide()
	if touch_mode:
		var cores=OS.get_processor_count()
		set_quality(0 if cores<5 else 1 if cores<9 else 2 if cores<13 else 3)
		var cfg=ConfigFile.new()
		if cfg.load("user://touch.cfg")==OK:
			layout=cfg.get_value("touch","layout",layout)
			opacity=cfg.get_value("touch","opacity",opacity)
			set_quality(cfg.get_value("touch","quality",quality))
			battery=cfg.get_value("touch","battery",false)
		Engine.max_fps=30 if battery else 60
	add_child(camera)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.draw.connect(draw_hud)
	if "--low" in OS.get_cmdline_user_args():set_quality(0)
	for clip in ["cut","wood","steel","axe","break","dash","swipe","stride"]:
		var player=AudioStreamPlayer.new()
		player.stream=load("res://sfx/"+clip+".wav")
		player.max_polyphony=4
		add_child(player)
		sounds[clip]=player
	reset()
	stage.hide()
	if touch_mode and FileAccess.file_exists(checkpoint):
		restore()

func preferences():
	var cfg=ConfigFile.new()
	cfg.set_value("touch","layout",layout)
	cfg.set_value("touch","opacity",opacity)
	cfg.set_value("touch","quality",quality)
	cfg.set_value("touch","battery",battery)
	cfg.save("user://touch.cfg")

func suspend():
	if arena==4:
		town.save()
		return
	if not touch_mode or immortal or tape.is_empty():return
	var out=FileAccess.open(checkpoint+".tmp",FileAccess.WRITE)
	if not out:return
	out.store_32(4104)
	out.store_32(arena)
	out.store_32(4*difficulty+rival)
	out.store_buffer(tape.to_byte_array())
	out.close()
	DirAccess.rename_absolute(checkpoint+".tmp",checkpoint)

func restore():
	var saved=FileAccess.open(checkpoint,FileAccess.READ)
	if not saved or saved.get_length()>4000008:return
	var version=saved.get_32()
	if version not in [4102,4103,4104]:return
	var id=saved.get_32() if version>=4103 else 0
	var config=saved.get_32() if version==4104 else 4
	if config>15:return
	rival=config%4
	difficulty=config>>2
	if id>3:return
	if id!=arena:change_stage(id)
	stage.swap_rival(rival)
	DuelCore.io(-1-arena)
	DuelCore.io(60+config)
	choice=arena
	tape=saved.get_buffer(saved.get_length()-saved.get_position()).to_int32_array()
	for key in tape:DuelCore.io(100+key)
	mode=2
	stage.show()
	refresh(true)

func play(clip,pitch=1.,db=-3.):
	var player=sounds[clip]
	player.volume_db=db
	player.pitch_scale=pitch*randf_range(.92,1.08)
	player.play()

func _exit_tree():
	if stage.wind.audio:stage.wind.audio.stop()
	for player in sounds.values():
		player.stop()

func reset():
	tape.clear()
	DuelCore.io(-1-arena)
	DuelCore.io(60+difficulty*4+rival)
	immortal=false
	frozen=false
	single_step=false
	Engine.time_scale=1.
	touch.clear();thumb=-1;look_finger=-1;knob=Vector2.ZERO
	queued=0
	timer=0
	sparks=0
	last_step=0
	last_tick=-1
	shake=0
	refresh(true)

func toggle():
	touch.clear();thumb=-1;look_finger=-1;knob=Vector2.ZERO
	queued=0
	if mode in [0,3]:
		stage.show()
		if arena!=4:choice=arena
		reset()
		mode=1
	else:
		mode=2 if mode==1 else 1
	if mode==1:
		if not stage.wind.audio:stage.wind.start_air()
		elif not stage.wind.audio.playing:stage.wind.audio.play()
	if mode==2:suspend()
	hud.queue_redraw()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		shutdown()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and mode==1:
		suspend()
		mode=2
		touch.clear();thumb=-1;look_finger=-1;knob=Vector2.ZERO
		queued=0
		hud.queue_redraw()

func choose(id):
	choice=posmod(id,4)
	hud.queue_redraw()

func home_menu():
	if town:town.save()
	exploring=false
	if mode==2 and touch_mode and FileAccess.file_exists(checkpoint):DirAccess.remove_absolute(checkpoint)
	if stage.wind.audio:stage.wind.audio.stop()
	for player in sounds.values():player.stop()
	Engine.time_scale=1.
	mode=0
	stage.hide()
	debug_view=false
	quality_label=0
	hud.queue_redraw()

func launch(world=false):
	if loading:return
	destination=4 if world or (mode==3 and arena==4) else choice
	loading=true
	hud.queue_redraw()
	await RenderingServer.frame_post_draw
	if destination!=arena:change_stage(destination)
	stage.swap_rival(rival)
	camera.orbit=0.
	mode=0
	toggle()
	if arena==4:town.enter()
	for i in 2:await RenderingServer.frame_post_draw
	loading=false
	hud.queue_redraw()

func change_stage(id):
	stage.remove_child(lance)
	stage.free()
	stage=preload("res://stage.gd").new()
	add_child(stage)
	arena=id
	if id<4:choice=id
	stage.build(id,rival)
	town=null
	if id==4:
		town=preload("res://town.gd").new()
		stage.add_child(town)
		town.setup(self)
	camera.vista=id>0
	stage.add_child(lance)
	set_quality(quality)
	quality_label=0

func switch_language():
	language="en_US" if language=="pt_BR" else "pt_BR"
	TranslationServer.set_locale(language)
	hud.queue_redraw()

func click_menu(pos):
	if pos.y>=628:
		if touch_mode:
			if pos.x<477:set_quality((quality+1)%4)
			elif pos.x>803:
				battery=not battery
				Engine.max_fps=30 if battery else 60
			else:remapping=true
			preferences()
		elif not mode and pos.x>882:set_quality((quality+1)%4)
		hud.queue_redraw()
		return
	if mode==0:
		if pos.y<104 and pos.x>1090:switch_language()
		elif pos.y>=481 and pos.y<=612 and pos.x>=60 and pos.x<1220:choose(int((pos.x-60)/291.))
		elif Rect2(380,346,315,88).has_point(pos):launch(true)
		elif Rect2(810,240,405,179).has_point(pos):cycle(int(pos.y>=330),-1 if pos.x<1012 else 1)
		elif Rect2(51,346,330,88).has_point(pos):launch()
	elif Rect2(54,486,400,82).has_point(pos):home_menu()
	elif Rect2(54,397,400,85).has_point(pos):
		if mode==2:toggle()
		else:launch()

func _input(e):
	if loading:return
	if mode!=1 and e is InputEventMouseMotion:
		pointer=e.position
		hud.queue_redraw()
	if exploring and mode==1 and e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_RIGHT:
		camera.orbit-=e.relative.x*.006
	if mode==0 and not remapping:
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode==KEY_O:launch(true);return
			if e.keycode in [KEY_C,KEY_V]:cycle(int(e.keycode==KEY_V));return
		if e is InputEventJoypadButton and e.pressed:
			gamepad=true
			if e.button_index==JOY_BUTTON_Y:launch(true);return
			if e.button_index in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:cycle(int(e.button_index==JOY_BUTTON_RIGHT_SHOULDER));return
	if mode!=1 and not remapping:
		if e is InputEventKey and e.pressed and not e.echo:
			if mode==0 and e.keycode in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
				choose(choice+(-1 if e.keycode in [KEY_A,KEY_LEFT] else 1))
				return
			if mode!=0 and e.keycode==KEY_M:
				home_menu()
				return
			if e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
				if mode==2:toggle()
				else:launch()
				return
		if e is InputEventJoypadButton and e.pressed:
			gamepad=true
			if mode==0 and e.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
				choose(choice+(-1 if e.button_index==JOY_BUTTON_DPAD_LEFT else 1))
			elif e.button_index==JOY_BUTTON_B:home_menu()
			elif e.button_index in [JOY_BUTTON_START,JOY_BUTTON_A]:
				if mode==2:toggle()
				else:launch()
			return
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		touch_mode=true
		if e is InputEventScreenTouch and not e.pressed:
			if e.index==look_finger:look_finger=-1
			if thumb==e.index:
				thumb=-1
				knob=Vector2.ZERO
			touch.erase(e.index)
			return
		if remapping:
			if e is InputEventScreenTouch:
				if e.position.x<710:
					if e.position.y<320:opacity=.46 if opacity>.94 else opacity+.24
					else:
						remapping=false
						selected=-1
						preferences()
				else:
					for k in 9:
						if e.position.distance_to(button_pos(k))<55:
							if selected<0:selected=k
							else:
								var old=layout[selected]
								layout[selected]=layout[k]
								layout[k]=old
								selected=-1
							break
				hud.queue_redraw()
			return
		if mode!=1:
			if e is InputEventScreenTouch:click_menu(e.position)
			return
		var pt=e.position
		if pt.y<110 and e is InputEventScreenTouch:
			toggle()
			return
		if e is InputEventScreenTouch and pt.x<550 and thumb<0:
			thumb=e.index
			origin=pt.clamp(Vector2(93,225),Vector2(459,624))
		if e.index==look_finger and e is InputEventScreenDrag:
			camera.orbit=camera.orbit-e.relative.x*.005 if exploring else clampf(camera.orbit-e.relative.x*.005,-1.19,1.15)
			return
		if thumb==e.index:
			knob=(pt-origin).limit_length(89.)
			touch[e.index]=(1 if knob.y<-25 else 2 if knob.y>25 else 0)|(4 if knob.x<-25 else 8 if knob.x>25 else 0)
		elif e is InputEventScreenTouch:
			if exploring:
				if pt.x>=785 and pt.y>=507:
					queued|=[16,512,128,1024][clampi(int((pt.x-785)/122),0,3)]
				elif look_finger<0:look_finger=e.index
				return
			for k in 9:
				if pt.distance_to(button_pos(k))<56:
					touch[e.index]=16<<k
					queued|=16<<k
					return
			if look_finger<0:look_finger=e.index
		return
	if e is InputEventMouseButton and e.pressed and e.device!=-1:
		if mode!=1:click_menu(e.position)
		elif e.button_index==1: queued|=16
		elif e.button_index==2: queued|=32
	if e is InputEventKey and e.pressed and not e.echo:
		gamepad=false
		if exploring and e.keycode==KEY_E:queued|=16
		if e.keycode==KEY_F2:set_quality((quality+3)%4)
		if e.keycode==KEY_F3:
			debug_view=not debug_view
			if not debug_view:
				Engine.time_scale=1.
				frozen=false
				immortal=false
				DuelCore.io(31)
			hud.queue_redraw()
		if debug_view and mode==1:
			match e.keycode:
				KEY_COMMA:frozen=not frozen
				KEY_PERIOD:single_step=true
				KEY_F6:Engine.time_scale=.35 if Engine.time_scale==1. else 1.
				KEY_F7:
					immortal=not immortal
					DuelCore.io(30 if immortal else 31)
				KEY_F8:
					if not exploring:reset()
			hud.queue_redraw()
		if e.keycode==KEY_TAB:
			language="en_US" if language=="pt_BR" else "pt_BR"
			TranslationServer.set_locale(language)
			hud.queue_redraw()
		if e.keycode in [KEY_ENTER,KEY_P,KEY_ESCAPE] and mode in [1,2]: toggle()
		if mode==1 and e.keycode in controls: queued|=16<<controls.find(e.keycode)
	if e is InputEventJoypadButton and e.pressed:
		gamepad=true
		if e.button_index==JOY_BUTTON_START or (mode!=1 and e.button_index==JOY_BUTTON_A): toggle()
		elif mode==1 and e.button_index in pad: queued|=16<<pad.find(e.button_index)

func _physics_process(_delta):
	if loading or mode!=1 or (frozen and not single_step):return
	single_step=false
	var keys=queued
	queued=0
	var x=Input.get_joy_axis(0,JOY_AXIS_LEFT_X)
	var y=Input.get_joy_axis(0,JOY_AXIS_LEFT_Y)
	if Input.is_key_pressed(KEY_W) or y<-.25:keys|=1
	if Input.is_key_pressed(KEY_S) or y>.25:keys|=2
	if Input.is_key_pressed(KEY_A) or x<-.25:keys|=4
	if Input.is_key_pressed(KEY_D) or x>.25:keys|=8
	if Input.is_key_pressed(KEY_L) or Input.is_joy_button_pressed(0,pad[2]):keys|=64
	if Input.is_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0,pad[6]):keys|=8192
	for finger in touch:
		keys|=touch[finger]&79
		if touch[finger]==1024:keys|=8192
	if exploring:
		town.step(keys)
		return
	if touch_mode:tape.append(keys)
	var event=int(DuelCore.io(100+keys))
	if timer>0:timer-=1
	if event:
		notice=event
		timer=34
		var clip=["cut","wood","steel","axe","break","stride","dash","cut","wood"][event-1]
		play(clip,.81 if DuelCore.io(28)==1 else 1.09)
		if event in [6,9]:play("stride",.68,0)
		if event in [4,9]:stage.dust(1-int(DuelCore.io(28)),position_cache[1-int(DuelCore.io(28))])
		if touch_mode and event in [3,4,6,9]:Input.vibrate_handheld(24)
		sparks=12 if event in [1,2,3,4,5] else 0
		cue=(position_cache[1] if event==8 else position_cache[0].lerp(position_cache[1],.5))+Vector3.UP*1.26
		shake=.049 if event in [1,2] else .125
	if DuelCore.io(2)<=0 or DuelCore.io(12)<=0:
		mode=3
		if arena==4:town.finish(DuelCore.io(12)<=0 and DuelCore.io(2)>0)
		if touch_mode and FileAccess.file_exists(checkpoint):DirAccess.remove_absolute(checkpoint)
	refresh(false)

func refresh(snap):
	var time=DuelCore.io(9)
	var pos=[Vector3(DuelCore.io(0),DuelCore.io(20),DuelCore.io(1)),Vector3(DuelCore.io(10),DuelCore.io(21),DuelCore.io(11))]
	if last_tick==time and not snap:return
	last_tick=time
	for i in 2:
		var state=int(DuelCore.io(i*10+6))
		var frame=DuelCore.io(i*10+7)
		var air=int(DuelCore.io(22+i))
		stage.pose(i,pos[i],pos[1-i],state,frame,time,air,int(DuelCore.io(24+i)))
		if not i:stage.actors[i].buckler.visible=DuelCore.io(27)>0
		if not snap:
			if state!=last_state[i] and state in [4,5]:play("dash",1.43 if state==4 else 1.02,-6)
			if not last_air[i] and air:play("dash",1.66,-9)
			if last_air[i] and not air:
				play("stride",.91,-4)
				if last_air[i]>14:
					stage.dust(i,pos[i])
					if not i:camera.dip=.094
			if (state==13 and frame==9) or (state==8 and frame==6) or (state in [1,2] and frame==stage.actors[i].start_frame(state)-3):
				play("swipe",.72 if i else 1.05,-7)
			if not i and not state and not air and time-last_step>12 and position_cache[i].distance_to(pos[i])>.05:
				play("stride",1.52,-17)
				last_step=time
		last_air[i]=air
		last_state[i]=state
	if sparks>0:sparks-=1
	for k in stage.particles.size():
		var p=stage.particles[k]
		p.visible=sparks>0
		if not p.visible:continue
		var dir=Vector3(cos(k*5.1),sin(k*5.1),sin(k*2.7)).normalized()
		p.position=cue+dir*(12-sparks)*(.043+.021*(k%4))
		p.quaternion=Quaternion(Vector3.UP,dir)
		p.scale.y=sparks*.12
	position_cache=pos
	var throwing=DuelCore.io(6)==13 and DuelCore.io(7)<10
	lance.visible=throwing or DuelCore.io(33)>0
	if throwing:
		lance.position=stage.actors[0].hands[1].global_position.lerp(pos[0]+Vector3.UP*1.47,smoothstep(7.,10.,DuelCore.io(7)))
		lance.look_at(pos[1]+Vector3.UP*1.47)
	elif lance.visible:
		lance.position=Vector3(DuelCore.io(34),DuelCore.io(35),DuelCore.io(36))
		lance.look_at(lance.position+Vector3(DuelCore.io(37),DuelCore.io(38),DuelCore.io(39)))
	camera.frame(pos,snap,DuelCore.io(6)==5,shake*sin(time*2))
	shake*=.77
	hud.queue_redraw()

func box(x,y,w,h,col):
	hud.draw_rect(Rect2(x,y,w,h),Color(col))

func label(s,x,y,size,col="fff2ce",align=HORIZONTAL_ALIGNMENT_CENTER,w=400):
	hud.draw_string(ThemeDB.fallback_font,Vector2(x-w*.5,y),s,align,w,size,Color(col))

func button_pos(k):
	var slot=layout[k]
	return Vector2(966+(slot%3)*111,608-floor(slot/3.)*110)

func heading(s,x,y,size,col,width):
	var origin=Vector2(x-width*.5,y)
	hud.draw_string(TITLE,origin+Vector2(1,3),s,1,width,size,Color("0c0c10"))
	hud.draw_string(TITLE,origin,s,1,width,size,Color(col))

func touch_buttons():
	for k in 9:
		var pressed=selected==k or touch.values().has(16<<k)
		var pos=button_pos(k)
		hud.draw_circle(pos,50,Color(Color("9a723d" if pressed else "101923"),opacity))
		hud.draw_arc(pos,50,0,TAU,36,Color("efd09eac"),2)
		label(tr("BTN"+str(k)),pos.x,pos.y+6,18)

func arena_name(i):
	return tr("TOWN" if i==4 else "ARENA"+str(i))

func clock_text():
	var seconds=int(DuelCore.io(9)/60.)
	return "%02d:%02d"%[int(seconds/60.),seconds%60]

func button(x,y,w,text,primary=true):
	var focus=Rect2(x,y,w,58).has_point(pointer)
	var fill="ffe0a5" if focus else "e7bd7d"
	box(x,y,w,58,fill if primary else "1d2b35e6")
	hud.draw_rect(Rect2(x+4,y+4,w-8,50),Color("644931b3" if primary else "d6bb8b99"),false,1.)
	label(text,x+w*.5,y+37,22,"101b24" if primary else "fff2ce",1,w-15)

func footer():
	box(0,633,1280,87,"081119ea")
	box(62,633,1156,1,"d7bc8d58")
	var q=tr("QUALITY"+str(quality)).trim_prefix("F2   ·   ")
	if touch_mode:
		label(q,195,684,22)
		label(tr("LAYOUT"),640,684,22)
		label("30 FPS" if battery else "60 FPS",1070,684,22)
	else:
		label(tr("NAVPAD" if gamepad else "NAV") if mode==0 else tr("PAD" if gamepad else "KEYS"),640 if mode else 365,682,16,"d7ddde",1 if mode else 0,1240 if mode else 606)
		if not mode:label("F2    ·    "+q,1058,682,17,"eac58a",2,316)

func home():
	Gallery.backdrop(hud,choice)
	Gallery.crest(hud,Vector2(85,63),25)
	label(tr("CAMPAIGN"),310,69,16,"ebcb95",0,370)
	box(1116,38,103,44,"06111ac9")
	label(tr("LANG"),1167,66,16)
	hud.draw_string(TITLE,Vector2(59,202),"SKJALDBORG",0,830,83,Gallery.IVORY)
	box(65,226,78,2,"e7bd7d")
	label("EIRIK    ×    "+RIVALS[rival].to_upper(),368,234,19,"f3dba8",0,410)
	hud.draw_string(TITLE,Vector2(65,326),arena_name(choice),0,760,42,Gallery.IVORY)
	button(65,361,295,tr("START"))
	button(382,361,300,tr("OPEN")+("" if touch_mode else "   ·   Y" if gamepad else "   ·   O"),false)
	for j in 2:
		var y=240+90*j
		box(810,y,405,82,"07121bee")
		box(810,y,3,82,"e7bd7d")
		var key="" if touch_mode else ["    LB","    RB"][j] if gamepad else ["    C","    V"][j]
		label(tr(["RIVAL","RANK"][j])+key,1012,y+25,15,"e7bd7d")
		var value=RIVALS[rival]+"  ·  "+tr("GEAR"+str(rival)) if j==0 else tr("TIER"+str(difficulty))
		label(value,1012,y+60,23)
		for side in [-1,1]:label("‹" if side<0 else "›",1012+side*174,y+54,36,"e7bd7d")
	label(tr("SELECT"),270,474,16,"efcd91",0,410)
	label("%02d    /    04"%(choice+1),1144,474,16,"efcd91",2,140)
	for j in 4:
		var x=65+j*291
		var rect=Rect2(x,490,275,113)
		var active=choice==j
		Gallery.art(hud,j,rect)
		Gallery.shade(hud,rect,Color("07131a10" if active else "07131a62"),Color("040c12fc"),true)
		hud.draw_rect(rect,Gallery.GOLD if active else Color("ead6af" if rect.has_point(pointer) else "b1c4ce60"),false,3. if active else 1.)
		if active:
			box(x+118,486,39,7,"ebc587")
		label(arena_name(j),x+138,581,20,"ffdfac" if active else "eef2ef",1,263)
	footer()

func panel():
	Gallery.shade(hud,Rect2(0,0,1280,720),Color("050e17ff"),Color("06101958"))
	Gallery.crest(hud,Vector2(92,103),28)
	label(arena_name(arena).to_upper(),350,111,20,"eac58a",0,412)
	var title=tr("PAUSE" if mode==2 else "WIN" if DuelCore.io(2)>0 else "LOSS")
	hud.draw_string(TITLE,Vector2(64,239),title,0,900,78,Gallery.IVORY)
	box(68,267,430,1,"cfa66c")
	label(tr("WINS")%town.tally() if exploring else tr("TIME")+"    "+clock_text(),318,317,23,"eac58a",0,500)
	label(tr("FIND" if not town.quest else "TASK" if town.tally()<4 else "REPORT" if not town.paid else "CHAMP") if exploring else tr("TIP") if mode==2 else "Eirik   %d     ×     %d   %s"%[DuelCore.io(2),DuelCore.io(12),enemy_name()],400,363,19,"d8e2e4",0,664)
	button(68,416,360,tr("RESUME" if mode==2 else "VILLAGE" if arena==4 else "AGAIN"))
	button(68,496,360,tr("ARENAS" if touch_mode or gamepad else "RETURN"),false)
	footer()

func draw_hud():
	if loading:
		Gallery.loading(hud,0 if destination==4 else destination,tr("LOADING")+"    ·    "+arena_name(destination))
		return
	if remapping:
		Gallery.backdrop(hud,choice)
		box(0,0,1280,720,"05111bbb")
		Gallery.crest(hud,Vector2(358,64),30)
		label(tr("SWAP"),364,149,21,"fff4da",1,700)
		button(147,220,430,tr("ALPHA")%int(opacity*100),false)
		button(147,398,430,tr("DONE"))
		touch_buttons()
		return
	if mode==0:home()
	elif mode==1 and exploring:town.draw_ui()
	elif mode==1:draw_scene_ui()
	else:panel()
	if quality_label>0 and mode==1:
		box(478,577,324,39,"09121cd9")
		label(tr("QUALITY"+str(quality)),640,603,17)

func draw_scene_ui():
	var gold="efbd72"
	Gallery.shade(hud,Rect2(0,0,1280,151),Color("040d15db"),Color("040d1500"),true)
	for i in 2:
		var x=59 if not i else 759
		var color="77d5ce" if not i else "ea865e"
		var hp=int(DuelCore.io(10*i+2))
		var side=2 if i else 0
		hud.draw_string(TITLE,Vector2(x,39),enemy_name() if i else "Eirik",side,462,26,Gallery.IVORY)
		label(str(hp),x+231,38,19,gold,2-side,462)
		for j in 4:
			var width=[462,462,226,226][j]
			var value=DuelCore.io(10*i+j+2)/(180. if j==0 else 100.)
			var left=x+(236 if j==3-i else 0) if j>1 else x
			var top=[48,67,77,77][j]
			var h=[14,6,4,4][j]
			box(left-1,top-1,width+2,h+2,"071017db")
			box(left+(width*(1-value) if i else 0),top,width*value,h,[color,"b6cd8d","ffcd72","ee6456"][j])
		for j in range(1,6):box(x+j*77,48,1,14,"10182077")
	Gallery.crest(hud,Vector2(640,32),21)
	label(clock_text(),640,78,20,"fff7e6")
	for j in 3:hud.draw_circle(Vector2(65+18*j,101),5,Color("97eaff" if DuelCore.io(26)>j else "1d2234"))
	box(120,98,94,6,"292e38")
	box(120,98,.94*DuelCore.io(27),6,gold)
	if mode==1:
		if debug_view:
			box(30,123,394,123,"0a1422db")
			label(tr("STATS") % [int(DuelCore.io(9)),Engine.get_frames_per_second(),camera.fov],225,147,16)
			label(tr("AISTATE") % [int(DuelCore.io(16)),int(DuelCore.io(17)),position_cache[0].distance_to(position_cache[1])],225,173,16)
			label(tr("DEBUGKEYS"),225,201,14)
			label(tr("DBG") % [int(frozen),int(immortal),Engine.time_scale],225,227,14)
			for i in 2:
				if int(DuelCore.io(i*10+6)) not in [1,2]:continue
				var verts=PackedVector2Array()
				for k in 49:
					var a=k*TAU/48.
					verts.append(camera.unproject_position(position_cache[i]+Vector3(cos(a),0,sin(a))*[1.68,2.18][i]))
				hud.draw_polyline(verts,Color("eac662"),2)
		if timer>0:
			box(475,116,330,46,"0a1422bd")
			label(tr("HIT"+str(notice)),640,147,23,gold)
		label(tr("AMMO")%int(DuelCore.io(32)),357,103,17,gold,1,150)
		if int(DuelCore.io(24))>1 and DuelCore.io(6) in [1.,2.]:
			label(tr("STRING")%int(DuelCore.io(24)),185,175,30,gold,1,320)
		if touch_mode:
			hud.draw_circle(origin,93,Color("111a2177"))
			hud.draw_arc(origin,93,0,TAU,48,Color("e7d1a970"),3)
			hud.draw_circle(origin+knob,41,Color("e7d1a9aa"))
			touch_buttons()
		else:
			Gallery.shade(hud,Rect2(0,626,1280,94),Color("06101700"),Color("061017f2"),true)
			label(tr("PAD" if gamepad else "KEYS"),640,701,17,"fff4d9",1,1260)
		return

func shutdown():
	if stage.wind.audio:stage.wind.audio.stop()
	set_physics_process(false)
	set_process_input(false)
	for channel in sounds.values():
		channel.stop()
	# Give the audio server time to retire playback objects before teardown.
	await get_tree().create_timer(.24,true,false,true).timeout
	get_tree().quit()

func set_quality(level):
	quality=level
	get_viewport().scaling_3d_scale=[.56,.75,1.,1.][level]
	stage.sun.shadow_enabled=level>0
	stage.grade.visible=true
	stage.shore.surfaces[0].set_shader_parameter("relief",level>=2)
	get_viewport().msaa_3d=Viewport.MSAA_2X if level==3 else Viewport.MSAA_DISABLED
	quality_label=110
	hud.queue_redraw()

func _process(_delta):
	if quality_label>0:
		quality_label-=1
		hud.queue_redraw()
