extends SceneTree
const Bell := preload("res://scripts/architect/bell.gd")
const Sound := preload("res://scripts/core/soundscape.gd")
var cue_sheet := {}
var mix := Sound.new()
func record(scene: String,who: String, words: String) -> void:
	if who.is_empty() or words.is_empty(): return
	var key := scene+"\t"+who+"\t"+words.replace("\n"," ")
	if cue_sheet.has(key): return
	var lines := mix._dialogue("“"+words+"”")
	cue_sheet[key] = "subtitle"
	if lines.size()==1 and ResourceLoader.exists(mix.manifest[lines[0]].asset):
		cue_sheet[key] = mix.manifest[lines[0]].asset

func _initialize() -> void:
	root.add_child(mix)
	call_deferred("sample")

func sample() -> void:
	var random := RandomNumberGenerator.new()
	random.seed=9009
	for i in 3200:
		var s := Bell.new()
		s.page()
		while s.scene!="end" and s.logbook.size()<105:
			var interact := s.checks()
			if interact.is_empty():
				for clip: Array in s.prelude(): record(s.scene,clip[0],clip[1])
				if s.scene!="credits": record(s.scene,s.speaker,s.line)
			else:
				var beat := s.inspection_text()
				record(s.scene,beat[0],beat[1])
			var keys := s.choices.keys() if interact.is_empty() else interact.keys()
			s.play(keys[random.randi_range(0,keys.size()-1)])
	var report := FileAccess.open("res://docs/VOICE_009.tsv",FileAccess.WRITE)
	report.store_line("scene\tspeaker\ttext\tasset")
	var voices := 0
	var items := cue_sheet.keys()
	items.sort()
	for row: String in items:
		report.store_line(row+"\t"+cue_sheet[row])
		if cue_sheet[row]!="subtitle": voices+=1
	print("Voiced variants ",voices," / ",items.size()," sampled cues including thoughts")
	quit()
