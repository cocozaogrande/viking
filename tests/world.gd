extends SceneTree
var game
func _initialize():call_deferred("run")
func snap(title):
	await RenderingServer.frame_post_draw
	print(title," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if OS.get_cmdline_user_args().size():root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0]+"/"+title+".jpg",.93)
func run():
	game=load("res://duel.gd").new()
	game.town_file="user://qa-town-%s.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	await snap("Home")
	await game.launch(true)
	var t=game.town
	assert(game.exploring and t.residents.size()==12)
	t.pos=Vector3(0,0,5.3)
	t.yaw=0.
	game.camera.orbit=0
	t.step(0)
	await snap("Village")
	t.step(16)
	assert(t.talking and t.near_id==0)
	await snap("Talk")
	t.step(512)
	assert(not game.exploring and game.rival==1)
	await snap("Duel")
	t.finish(true)
	var coins=t.silver
	t.finish(true)
	assert(coins==t.silver)
	game.mode=3
	await game.launch()
	assert(game.exploring)
	game.camera.orbit=PI
	for i in 295:t.step(1)
	assert(t.pos.z>34)
	await snap("Port")
	for i in 200:t.step(1)
	assert(t.pos.z<=50)
	for i in t.places.size():
		assert(t.clear_at(t.places[i]),str(i))
	for i in [1,2,3]:
		t.target=i
		t.finish(true)
	t.pos=Vector3(0,0,5.3)
	t.step(16)
	assert(t.paid and t.silver==90)
	t.step(16)
	t.step(16)
	assert(t.silver==90)
	game.home_menu()
	game.choice=3
	game.rival=3
	await game.launch()
	assert(game.arena==3 and game.stage.actors[1].rival==3)
	await snap("Ketil")
	game.home_menu()
	await game.launch(true)
	assert(game.town.paid and game.town.tally()==4 and game.town.silver==90)
	print("PASS town, talk, spar, first reward, return, harbor, boundary, arena")
	DirAccess.remove_absolute(game.town_file)
	game.shutdown()
