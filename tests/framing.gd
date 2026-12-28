extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var cam=load("res://framing.gd").new()
	root.add_child(cam)
	seed(14588)
	var bad=0
	var dims=root.get_visible_rect().size
	var margin=Rect2(dims*.08,dims*.84)
	for i in 500:
		var p=Vector3(randf_range(-7,7),randf_range(0,2.15),randf_range(-7,7))
		var offset=Vector3.FORWARD.rotated(Vector3.UP,TAU*i/500.)*randf_range(1.16,16)
		var target=p+offset
		target.y=randf_range(0,2.15)
		cam.frame([p,target],true,i%3==0,0.,.07)
		var valid=cam.position.y>.25
		for pt in [p,target]:
			for x in [-.36,.36]:
				for y in [0.,2.13]:
					if not margin.has_point(cam.unproject_position(pt+cam.global_basis.x*x+Vector3.UP*y)):
						valid=false
		if not valid:bad+=1
	print("Camera static envelope checks: ",500-bad,"/500")
	quit(1 if bad else 0)
