extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var args=OS.get_cmdline_user_args()
	var path=args[0]
	DirAccess.make_dir_recursive_absolute(path)
	var d=load("res://duel.tscn").instantiate()
	root.add_child(d)
	d.toggle()
	d.set_physics_process(false)
	d.hud.hide()
	var index=0
	for shot in ["jump","kick","grab","spear","combo","guard","step"]:
		d.reset()
		for t in 90:
			var action=0
			match shot:
				"jump":
					action=1024|8 if t==1 else 1024|4 if t==23 else 8192 if t<23 else 1
				"kick","grab","combo":
					if t==1:action=256
					if t==14:action=512 if shot=="kick" else 2048 if shot=="grab" else 16
					if shot=="combo" and t>14 and t%5==0:action=16
				"spear":
					if t==7:action=4096
				"guard":action=1 if t<20 else 64
				"step":action=136 if t==4 else 256 if t==27 else 32 if t==34 else 0
			d.queued=action
			d._physics_process(0.)
			if t%3:continue
			if "side" in args:
				var focus=(d.position_cache[1]+d.position_cache[0])*.5+Vector3.UP
				d.camera.position=focus+Vector3(10.5,1.2,.8) if shot=="jump" else focus+Vector3(4.8,.55,.8)
				d.camera.look_at(focus)
				d.camera.fov=51
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(path+"/%03d.jpg"%index,.935)
			if t%15==0:print(shot," ",t," state ",DuelCore.io(6)," ",DuelCore.io(16)," health ",DuelCore.io(12))
			index+=1
	d.shutdown()
