extends Node
## Audio prosedural (autoload "Sfx"): semua suara dibuat lewat kode, tanpa file aset,
## sehingga ukuran APK kecil dan 100% offline.

const RATE := 22050
const MUSIC_RATE := 11025

var _sounds: Dictionary = {}
var _players: Array = []
var _next: int = 0
var _music: AudioStreamPlayer
var _thread: Thread


func _ready() -> void:
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_sounds["click"] = _tone([[660.0, 0.05]], 0.35, 0.0)
	_sounds["card"] = _tone([[330.0, 0.04], [440.0, 0.05]], 0.4, 0.05)
	_sounds["deny"] = _tone([[160.0, 0.12]], 0.4, 0.2)
	_sounds["hit"] = _tone([[140.0, 0.12]], 0.7, 0.6)
	_sounds["block"] = _tone([[420.0, 0.05], [300.0, 0.09]], 0.5, 0.1)
	_sounds["heal"] = _tone([[520.0, 0.08], [660.0, 0.08], [780.0, 0.12]], 0.4, 0.0)
	_sounds["buff"] = _tone([[400.0, 0.07], [600.0, 0.12]], 0.4, 0.0)
	_sounds["debuff"] = _tone([[300.0, 0.08], [200.0, 0.14]], 0.4, 0.1)
	_sounds["kill"] = _tone([[220.0, 0.08], [110.0, 0.2]], 0.7, 0.4)
	_sounds["ego"] = _tone([[220.0, 0.1], [330.0, 0.1], [440.0, 0.1], [660.0, 0.25]], 0.6, 0.1)
	_sounds["win"] = _tone([[523.0, 0.12], [659.0, 0.12], [784.0, 0.12], [1046.0, 0.3]], 0.5, 0.0)
	_sounds["lose"] = _tone([[330.0, 0.18], [247.0, 0.18], [165.0, 0.4]], 0.5, 0.1)
	_sounds["coin"] = _tone([[880.0, 0.05], [1320.0, 0.12]], 0.4, 0.0)
	_music = AudioStreamPlayer.new()
	add_child(_music)
	apply_volumes()
	# musik dibuat di thread terpisah agar start game tidak lag di HP kecil
	_thread = Thread.new()
	_thread.start(_gen_music)


func _gen_music() -> void:
	var st: AudioStreamWAV = _make_music()
	_music_ready.call_deferred(st)


func _music_ready(st: AudioStreamWAV) -> void:
	_thread.wait_to_finish()
	_music.stream = st
	_music.play()


func _exit_tree() -> void:
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()


func apply_volumes() -> void:
	var m: float = float(Game.settings["music"])
	_music.volume_db = linear_to_db(maxf(0.0001, m * 0.35))
	_music.stream_paused = m <= 0.001


func play(name: String) -> void:
	var v: float = float(Game.settings["sfx"])
	if v <= 0.001 or not _sounds.has(name):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _sounds[name]
	p.volume_db = linear_to_db(maxf(0.0001, v * 0.6))
	p.play()


func vibrate(ms: int) -> void:
	if bool(Game.settings["vibrate"]):
		Input.vibrate_handheld(ms)


func _make_wav(samples: PackedFloat32Array, loop: bool, rate: int = RATE) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


func _tone(parts: Array, gain: float, noise: float) -> AudioStreamWAV:
	var s := PackedFloat32Array()
	var phase: float = 0.0
	for part in parts:
		var freq: float = part[0]
		var dur: float = part[1]
		var n: int = int(dur * RATE)
		for i in range(n):
			var t: float = float(i) / float(n)
			var env: float = minf(1.0, t * 12.0) * (1.0 - t)
			phase += TAU * freq / RATE
			var v: float = sin(phase) * (1.0 - noise) + (randf() * 2.0 - 1.0) * noise
			s.append(v * env * gain)
	return _make_wav(s, false)


func _make_music() -> AudioStreamWAV:
	# Pad ambient 4 akord (Am - F - C - G), 3 detik per akord, loop mulus. Murah dihitung.
	var chords: Array = [
		[110.0, 220.0, 261.63, 329.63],
		[87.31, 174.61, 220.0, 261.63],
		[130.81, 196.0, 261.63, 329.63],
		[98.0, 196.0, 246.94, 293.66],
	]
	var n: int = int(3.0 * MUSIC_RATE)
	var s := PackedFloat32Array()
	s.resize(n * chords.size())
	var idx: int = 0
	for chord in chords:
		for i in range(n):
			var t: float = float(i) / float(n)
			var env: float = sin(PI * t)
			env = env * env
			var tm: float = float(i) / MUSIC_RATE
			var v: float = 0.0
			for fr in chord:
				v += sin(TAU * float(fr) * tm)
			s[idx] = v * 0.08 * env
			idx += 1
	return _make_wav(s, true, MUSIC_RATE)
