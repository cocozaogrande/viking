extends Node3D
var stage=preload("res://stage.gd").new()
var camera=Camera3D.new()
var hud=Control.new()
var mode=0
var queued=0
var notice=0
var timer=0
var shake=0.
var sounds=[]
var position_cache=[Vector3.ZERO,Vector3.ZERO]
var facing=Vector3.FORWARD
var gamepad=false
var touch={}
var language="pt_BR"
var controls=[KEY_J,KEY_K,KEY_L,KEY_SPACE,KEY_SHIFT,KEY_F]
var pad=[JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_B,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_A]
var touch_mode=DisplayServer.is_touchscreen_available()

func _ready():
	TranslationServer.set_locale(language)
	add_child(stage)
	stage.build()
	add_child(camera)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.draw.connect(draw_hud)
	for n in 6:
		var player=AudioStreamPlayer.new()
		var wave=AudioStreamWAV.new()
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		wave.mix_rate=22050
		var data=PackedByteArray()
		data.resize(17640)
		for k in 8820:
			var t=k/22050.
			var pitch=[132,285,854,82,58,195][n]
			var v=sin(TAU*pitch*t*(1.0-.45*t))+randf_range(-.9,.9)+.52*sin(TAU*2.8*pitch*t)
			data.encode_s16(2*k,int(8300*v*exp(-t*(10 if n>=2 else 22))))
		wave.data=data
		player.stream=wave
		add_child(player)
		sounds.append(player)
	reset()

func reset():
	DuelCore.io(-1)
	queued=0
	timer=0
	shake=0
	facing=Vector3.FORWARD
	refresh(true)

func toggle():
	if mode in [0,3]:
		reset()
		mode=1
	else:
		mode=2 if mode==1 else 1
	hud.queue_redraw()

func _notification(what):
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
			for k in 6:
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
	if mode!=1:return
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
		sounds[event-1].play()
		shake=.049 if event in [1,2] else .125
	if DuelCore.io(2)<=0 or DuelCore.io(12)<=0:mode=3
	refresh(false)

func refresh(snap):
	var time=DuelCore.io(9)
	var pos=[Vector3(DuelCore.io(0),0,DuelCore.io(1)),Vector3(DuelCore.io(10),0,DuelCore.io(11))]
	for i in 2:
		stage.pose(i,pos[i],pos[1-i],int(DuelCore.io(i*10+6)),DuelCore.io(i*10+7),time,position_cache[i].distance_to(pos[i])>.009)
	position_cache=pos
	var dir=(pos[1]-pos[0]).normalized()
	facing=dir if snap else facing.lerp(dir,.3).normalized()
	var d=pos[0].distance_to(pos[1])
	var focus=pos[0].lerp(pos[1],.55)+Vector3.UP*1.05
	var boom=clampf(3.5+.55*d,3.5,12)
	camera.fov=lerpf(55,74,clampf((d-2)/12,0,1))+(6 if DuelCore.io(6)==5 else 0)
	camera.position=focus-facing.rotated(Vector3.UP,-.51)*boom+Vector3.UP*(1.14+.15*d)
	camera.look_at(focus)
	camera.h_offset=shake*sin(time*2)
	shake*=.77
	hud.queue_redraw()

func box(x,y,w,h,col):
	hud.draw_rect(Rect2(x,y,w,h),Color(col))

func label(s,x,y,size,col="fff2ce",align=HORIZONTAL_ALIGNMENT_CENTER,w=400):
	hud.draw_string(ThemeDB.fallback_font,Vector2(x-w*.5,y),s,align,w,size,Color(col))

func button_pos(k):
	return Vector2(1000+(k%3)*101,506+floor(k/3.)*102)

func draw_hud():
	var gold="efbd72"
	var dark="101820df"
	box(0,0,1280,96,"0b131dd5")
	for i in 2:
		var x=47+i*688
		label(["EIRIK","TORVALD"][i],x+249,33,23,"fff2ce",0 if not i else 2,498)
		for j in 4:
			var width=[498,498,240,240][j]
			var value=DuelCore.io(10*i+j+2)/100.
			var left=x+(258 if j==3-i else 0) if j>1 else x
			var top=[43,63,77,77][j]
			var h=[14,7,5,5][j]
			box(left,top,width,h,"43454a")
			box(left+(width*(1-value) if i else 0),top,width*value,h,["e6d9b1","59cbb1","ef933e","d04c37"][j])
		label(str(int(DuelCore.io(10*i+2))),x+249,31,16,gold,2 if not i else 0,490)
	hud.draw_colored_polygon(PackedVector2Array([Vector2(640,15),Vector2(652,31),Vector2(640,47),Vector2(628,31)]),Color(gold))
	label(tr("DUEL"),640,72,17)
	if mode==1:
		if timer>0:label(tr("HIT"+str(notice)),640,160,25,gold)
		if DuelCore.io(5)>=100 and (DuelCore.io(12)<25 or DuelCore.io(16)==7):
			label(tr("FINISH"),640,588,22)
		if touch_mode:
			hud.draw_circle(Vector2(155,551),105,Color("111a2177"))
			label("↑",155,498,32)
			label("←     →",155,561,32)
			label("↓",155,623,32)
			for k in 6:
				hud.draw_circle(button_pos(k),46,Color(dark))
				label(tr("BTN"+str(k)),button_pos(k).x,button_pos(k).y+5,14)
		else:
			box(0,656,1280,64,dark)
			label(tr("PAD" if gamepad else "KEYS"),640,695,18,"fff4d9",1,1260)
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
	label(tr("TAP" if touch_mode else "ENTER"),640,499,15)
	if not touch_mode:
		box(0,640,1280,80,dark)
		label(tr("KEYS"),640,672,18,"fff4d9",1,1260)
		label(tr("BARS"),640,703,16,gold,1,1260)
