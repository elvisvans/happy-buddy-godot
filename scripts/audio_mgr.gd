extends Node

signal music_state_changed

var music_on: bool = false
var current_track_id: String = ""

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _music_player: AudioStreamPlayer
var _last_hover_ms: int = 0

var _wav_click: AudioStreamWAV
var _wav_hover: AudioStreamWAV
var _wav_grab: AudioStreamWAV
var _wav_pick: AudioStreamWAV
var _wav_success: AudioStreamWAV
var _wav_star: AudioStreamWAV
var _wav_sparkle: AudioStreamWAV
var _wav_wrong: AudioStreamWAV
var _wav_boing: AudioStreamWAV
var _wav_celebrate: AudioStreamWAV

func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_sfx_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -8.0
	add_child(_music_player)

	# Synthesize cheerful toddler-friendly wooden toybox & marimba chimes cleanly in memory
	_wav_click = _synth_notes([[587.3, 0.055, 0.24]])
	_wav_hover = _synth_notes([[784.0, 0.042, 0.14]])
	_wav_grab = _synth_sweep(440.0, 680.0, 0.085, 0.24)
	_wav_pick = _synth_notes([[523.3, 0.06, 0.26], [659.3, 0.08, 0.26]])
	_wav_success = _synth_notes([[523.3, 0.08, 0.34], [659.3, 0.08, 0.34], [784.0, 0.12, 0.36], [1046.5, 0.20, 0.34]])
	_wav_star = _synth_notes([[1046.5, 0.065, 0.22], [1318.5, 0.095, 0.20]])
	_wav_sparkle = _synth_notes([[987.8, 0.055, 0.18], [1318.5, 0.055, 0.20], [1568.0, 0.11, 0.22]])
	_wav_wrong = _synth_notes([[330.0, 0.10, 0.22], [277.2, 0.13, 0.20]])
	_wav_boing = _synth_boing(260.0, 410.0, 0.28, 0.28)
	_wav_celebrate = _synth_notes([
		[523.3, 0.09, 0.32], [659.3, 0.09, 0.32], [784.0, 0.09, 0.34],
		[1046.5, 0.14, 0.36], [784.0, 0.08, 0.28], [1046.5, 0.28, 0.38]
	])

func _synth_notes(notes: Array) -> AudioStreamWAV:
	var sample_rate := 22050
	var total_samples := 0
	for n in notes:
		total_samples += int(float(n[1]) * sample_rate)
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)
	var offset := 0
	for n in notes:
		var freq: float = float(n[0])
		var dur: float = float(n[1])
		var amp: float = float(n[2])
		var count := int(dur * sample_rate)
		for i in range(count):
			var t := float(i) / float(sample_rate)
			var attack := minf(1.0, float(i) / (0.008 * sample_rate))
			var release := minf(1.0, float(count - i) / (0.035 * sample_rate))
			var env := attack * release
			# Warm marimba/bell blend (fundamental + soft 2nd harmonic)
			var val := (sin(TAU * freq * t) * 0.8 + sin(TAU * freq * 2.0 * t) * 0.2) * amp * env
			var s16 := int(clampf(val, -1.0, 1.0) * 32767.0)
			var idx := (offset + i) * 2
			bytes[idx] = s16 & 0xFF
			bytes[idx + 1] = (s16 >> 8) & 0xFF
		offset += count
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav

