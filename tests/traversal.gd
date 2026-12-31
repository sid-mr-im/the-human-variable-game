extends SceneTree
## Compare startup, sweep and gameplay separately. No frame readback in measured segments.
var game
var samples := PackedFloat64Array()
var peak_draws := 0
var peak_vram := 0.0
var previous := 0


func _initialize() -> void:
	_measure.call_deferred()


func _measure() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	var start := Time.get_ticks_usec()
	game = load("res://scenes/world/main.tscn").instantiate()
	root.add_child(game)
	game.finish_opening()
	game._capture(true)
	print("Scene load + ready %.1f ms" % ((Time.get_ticks_usec()-start)*0.001))
	await RenderingServer.frame_post_draw
	print("First draw %.1f ms " % ((Time.get_ticks_usec()-start)*0.001),root.get_texture().get_size())
	for i in 90:
		await RenderingServer.frame_post_draw
	previous = Time.get_ticks_usec()
	for i in 360:
		game.player.pivot.rotation.y = 0.84*sin(i*TAU/360)
		await RenderingServer.frame_post_draw
		_sample()
	_report("sweep")
	game.player.pivot.rotation.y = 0
	game._capture(true) # Windows may release capture during initial window creation.
	previous = Time.get_ticks_usec()
	Input.action_press("forward")
	var began := previous
	var entered := false
	var ran := false
	var resumed := false
	while true:
		var t := (Time.get_ticks_usec()-began)*0.000001
		if not ran and t>0.89:
			Input.action_press("run")
			ran = true
		if not entered and game.can_interact():
			Input.action_release("run")
			Input.action_release("forward")
			game._open_relay()
			entered = true
		if entered and not resumed and t>2.75:
			game._close_relay()
			resumed = true
		if resumed:
			game.player.pivot.rotation.y = smoothstep(2.75,6.4,t)*TAU
		await RenderingServer.frame_post_draw
		_sample()
		if t>=6.5: break
	if not entered: print("Missed relay at ",game.player.position," yaw ",game.player.pivot.rotation," captured ",game.captured)
	_report("walk/run/relay/orbit")
	print("Relay entered and closed ",entered and resumed)
	quit(0 if resumed else 1)


func _sample() -> void:
	var now := Time.get_ticks_usec()
	samples.append((now-previous)*0.001)
	previous = now
	peak_draws = maxi(peak_draws,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	peak_vram = maxf(peak_vram,Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0)


func _report(label: String) -> void:
	samples.sort()
	var n := samples.size()
	var total := 0.0
	for ms in samples: total += ms
	print(label," n=",n," fps %.1f p50 %.2f p95 %.2f p99 %.2f max %.2f ms" % [
			1000*n/total,samples[n/2],samples[int(n*0.95)],samples[int(n*0.99)],samples[-1]],
			" peak draws ",peak_draws," video MiB %.1f" % peak_vram)
	samples.clear()
	peak_draws = 0
	peak_vram = 0.0
