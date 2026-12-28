extends SceneTree
const VIEWS = {
	"wide":[Vector3(5.5,3.1,7.54),Vector3(0,1.62,0),59.],
	"mid":[Vector3(3.12,1.81,3.84),Vector3(0,1.,0),48.],
	"face":[Vector3(-.52,1.61,1.08),Vector3(0,1.49,2),31.],
	"soil":[Vector3(-.44,.42,2.86),Vector3(.07,.037,2.02),43.],
	"rim":[Vector3(2.1,1.05,-4.9),Vector3(0,1.24,-1.2),49.],
	"shade":[Vector3(2.26,.72,-.29),Vector3(4.55,.43,1.48),45.],
	"motion":[Vector3(3.51,1.26,1.27),Vector3(0,1.08,0),54.]
}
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
	var c=d.camera
	var samples=FileAccess.open(path+"/time.csv",FileAccess.WRITE)
	samples.store_line("bookmark,frame,us")
	var clips="clips" in OS.get_cmdline_user_args()
	var cloud="cloud" in OS.get_cmdline_user_args()
	if cloud:d.stage.overcast(true)
	if "low" in OS.get_cmdline_user_args():d.set_quality(0)
	for key in VIEWS:
		var v=VIEWS[key]
		c.position=v[0]
		c.look_at(v[1])
		c.fov=v[2]
		for j in 4:await RenderingServer.frame_post_draw
		var last=Time.get_ticks_usec()
		for j in 12:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			samples.store_line("%s,%d,%d"%[key,j,now-last])
			last=now
		root.get_texture().get_image().save_jpg(path+"/"+key+".jpg",.96)
		if clips:
			for t in 24:
				if key=="motion":
					for k in 3:
						d.queued=256 if t==0 else 16 if t in [4,10,18] else 1
						d._physics_process(0.)
					c.position=v[0]
					c.look_at(v[1])
					c.fov=v[2]
				else:
					for i in 2:
						d.stage.pose(i,d.position_cache[i],d.position_cache[1-i],0,0,t*3,0,0)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg(path+"/%s%02d.jpg"%[key,t],.92)
	samples.close()
	d.shutdown()