func _synth_sweep(f_start: float, f_end: float, dur: float, amp: float) -> AudioStreamWAV:
	var sample_rate := 22050
	var count := int(dur * sample_rate)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var frac := float(i) / maxf(1.0, float(count))
		var freq := lerpf(f_start, f_end, frac)
		phase += TAU * freq / float(sample_rate)
		var attack := minf(1.0, float(i) / (0.006 * sample_rate))
		var release := minf(1.0, float(count - i) / (0.025 * sample_rate))
		var val := sin(phase) * amp * attack * release
		var s16 := int(clampf(val, -1.0, 1.0) * 32767.0)
		var idx := i * 2
		bytes[idx] = s16 & 0xFF
		bytes[idx + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav

func _synth_boing(f_low: float, f_high: float, dur: float, amp: float) -> AudioStreamWAV:
	# Playful, gentle cartoon spring wobble — funny & friendly for a 3-year-old, never harsh!
	var sample_rate := 22050
	var count := int(dur * sample_rate)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var frac := float(i) / maxf(1.0, float(count))
		var wobble := sin(t * 34.0) * (1.0 - frac * 0.5)
		var freq := lerpf(f_high, f_low, frac * 0.55) + wobble * 58.0
		phase += TAU * freq / float(sample_rate)
		var attack := minf(1.0, float(i) / (0.010 * sample_rate))
		var release := pow(1.0 - frac, 1.35)
		var val := (sin(phase) * 0.82 + sin(phase * 2.0) * 0.18) * amp * attack * release
		var s16 := int(clampf(val, -1.0, 1.0) * 32767.0)
		var idx := i * 2
		bytes[idx] = s16 & 0xFF
		bytes[idx + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav

func _play_sfx(wav: AudioStreamWAV, pitch: float = 1.0, vol_db: float = -4.0) -> void:
	if wav == null:
		return
	var p := _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	p.stream = wav
	p.pitch_scale = pitch
	p.volume_db = vol_db
	p.play()

func sfx_click() -> void: _play_sfx(_wav_click, 1.0, -4.0)
func sfx_hover() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_hover_ms < 85:
		return
	_last_hover_ms = now
	_play_sfx(_wav_hover, randf_range(0.95, 1.12), -9.0)
func sfx_grab() -> void: _play_sfx(_wav_grab, randf_range(0.96, 1.06), -5.0)
func sfx_pick() -> void: _play_sfx(_wav_pick, 1.0, -4.0)
func sfx_success() -> void: _play_sfx(_wav_success, 1.0, -3.5)
func sfx_combo(streak: int) -> void:
	var pitch := clampf(1.0 + float(maxi(0, streak - 1)) * 0.06, 1.0, 1.32)
	_play_sfx(_wav_success, pitch, -3.0)
func sfx_star() -> void: _play_sfx(_wav_star, randf_range(0.98, 1.08), -4.5)
func sfx_sparkle() -> void: _play_sfx(_wav_sparkle, randf_range(0.96, 1.08), -5.5)
func sfx_wrong() -> void: _play_sfx(_wav_wrong, 1.0, -5.0)
func sfx_boing() -> void: _play_sfx(_wav_boing, randf_range(0.95, 1.08), -4.5)
func sfx_celebrate() -> void: _play_sfx(_wav_celebrate, 1.0, -3.0)

func toggle_music() -> void:
	if music_on:
		stop_music()
	else:
		var tracks := GameState.available_music_tracks()
		if tracks.is_empty():
			return
		var chosen: Dictionary = tracks[randi() % tracks.size()]
		play_track(chosen)

func play_track(track: Dictionary) -> void:
	if track.is_empty():
		return
	current_track_id = track["id"]
	music_on = true
	if OS.has_feature("web"):
		var js := "window.hbAudio && window.hbAudio.play(%s, true, 0.42)" % JSON.stringify(track["web_src"])
		JavaScriptBridge.eval(js)
	else:
		var path: String = track["res_src"]
		if ResourceLoader.exists(path):
			var stream = load(path)
			if stream:
				if stream is AudioStreamMP3:
					(stream as AudioStreamMP3).loop = true
				_music_player.stream = stream
				_music_player.play()
	music_state_changed.emit()

func stop_music() -> void:
	music_on = false
	current_track_id = ""
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.hbAudio && window.hbAudio.stop()")
	else:
		_music_player.stop()
	music_state_changed.emit()

func stop_speech() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.hbSpeech && window.hbSpeech.cancel()")
	else:
		DisplayServer.tts_stop()

func speak_bilingual(en_text: String, zh_text: String, word_en: String = "", word_zh: String = "") -> void:
	var use_word := GameState.speak_style == "word" and (word_en != "" or word_zh != "")
	var e_txt := word_en if use_word and word_en != "" else en_text
	var z_txt := GameData.fmt_zh(word_zh if use_word and word_zh != "" else zh_text, GameState.zh_script)

	var segments: Array = []
	if GameState.lang == "en":
		if e_txt != "":
			segments.append({"text": e_txt, "zh": false})
	elif GameState.lang == "zh":
		if z_txt != "":
			segments.append({"text": z_txt, "zh": true})
	else: # both
		if z_txt != "":
			segments.append({"text": z_txt, "zh": true})
		if e_txt != "":
			segments.append({"text": e_txt, "zh": false})

	if segments.is_empty():
		return

	if OS.has_feature("web"):
		var seg_json := JSON.stringify(segments)
		var js := "window.hbSpeech && window.hbSpeech.speak(%s, %s, 'kid')" % [
			JSON.stringify(seg_json),
			JSON.stringify(GameState.zh_dialect)
		]
		JavaScriptBridge.eval(js)
	else:
		DisplayServer.tts_stop()
		var voices_zh := DisplayServer.tts_get_voices_for_language("zh")
		var voices_en := DisplayServer.tts_get_voices_for_language("en")
		for seg in segments:
			var vid := ""
			if seg["zh"] and not voices_zh.is_empty():
				vid = voices_zh[0]
			elif not seg["zh"] and not voices_en.is_empty():
				vid = voices_en[0]
			if vid != "":
				DisplayServer.tts_speak(seg["text"], vid, 85, 1.15, 0.92, 0, false)
