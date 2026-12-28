extends SceneTree
# Run from tests with --script ../tests/capture.gd and --write-movie.
var duel
var t=0
var turns=0
func _initialize():
	start.call_deferred()

func start():
	duel=load("res://duel.tscn").instantiate()
	root.add_child(duel)
	duel.set_physics_process(false)

func _physics_process(_delta):
	if not duel or not duel.is_inside_tree():return false
	if t==720:
		t+=1
		duel.shutdown()
		return false
	if t>720:return false
	t+=1
	if t<48:return false
	if t==48:duel.toggle()
	if duel.mode==3:
		turns+=1
		if turns==54:
			duel.toggle()
			turns=0
		return t>720
	var k=t-48
	var bits=0
	if k==8:bits=1024+8
	if k>9 and k<21:bits=8
	if k==53:bits=1024+1
	if k>53 and k<73:bits=1
	if k==77:bits=16
	if k>88:
		var dist=duel.position_cache[0].distance_to(duel.position_cache[1])
		var f=int(DuelCore.io(17))
		var action=int(DuelCore.io(16))
		var can_parry=(action==1 and f>=11 and f<20) or (action==2 and f>=23 and f<33)
		if dist>2.68:bits=256 if k%19==0 else 1
		elif can_parry:bits=64
		elif k%210<27:bits=8
		elif k%210==27:bits=4+128
		elif DuelCore.io(5)==100 and DuelCore.io(12)<25:bits=512
		elif k%13==0:bits=32 if k%3==0 else 16
		elif dist>1.5:bits=1
	duel.queued=bits
	duel._physics_process(0)
	return t>720
