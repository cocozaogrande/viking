extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var dir=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dir)
	for i in [1,2,3,0]:
		var d=load("res://duel.tscn").instantiate()
		d.arena=i
		root.add_child(d)
		d.set_physics_process(false)
		d.toggle()
		for j in 9:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(dir+"/fight%d.jpg"%i,.96)
		print("Arena ",i," ",d.stage.ledges)
		d.stage.wind.audio.stop()
		await create_timer(.25).timeout
		d.queue_free()
		await process_frame
	quit()
