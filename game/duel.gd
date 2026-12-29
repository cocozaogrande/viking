extends Node3D
const RIVALS=preload("res://rivals.png")
const TITLE=preload("res://fonts/Cinzel.ttf")
var stage=preload("res://stage.gd").new()
var camera=preload("res://framing.gd").new()
var hud=Control.new()
var mode=0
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
var language="pt_BR"
var controls=[KEY_J,KEY_K,KEY_L,KEY_Q,KEY_SHIFT,KEY_F,KEY_SPACE]
var pad=[JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_B,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_A]
var touch_mode=DisplayServer.is_touchscreen_available()

func _ready():
	get_tree().auto_accept_quit=false
	TranslationServer.set_locale(language)
	add_child(stage)
	stage.build()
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
	DuelCore.io(-1)
	immortal=false
	frozen=false
	single_step=false
	Engine.time_scale=1.
	touch.clear()
	queued=0
	timer=0
	sparks=0
	last_step=0
	last_tick=-1
	shake=0
	refresh(true)

func toggle():
	if mode in [0,3]:
		if not stage.wind.audio:stage.wind.start_air()
		reset()
		mode=1
	else:
		mode=2 if mode==1 else 1
	hud.queue_redraw()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode==1:
		mode=2
		touch.clear()
		queued=0
		hud.queue_redraw()

func _input(e):
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		touch_mode=true
		if e is InputEventScreenTouch and not e.pressed:
			touch.erase(e.index)
			return
		if mode!=1:
			if e is InputEventScreenTouch: toggle()
			return
		var pt=e.position
		if pt.y<110 and e is InputEventScreenTouch:
			toggle()
			return
		touch[e.index]=0
		if pt.x<550:
			var dir=pt-Vector2(155,551)
			touch[e.index]=(1 if dir.y<-32 else 2 if dir.y>32 else 0)|(4 if dir.x<-32 else 8 if dir.x>32 else 0)
		else:
			for k in 7:
				if pt.distance_to(button_pos(k))<50:
					touch[e.index]=16<<k
					if e is InputEventScreenTouch: queued|=16<<k
		return
	if e is InputEventMouseButton and e.pressed and e.device!=-1:
		if mode!=1: toggle()
		elif e.button_index==1: queued|=16
		elif e.button_index==2: queued|=32
	if e is InputEventKey and e.pressed and not e.echo:
		gamepad=false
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
				KEY_F8:reset()
			hud.queue_redraw()
		if e.keycode==KEY_TAB:
			language="en_US" if language=="pt_BR" else "pt_BR"
			TranslationServer.set_locale(language)
			hud.queue_redraw()
		if e.keycode in [KEY_ENTER,KEY_P,KEY_ESCAPE]: toggle()
		if mode==1 and e.keycode in controls: queued|=16<<controls.find(e.keycode)
	if e is InputEventJoypadButton and e.pressed:
		gamepad=true
		if e.button_index==JOY_BUTTON_START or (mode!=1 and e.button_index==JOY_BUTTON_A): toggle()
		elif mode==1 and e.button_index in pad: queued|=16<<pad.find(e.button_index)

func _physics_process(_delta):
	if mode!=1 or (frozen and not single_step):return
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
	for bits in touch.values():keys|=bits&79
	var event=int(DuelCore.io(100+keys))
	if timer>0:timer-=1
	if event:
		notice=event
		timer=34
		var clip=["cut","wood","steel","axe","break","axe","dash"][event-1]
		play(clip,.81 if DuelCore.io(28)==1 else 1.09)
		if event==6:play("break",.79)
		sparks=12 if event!=7 else 0
		cue=position_cache[0].lerp(position_cache[1],.5)+Vector3.UP*1.26
		shake=.049 if event in [1,2] else .125
	if DuelCore.io(2)<=0 or DuelCore.io(12)<=0:mode=3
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
			if last_air[i] and not air:play("stride",.91,-4)
			if state in [1,2,8] and frame==(34 if state==8 else [[5,14],[13,25]][i][state-1]):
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
	var execution=0.
	for i in 2:
		if DuelCore.io(6+i*10)==8:execution=DuelCore.io(7+i*10)/52.
	camera.frame(pos,snap,DuelCore.io(6)==5,execution,shake*sin(time*2))
	shake*=.77
	hud.queue_redraw()

func box(x,y,w,h,col):
	hud.draw_rect(Rect2(x,y,w,h),Color(col))

func label(s,x,y,size,col="fff2ce",align=HORIZONTAL_ALIGNMENT_CENTER,w=400):
	hud.draw_string(ThemeDB.fallback_font,Vector2(x-w*.5,y),s,align,w,size,Color(col))

func button_pos(k):
	if k==6:return Vector2(893,608)
	return Vector2(1000+(k%3)*101,506+floor(k/3.)*102)

