extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var d=load("res://duel.tscn").instantiate()
	root.add_child(d)
	d.toggle()
	d.set_physics_process(false)
	await RenderingServer.frame_post_draw
	print("First draw ms ",Time.get_ticks_msec())
	for frame in 45:
		if frame==15:d.queued=1025
		d._physics_process(0.)
		await RenderingServer.frame_post_draw
		if frame in [10,25,44]:
			print("draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	d.shutdown()
