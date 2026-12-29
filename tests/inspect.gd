extends SceneTree
const Shots=preload("bookmarks.gd")
func _initialize():
	run.call_deferred()

func run():
	var path=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(path)
	var d=load("res://duel.tscn").instantiate()
	root.add_child(d)
	d.set_physics_process(false)
	d.toggle()
	d.hud.hide()
	var s=d.stage
	s.grade.hide()
	s.env.fog_enabled=false
	s.sun.hide()
	var views=["sky_fill","albedo","roughness","normal","ao"]
	for mode in 5:
		for mat in s.shore.surfaces:mat.set_shader_parameter("inspection",mode)
		if mode:
			s.env.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED
			s.env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
			s.env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
			s.env.tonemap_exposure=1.
		for key in ["face","mid","soil"]:
			var v=Shots.VIEWS[key]
			d.camera.position=v[0]
			d.camera.look_at(v[1])
			d.camera.fov=v[2]
			for j in 3:await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(path+"/"+views[mode]+"_"+key+".jpg",.97)
	d.shutdown()
