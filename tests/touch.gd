extends SceneTree
func _initialize():
	run.call_deferred()
func press(d,idx,where,down=true):
	var e=InputEventScreenTouch.new()
	e.pressed=down
	e.index=idx
	e.position=where
	d._input(e)
func run():
	var d=load("res://duel.tscn").instantiate()
	d.checkpoint="user://test-fjord4.bin"
	root.add_child(d)
	d.set_physics_process(false)
	d.touch_mode=true
	d.toggle()
	press(d,0,Vector2(150,550))
	var drag=InputEventScreenDrag.new()
	drag.index=0
	drag.position=Vector2(247,550)
	d._input(drag)
	press(d,1,d.button_pos(6))
	for f in 12:d._physics_process(0.)
	# Allow the audio server to start queued sounds before switching focus.
	await create_timer(.09).timeout
	assert(DuelCore.io(20)>1. and DuelCore.io(0)>.5)
	press(d,1,d.button_pos(6),false)
	assert(d.thumb==0 and d.touch.size()==1)
	var y=DuelCore.io(20)
	d.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(d.mode==2 and d.touch.is_empty())
	d.reset()
	d.restore()
	assert(d.mode==2 and DuelCore.io(20)==y and DuelCore.io(9)==12)
	DirAccess.remove_absolute(d.checkpoint)
	d.remapping=true
	press(d,0,d.button_pos(0))
	press(d,0,d.button_pos(7))
	assert(d.layout[0]==7 and d.layout[7]==0)
	d.remapping=false
	d.toggle()
	d.hud.queue_redraw()
	if OS.get_cmdline_user_args().size():
		for j in 4:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	print("PASS simultaneous movement and jump, release, focus loss, checkpoint replay and button swap")
	d.shutdown()
