extends SceneTree
## Short windowed traversal sample. Deliberately excludes startup and image readback.

const Main := preload("res://scenes/world/main.tscn")
const SAMPLES := 360


func _initialize() -> void:
	_measure.call_deferred()


func _measure() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Requires a graphical display")
		quit(2)
		return
	var game := Main.instantiate()
	root.add_child(game)
	game.finish_opening()
	for i in 90:
		await RenderingServer.frame_post_draw
	var frame_times := PackedFloat64Array()
	var start := Time.get_ticks_usec()
	var previous := start
	var max_draws := 0
	for i in SAMPLES:
		game.player.pivot.rotation.y = 0.84*sin(i*TAU/SAMPLES)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		frame_times.append((now-previous)*0.001)
		previous = now
		max_draws = maxi(max_draws,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	frame_times.sort()
	var average := 1000000.0*SAMPLES / (previous-start)
	print("Viewport ",root.get_texture().get_size(),"  frames ",SAMPLES,"  mean fps %.1f" % average,
			"  median %.2f ms" % frame_times[SAMPLES/2],"  p95 %.2f ms" % frame_times[int(SAMPLES*0.95)],
			"  peak draws ",max_draws)
	quit()
