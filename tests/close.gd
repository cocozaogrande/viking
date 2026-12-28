extends SceneTree
func _initialize():
	begin.call_deferred()
func begin():
	var d=load("res://duel.tscn").instantiate()
	root.add_child(d)
	d.toggle()
	for clip in d.sounds:d.play(clip)
	await create_timer(.08).timeout
	d.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
