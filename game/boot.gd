extends Node3D

# P0 scene wiring and opt-in verification only.
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--smoke" not in args:
		TranslationServer.set_locale("pt_BR")
		for child in get_children():child.hide()
		var panel=Control.new()
		add_child(panel)
		panel.draw.connect(func():preload("res://gallery.gd").loading(panel,1,tr("LOADING")))
		prepare.call_deferred()
		return
	var locale := "en_US" if "--en" in args else "pt_BR"
	TranslationServer.set_locale(locale)
	if not GDExtensionManager.is_extension_loaded("res://core.gdextension"):
		push_error("Native extension unavailable")
		get_tree().quit(1)
		return
	if "--smoke" not in args:
		return
	var expected := "Startup test" if locale == "en_US" else "Teste de inicialização"
	if tr("BOOT") != expected or tr("EXIT") == "EXIT" or Engine.physics_ticks_per_second != 60:
		get_tree().quit(2)
		return
	if "--capture" in args:
		await capture()
		if capture_failed:
			get_tree().quit(3)
			return
	print("PASS P0 ", locale, " native, locale, 60 Hz")
	get_tree().quit()

var capture_failed := false

func capture() -> void:
	for i in 30:
		await RenderingServer.frame_post_draw
	var samples: Array[int] = []
	var previous := Time.get_ticks_usec()
	for i in 180:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples.append(now - previous)
		previous = now
	samples.sort()
	for percentile in [50, 95, 99]:
		var rank := ceili(samples.size() * percentile / 100.0)
		print("p%d %.3f ms %.2f FPS" % [percentile, samples[rank - 1] / 1000.0, 1000000.0 / samples[-rank]])
	var frame := get_viewport().get_texture().get_image()
	capture_failed = frame.save_png("user://boot.png") != OK
	print(ProjectSettings.globalize_path("user://boot.png"))

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()

func prepare():
	await RenderingServer.frame_post_draw
	get_tree().change_scene_to_file("res://duel.tscn")
