extends Node
## One music transport. Seeking changes the cue at a perspective cut.
var tracks := {}
var music: AudioStreamPlayer
var outgoing: AudioStreamPlayer
var last_position := 0.0
var quiet_seconds := 0.0
var recovered := false
var bed: AudioStreamPlayer
var effects: AudioStreamPlayer
var steps: AudioStreamPlayer
var phase := -1
var foot := 0.0
var level := 0.7
var target := -18.0
var active := false


func _ready() -> void:
	for name: String in ["score","city","machine","phone","door","deck","step"]:
		var path := "res://audio/"+name+".mp3"
		if ResourceLoader.exists(path):
			tracks[name] = load(path)
	music = _player(-25)
	outgoing = _player(-65)
	bed = _player(-23)
	effects = _player(-10)
	steps = _player(-16)
	if tracks.has("score"):
		music.stream = tracks.score.duplicate()
		music.stream.loop = true
		music.stream.loop_offset = 0.0


func _player(db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.volume_db = db
	add_child(player)
	return player


func change(stage: int) -> void:
	if stage == phase:
		return
	phase = stage
	var interior := stage in [1,3]
	var ambience := "machine" if interior else "city"
	if tracks.has(ambience) and bed.stream != tracks[ambience]:
		bed.stream = tracks[ambience]
		bed.stream.loop = true
		if active:
			bed.play()
	if music.stream:
		var offset := 32.0 if stage==4 else (16.0 if interior else 0.0)
		if active and music.playing:
			outgoing.stop()
			var previous := music
			music = outgoing
			outgoing = previous
			music.stream = tracks.score.duplicate()
			music.stream.loop = true
			music.volume_db = -54.0
		music.stream.loop_offset = offset
		if active:
			music.play(offset)
		quiet_seconds = 0.0
		recovered = false
	target = -15.0 if stage==4 else -20.0


func resume() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if active:
		return
	active = true
	quiet_seconds = 0.0
	recovered = false
	for player in [music,outgoing,bed,effects,steps]:
		player.stream_paused = false
	if music.stream and not music.playing:
		music.play(music.stream.loop_offset)
	if bed.stream and not bed.playing:
		bed.play()


func suspend() -> void:
	active = false
	for player in [music,outgoing,bed,effects,steps]:
		player.stream_paused = true


func cue(name: String) -> void:
	if active and tracks.has(name):
		effects.stream = tracks[name]
		effects.play()


func update(delta: float, speed: float, dialogue: bool) -> void:
	if not active:
		return
	music.volume_db = move_toward(music.volume_db,target-7.0 if dialogue else target,delta*19)
	if outgoing.playing:
		outgoing.volume_db = move_toward(outgoing.volume_db,-60.0,delta*48.0)
		if outgoing.volume_db <= -59:
			outgoing.stop()
	if OS.has_feature("web") and music.stream and not recovered:
		var position := music.get_playback_position()
		quiet_seconds = quiet_seconds+delta if is_equal_approx(position,last_position) else 0.0
		last_position = position
		if quiet_seconds>2.0:
			# A suspended or interrupted driver gets one restart per cue.
			music.play(maxf(position,music.stream.loop_offset))
			recovered = true
	if music.playing and phase != 4:
		var end := 32.0 if phase in [1,3] else 16.0
		if music.get_playback_position() >= end:
			music.seek(music.stream.loop_offset)
	foot += delta*speed
	if foot > lerpf(0.78,1.46,smoothstep(2.65,5.6,speed)) and tracks.has("step"):
		foot = 0
		steps.stream = tracks.step
		steps.pitch_scale = 1.02 if steps.pitch_scale<1.0 else 0.97
		steps.play()


func volume(value: float) -> void:
	level = value
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(value,0.0001)))


func _exit_tree() -> void:
	for player in [music,outgoing,bed,effects,steps]:
		player.stop()
		player.stream = null
