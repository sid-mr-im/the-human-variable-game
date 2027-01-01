extends Node
## The score runs through the scene changes. Only the two room tones crossfade.
var tracks := {}
var music: AudioStreamPlayer
var bed: AudioStreamPlayer
var outgoing: AudioStreamPlayer
var effects: AudioStreamPlayer
var steps: AudioStreamPlayer
var speech: AudioStreamPlayer
var phase := -1
var foot := 0.0
var level := 0.7
var target := -18.0
var active := false
const VOICE_APPROVED := false
var manifest := {}
var queue: Array[String] = []
var spoken := ""
var line_time := 0.0
var line_length := 0.0
var dialogue_level := 0.9


func _ready() -> void:
	for name: String in ["Music","Dialogue","Ambience","Effects"]:
		if AudioServer.get_bus_index(name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,name)
	for name: String in ["score","city","machine","phone","door","deck","step"]:
		var path := "res://audio/"+name+".mp3"
		if ResourceLoader.exists(path):
			tracks[name] = load(path)
	music = _player("Music",-25)
	bed = _player("Ambience",-23)
	outgoing = _player("Ambience",-65)
	effects = _player("Effects",-10)
	steps = _player("Effects",-16)
	speech = _player("Dialogue",0)
	if tracks.has("score"):
		music.stream = tracks.score.duplicate()
		music.stream.loop = true
	if VOICE_APPROVED and FileAccess.file_exists("res://audio/dialogue/manifest.json"):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://audio/dialogue/manifest.json"))
		if data is Dictionary:
			for entry: Dictionary in data.values():
				manifest[entry.text] = entry


func _player(bus: String, db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	player.volume_db = db
	add_child(player)
	return player


func change(stage: int) -> void:
	if stage == phase:
		return
	phase = stage
	var ambience := "machine" if stage in [1,3] else "city"
	if tracks.has(ambience) and bed.stream != tracks[ambience]:
		outgoing.stop()
		var previous := bed
		bed = outgoing
		outgoing = previous
		bed.stream = tracks[ambience]
		bed.stream.loop = true
		bed.volume_db = -60
		if active:
			bed.play()
	target = -15.0 if stage==4 else -19.0


func resume() -> void:
	if DisplayServer.get_name() == "headless" or active:
		return
	active = true
	for player in [music,outgoing,bed,effects,steps,speech]:
		player.stream_paused = false
	if music.stream and not music.playing:
		music.play()
	if bed.stream and not bed.playing:
		bed.play()


func suspend() -> void:
	active = false
	for player in [music,outgoing,bed,effects,steps,speech]:
		player.stream_paused = true


func cue(name: String) -> void:
	if active and tracks.has(name):
		effects.stream = tracks[name]
		effects.play()


func _words(line: String) -> String:
	return line.replace("’","'").replace("…",",").replace("6B","six B").replace("\n"," ").strip_edges()


func _dialogue(text: String) -> Array[String]:
	var result: Array[String] = []
	var parts := text.split("“")
	for index in range(1,parts.size()):
		var words := _words(parts[index].get_slice("”",0))
		if manifest.has(words):
			result.append(words)
	return result


func duration(text: String) -> float:
	if not VOICE_APPROVED: return 0.0
	var total := 0.0
	for words in _dialogue(text):
		total += float(manifest[words].duration)+0.22
	return total


func speak(text: String) -> void:
	stop_speech()
	if not VOICE_APPROVED: return
	queue = _dialogue(text)
	_next_line()


func stop_speech() -> void:
	queue.clear()
	speech.stop()
	spoken = ""


func _next_line() -> void:
	if queue.is_empty() or not active:
		spoken = ""
		return
	var words := queue.pop_front() as String
	var entry: Dictionary = manifest[words]
	if not ResourceLoader.exists(entry.asset):
		_next_line()
		return
	speech.stream = load(entry.asset)
	if not speech.stream:
		_next_line()
		return
	line_time = 0
	line_length = speech.stream.get_length()
	spoken = entry.speaker
	speech.play()


func update(delta: float, speed: float, _dialogue_active: bool) -> void:
	if not active:
		return
	if not spoken.is_empty():
		line_time += delta
		if not speech.playing and line_time >= line_length+0.1:
			_next_line()
	var duck := 12.0 if not spoken.is_empty() else 0.0
	music.volume_db = move_toward(music.volume_db,target-duck,delta*(70 if duck>0 else 12))
	bed.volume_db = move_toward(bed.volume_db,-32 if duck>0 else -23,delta*32)
	if outgoing.playing:
		outgoing.volume_db = move_toward(outgoing.volume_db,-60.0,delta*40.0)
		if outgoing.volume_db <= -59:
			outgoing.stop()
	foot += delta*speed
	if foot > lerpf(0.78,1.46,smoothstep(2.65,5.6,speed)) and tracks.has("step"):
		foot = 0
		steps.stream = tracks.step
		steps.pitch_scale = 1.02 if steps.pitch_scale<1.0 else 0.97
		steps.play()


func volume(value: float) -> void:
	level = value
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(value,0.0001)))


func dialogue_volume(value: float) -> void:
	dialogue_level = value
	speech.volume_db = linear_to_db(maxf(value,0.0001))


func _exit_tree() -> void:
	for player in [music,outgoing,bed,effects,steps,speech]:
		player.stop()
		player.stream = null
