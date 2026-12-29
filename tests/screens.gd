extends SceneTree
var dir
func _initialize():
	run.call_deferred()

func shot(name):
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(dir+"/"+name+".jpg",.96)

func run():
	dir=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dir)
	var d=load("res://duel.tscn").instantiate()
	root.add_child(d)
	d.set_physics_process(false)
	await shot("menu")
	for i in [1,2,3,0]:
		d.click_menu(Vector2(130+291*i,532))
		assert(d.choice==i)
		d.click_menu(Vector2(139,393))
		await RenderingServer.frame_post_draw
		if i==1:root.get_texture().get_image().save_jpg(dir+"/load.jpg",.95)
		while d.loading:await process_frame
		assert(d.mode==1 and d.arena==i)
		await shot("fight%d"%i)
		d.queued=4096
		for j in 25:d._physics_process(0.)
		assert(DuelCore.io(32)==2 and DuelCore.io(12)==156)
		d.toggle()
		if i==2:await shot("pause")
		if i==3:
			d.toggle()
			for j in 4500:
				if d.mode==3:break
				d._physics_process(0.)
			assert(d.mode==3)
			await shot("result")
		d.click_menu(Vector2(145,511))
		assert(d.mode==0)
		print("PASS arena ",i)
	d.touch_mode=true
	d.switch_language()
	await shot("en")
	d.click_menu(Vector2(640,670))
	await shot("controls")
	d.shutdown()