func heading(s,x,y,size,col,width):
	var origin=Vector2(x-width*.5,y)
	hud.draw_string(TITLE,origin+Vector2(1,3),s,1,width,size,Color("0c0c10"))
	hud.draw_string(TITLE,origin,s,1,width,size,Color(col))

func draw_hud():
	draw_scene_ui()
	if quality_label>0:
		box(470,608,340,41,"131a23eb")
		label(tr("QUALITY"+str(quality)),640,636,18)

func draw_scene_ui():
	var gold="efbd72"
	var dark="101820df"
	if mode==0:
		hud.draw_texture_rect(RIVALS,Rect2(0,0,1280,720),false)
		for k in 140:
			hud.draw_rect(Rect2(0,720-k*2,1280,2),Color(.02,.035,.06,.94*(1.-k/140.)))
		label(tr("FJORD"),640,208,17,gold)
		heading("SKJALDBORG",640,306,65,"fff4da",640)
		heading("Eirik   ×   Torvald",640,352,24,gold,500)
		box(503,492,274,59,gold)
		box(506,495,268,53,"17141a")
		label(tr("START"),640,529,22,"ffdda3")
		label(tr("TAP" if touch_mode else "ENTER"),640,583,16,"fff4da",1,820)
		if not touch_mode:label(tr("PAD" if gamepad else "KEYS"),640,680,18,"fff4d9",1,1260)
		return
	for i in 2:
		var x=109+i*604
		var edge=22 if not i else 1170
		box(x-6,18,470,66,"0b101acd")
		box(edge,12,88,83,gold)
		hud.draw_texture_rect_region(RIVALS,Rect2(edge+2,14,84,79),Rect2(148 if not i else 1075,163,471,444))
		heading(["Eirik","Torvald"][i],x+63 if not i else x+394,42,22,"fff2ce",145)
		for j in 4:
			var width=[456,456,222,222][j]
			var value=DuelCore.io(10*i+j+2)/100.
			var left=x+(234 if j==3-i else 0) if j>1 else x
			var top=[48,65,75,75][j]
			var h=[14,6,5,5][j]
			box(left,top,width,h,"43454a")
			var shade="73dbf5" if not i else "ef7252"
			box(left+(width*(1-value) if i else 0),top,width*value,h,[shade,"8ecc84","ffcb58","ec4853"][j])
		label(str(int(DuelCore.io(10*i+2))),x+228,40,17,gold,2 if not i else 0,454)
	label(tr("DUEL"),640,51,16,gold)
	for j in 3:
		hud.draw_circle(Vector2(122+18*j,94),6,Color("97eaff" if DuelCore.io(26)>j else "1d2234"))
	box(177,91,94,6,"292e38")
	box(177,91,.94*DuelCore.io(27),6,gold)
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
		if DuelCore.io(5)>=100 and (DuelCore.io(12)<25 or DuelCore.io(16)==7):
			label(tr("FINISH"),640,588,22)
		if touch_mode:
			hud.draw_circle(Vector2(155,551),105,Color("111a2177"))
			label("↑",155,498,32)
			label("←     →",155,561,32)
			label("↓",155,623,32)
			for k in 7:
				hud.draw_circle(button_pos(k),46,Color(dark))
				label(tr("BTN"+str(k)),button_pos(k).x,button_pos(k).y+5,14)
		else:
			box(0,668,1280,52,"0b1119bd")
			label(tr("PAD" if gamepad else "KEYS"),640,701,17,"fff4d9",1,1260)
		return
	box(0,96,1280,624,"06101d47")
	box(303,218,674,300,"0a151dec")
	box(303,218,674,3,gold)
	box(303,515,674,3,gold)
	label(tr("FJORD"),640,270,18,gold)
	var title="SKJALDBORG" if mode==0 else tr("PAUSE" if mode==2 else "WIN" if DuelCore.io(2)>0 else "LOSS")
	label(title,640,338,53,"fff4db",1,650)
	label(tr("TIP"),640,381,18,"e2dfce",1,660)
	box(433,411,414,60,gold)
	label(tr("START" if mode==0 else "AGAIN" if mode==3 else "RESUME"),640,449,22,"19232c")
	label(tr("TAP" if touch_mode else "ENTER"),640,499,15,"fff4da",1,640)
	if not touch_mode:
		box(0,640,1280,80,dark)
		label(tr("KEYS"),640,672,18,"fff4d9",1,1260)
		label(tr("BARS"),640,703,16,gold,1,1260)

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
	stage.grade.visible=level>=2
	stage.shore.surfaces[0].set_shader_parameter("relief",level>=2)
	get_viewport().msaa_3d=Viewport.MSAA_2X if level==3 else Viewport.MSAA_DISABLED
	quality_label=110
	hud.queue_redraw()

func _process(_delta):
	if quality_label>0:
		quality_label-=1
		hud.queue_redraw()
