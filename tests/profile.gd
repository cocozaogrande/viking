extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var d=load("res://duel.tscn").instantiate()
	root.add_child(d)
	d.toggle()
	d.set_physics_process(false)
	var samples=[]
	var last=Time.get_ticks_usec()
	for i in 210:
		if i==30:d.queued=1025
		if i%22==1:d.queued=16
		d._physics_process(0.)
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		if i>=30:samples.append(now-last)
		last=now
	samples.sort()
	for pct in [50,95,99]:
		var idx=ceili(samples.size()*pct/100.)
		print("p%d %.3f ms %.2f FPS" % [pct,samples[idx-1]*.001,1000000./samples[-idx]])
	d.shutdown()
