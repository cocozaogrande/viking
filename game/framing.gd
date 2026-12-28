extends Camera3D
var facing=Vector3.FORWARD
var boom=4.0
var focus=Vector3.ZERO

func frame(pos,snap,charging,execution,shake):
	var flat=pos[1]-pos[0]
	flat.y=0.
	var dir=flat.normalized()
	facing=dir if snap else facing.lerp(dir,.39).normalized()
	var d=flat.length()
	var center=pos[0].lerp(pos[1],.55)+Vector3.UP*.99
	focus=center if snap else focus.lerp(center,.56)
	var reach=clampf(3.28+.62*d,3.85,13.5)+abs(pos[0].y-pos[1].y)*.8
	boom=reach if snap else lerpf(boom,reach,.45 if reach>boom else .16)
	var desired=lerpf(49.,71.,clampf((d-2.)/12.,0.,1.))+(7 if charging else 0)
	fov=desired if snap else lerpf(fov,desired,.29)
	var yaw=lerpf(1.16,.54,smoothstep(1.,4.,d))
	var rise=.89+.141*d
	if execution>0:
		yaw+=.89*sin(PI*execution)
		rise-=.88*sin(PI*execution)
	position=focus-facing.rotated(Vector3.UP,-yaw)*boom+Vector3.UP*rise
	look_at(focus)
	h_offset=shake
	# Back off to contain both body envelopes, including jumps.
	var dims=get_viewport().get_visible_rect().size
	var safe=Rect2(dims*.084,dims*.832)
	for pass_index in 6:
		var valid=true
		for p in pos:
			for y in [0.,2.13]:
				for dx in [-.36,.36]:
					var pt=p+Vector3.UP*y+global_basis.x*dx
					if is_position_behind(pt) or not safe.has_point(unproject_position(pt)):
						valid=false
		if valid:break
		position+=global_basis.z*.32
