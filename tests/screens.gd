extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	# Render each screen before benchmarking the same scene at all resolutions.
	var output = OS.get_environment("BV_CAPTURE")
	if output.is_empty():
		output = "user://"
	var game = load("res://Main.tscn").instantiate()
	root.add_child(game)
	for scene in ["title","play","map","battle","pause"]:
		match scene:
			"play": game.start()
			"map","pause": game.mode(scene)
			"battle":
				game.mode("play")
				game.pos = Vector2(15,25.3)
		for i in 6:
			await process_frame
		root.get_texture().get_image().save_png(output.path_join(scene)+".png")
	var key = InputEventKey.new()
	key.keycode = KEY_F8
	key.pressed = true
	game.mode("title")
	game._input(key)
	while game.state=="bench":
		await process_frame
	print("Benchmark ",game.bench)
	game.shutdown()
