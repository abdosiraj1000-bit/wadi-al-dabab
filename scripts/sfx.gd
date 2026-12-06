class_name Sfx
extends Node

# Tiny procedural sound set (generated WAVs, no external assets).

var players: Array[AudioStreamPlayer] = []
var streams := {}
var muted := false
var ambience: AudioStreamPlayer


func build() -> void:
	for n in ["step", "slash", "hit", "chime", "ui", "appear", "ending"]:
		var path := "res://audio/%s.wav" % n
		if ResourceLoader.exists(path):
			streams[n] = load(path)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	ambience = AudioStreamPlayer.new()
	ambience.volume_db = -16.0
	add_child(ambience)
	var apath := "res://audio/ambience.wav"
	if ResourceLoader.exists(apath):
		var s: AudioStreamWAV = load(apath)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.data.size() / 2.0)
		ambience.stream = s
		ambience.play()


func play(sound: String) -> void:
	if muted or not streams.has(sound):
		return
	for p in players:
		if not p.playing:
			p.stream = streams[sound]
			p.play()
			return


func toggle_mute() -> void:
	muted = not muted
	ambience.volume_db = -80.0 if muted else -16.0
