extends Node

signal music_state_changed

const BUDDY_ORDER := ["bunny", "cat", "dog", "dino", "shark", "bear", "pig"]

const EN_STUDIO_VOICES := [
	{"id": "bunny", "voice_id": "af_girl_mimi",  "name": "Mimi",  "label_en": "Mimi (Sweet 5yo)",     "label_zh": "軟萌小兔"},
	{"id": "cat",   "voice_id": "af_girl_mochi", "name": "Mochi", "label_en": "Mochi (Gentle Girl)",  "label_zh": "溫柔小貓"},
	{"id": "dog",   "voice_id": "af_girl_sunny", "name": "Sunny", "label_en": "Sunny (Bubbly Girl)",  "label_zh": "元氣小狗"},
	{"id": "dino",  "voice_id": "af_girl_lulu",  "name": "Lulu",  "label_en": "Lulu (Cute 5yo)",      "label_zh": "泡泡小龍"},
	{"id": "shark", "voice_id": "af_girl_pippa", "name": "Pippa", "label_en": "Pippa (Playful Girl)", "label_zh": "俏皮小鯊"},
	{"id": "bear",  "voice_id": "af_girl_honey", "name": "Honey", "label_en": "Honey (Cozy Girl)",    "label_zh": "暖甜小熊"},
	{"id": "pig",   "voice_id": "af_girl_bibi",  "name": "Bibi",  "label_en": "Bibi (Giggly Girl)",   "label_zh": "糖果小豬"},
]

const BUDDY_VOICE_PROFILES := {
	"bunny": {
		"id": "bunny",
		"personality": "Sweet & lively",
		"en_pitch": 1.38, "en_rate": 0.90,
		"zh_pitch": 1.24, "zh_rate": 0.93,
		"en_prefs": ["samantha", "jenny", "zira"],
		"zh_prefs": ["mei-jia", "meijia", "hanhan", "tracy"],
	},
	"cat": {
		"id": "cat",
		"personality": "Gentle & melodic",
		"en_pitch": 1.26, "en_rate": 0.85,
		"zh_pitch": 1.16, "zh_rate": 0.88,
		"en_prefs": ["victoria", "aria", "zira"],
		"zh_prefs": ["ting-ting", "tingting", "yating", "tracy"],
	},
	"dog": {
		"id": "dog",
		"personality": "Cheerful & bouncy",
		"en_pitch": 1.14, "en_rate": 0.96,
		"zh_pitch": 1.08, "zh_rate": 0.98,
		"en_prefs": ["karen", "sara", "zira"],
		"zh_prefs": ["huihui", "mei-jia", "meijia", "tracy"],
	},
	"dino": {
		"id": "dino",
		"personality": "Curious & bubbly",
		"en_pitch": 1.32, "en_rate": 0.88,
		"zh_pitch": 1.20, "zh_rate": 0.91,
		"en_prefs": ["moira", "libby", "zira"],
		"zh_prefs": ["yaoyao", "xiaoxiao", "tracy"],
	},
	"shark": {
		"id": "shark",
		"personality": "Bright & playful",
		"en_pitch": 1.44, "en_rate": 0.94,
		"zh_pitch": 1.28, "zh_rate": 0.96,
		"en_prefs": ["tessa", "sonia", "zira"],
		"zh_prefs": ["xiaoyi", "hiumaan", "tracy"],
	},
	"bear": {
		"id": "bear",
		"personality": "Warm & cozy",
		"en_pitch": 1.00, "en_rate": 0.82,
		"zh_pitch": 0.96, "zh_rate": 0.84,
		"en_prefs": ["hazel", "ava", "zira"],
		"zh_prefs": ["yating", "sin-ji", "sinji", "tracy"],
	},
	"pig": {
		"id": "pig",
		"personality": "Silly & giggly",
		"en_pitch": 1.20, "en_rate": 1.00,
		"zh_pitch": 1.12, "zh_rate": 1.02,
		"en_prefs": ["susan", "clara", "zira"],
		"zh_prefs": ["hiugaai", "hanhan", "tracy"],
	},
}

const EN_FEMALE_HINTS := [
	"zira", "aria", "jenny", "samantha", "karen", "moira", "tessa",
	"victoria", "sara", "hazel", "susan", "libby", "sonia", "clara",
	"natasha", "eva", "allison", "ava", "nicky", "kathy",
	"shelley", "sandy", "flo", "emma", "michelle", "ana", "maisie",
	"lily", "alice", "heart", "bella", "sky", "nova", "sarah", "female",
]
const ZH_MANDARIN_FEMALE_HINTS := [
	"hanhan", "yating", "huihui", "yaoyao", "xiaoxiao", "xiaoyi",
	"mei-jia", "meijia", "ting-ting", "tingting", "ya-fang", "yafang", "female",
]
const ZH_CANTONESE_FEMALE_HINTS := [
	"tracy", "hiugaai", "hiumaan", "sin-ji", "sinji", "female",
]

static var _male_word_re: RegEx = null
static var _male_name_re: RegEx = null

var music_on: bool = false
var current_track_id: String = ""

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _music_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _voice_wait_timer: Timer
var _voice_manifest: Dictionary = {}
var _voice_base_dir: String = ""
var _voice_mp3_queue: Array[String] = []
var _voice_seq: int = 0
var _voice_random_idx: int = 0
var _last_hover_ms: int = 0
var _web_audio_unlocked: bool = false

const SFX_FILES := {
	"click":          "res://assets/sfx/click.ogg",
	"hover":          "res://assets/sfx/hover.ogg",
	"grab":           "res://assets/sfx/grab.ogg",
	"pick":           "res://assets/sfx/pick.ogg",
	"card_flip":      "res://assets/sfx/card_flip.ogg",
	"cottage_place":  "res://assets/sfx/cottage_place.ogg",
	"cottage_remove": "res://assets/sfx/cottage_remove.ogg",
	"success":        "res://assets/sfx/success.ogg",
	"star":           "res://assets/sfx/star.ogg",
	"sparkle":        "res://assets/sfx/sparkle.ogg",
	"wrong":          "res://assets/sfx/wrong.ogg",
	"boing":          "res://assets/sfx/boing.ogg",
	"celebrate":      "res://assets/sfx/celebrate.ogg",
	"pop":            "res://assets/sfx/pop.ogg",
	"inflate":        "res://assets/sfx/inflate.ogg",
	"giggle":         "res://assets/sfx/giggle.ogg",
	"gacha":          "res://assets/sfx/gacha.ogg",
	"knock":          "res://assets/sfx/knock.ogg",
	"whoosh":         "res://assets/sfx/whoosh.ogg",
	"xylo_1":         "res://assets/sfx/xylo_1.ogg",
	"xylo_2":         "res://assets/sfx/xylo_2.ogg",
	"xylo_3":         "res://assets/sfx/xylo_3.ogg",
	"xylo_4":         "res://assets/sfx/xylo_4.ogg",
	"xylo_5":         "res://assets/sfx/xylo_5.ogg",
}

var _sfx_streams: Dictionary = {} # key -> AudioStream (CC0 SFX Kit OGG clips)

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
var _wav_pop: AudioStreamWAV
var _wav_inflate: AudioStreamWAV
var _wav_honk: AudioStreamWAV
var _wav_giggle: AudioStreamWAV
var _wav_gacha: AudioStreamWAV
var _wav_xylo: AudioStreamWAV
var _wav_knock: AudioStreamWAV
var _wav_whoosh: AudioStreamWAV

func _ready() -> void:
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.volume_db = -3.5
		add_child(p)
		_sfx_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -8.0
	add_child(_music_player)
	_voice_player = AudioStreamPlayer.new()
	_voice_player.volume_db = -1.0
	_voice_player.finished.connect(_on_voice_clip_finished)
	add_child(_voice_player)
	_voice_wait_timer = Timer.new()
	_voice_wait_timer.wait_time = 0.06
	_voice_wait_timer.one_shot = false
	_voice_wait_timer.timeout.connect(_poll_zh_tts_before_en_voice)
	add_child(_voice_wait_timer)
	_load_en_voice_manifest()
	_load_sfx_kit_streams()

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
	_wav_pop = _synth_sweep(420.0, 1240.0, 0.075, 0.30)
	_wav_inflate = _synth_sweep(260.0, 540.0, 0.13, 0.22)
	_wav_honk = _synth_honk()
	_wav_giggle = _synth_notes([
		[659.3, 0.055, 0.24], [784.0, 0.055, 0.26], [987.8, 0.06, 0.28],
		[1174.7, 0.065, 0.28], [1318.5, 0.12, 0.30]
	])
	_wav_gacha = _synth_notes([
		[392.0, 0.045, 0.24], [493.9, 0.045, 0.24], [587.3, 0.045, 0.26],
		[493.9, 0.045, 0.24], [659.3, 0.055, 0.28], [784.0, 0.08, 0.30]
	])
	_wav_xylo = _synth_notes([[523.25, 0.22, 0.34]])
	_wav_knock = _synth_notes([[290.0, 0.045, 0.30], [210.0, 0.055, 0.24]])
	_wav_whoosh = _synth_sweep(340.0, 960.0, 0.18, 0.26)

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

func _synth_honk() -> AudioStreamWAV:
	# Cheerful double-toot wooden/rubber toy horn ("beep-beep!")
	var sample_rate := 22050
	var segs := [[0.0, 0.11, 466.2, 587.3], [0.15, 0.16, 466.2, 587.3]]
	var total_samples := int(0.33 * sample_rate)
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)
	for seg in segs:
		var s0 := int(float(seg[0]) * sample_rate)
		var cnt := int(float(seg[1]) * sample_rate)
		var f1 := float(seg[2])
		var f2 := float(seg[3])
		for i in range(cnt):
			var idx_s := s0 + i
			if idx_s >= total_samples:
				break
			var t := float(i) / float(sample_rate)
			var attack := minf(1.0, float(i) / (0.010 * sample_rate))
			var release := minf(1.0, float(cnt - i) / (0.024 * sample_rate))
			var env := attack * release
			var val := (sin(TAU * f1 * t) * 0.52 + sin(TAU * f2 * t) * 0.34 + sin(TAU * f1 * 2.0 * t) * 0.14) * 0.30 * env
			var s16 := int(clampf(val, -1.0, 1.0) * 32767.0)
			var b_idx := idx_s * 2
			bytes[b_idx] = s16 & 0xFF
			bytes[b_idx + 1] = (s16 >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = bytes
	return wav

func _load_sfx_kit_streams() -> void:
	_sfx_streams.clear()
	for k in SFX_FILES:
		var path: String = str(SFX_FILES[k])
		if ResourceLoader.exists(path):
			var st := load(path) as AudioStream
			if st != null:
				_sfx_streams[k] = st

func _exit_tree() -> void:
	for p in _sfx_players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_sfx_streams.clear()

func has_real_sfx(key: String) -> bool:
	return _sfx_streams.has(key) and _sfx_streams[key] is AudioStream

func get_loaded_sfx_keys() -> Array:
	return _sfx_streams.keys()

func _pick_sfx(key: String, fallback: AudioStream) -> AudioStream:
	if _sfx_streams.has(key):
		return _sfx_streams[key] as AudioStream
	return fallback

func _play_sfx(stream: AudioStream, pitch: float = 1.0, vol_db: float = -3.5) -> void:
	if stream == null:
		return
	var p := _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = vol_db
	p.play()

func _ensure_web_audio_unlocked() -> void:
	if _web_audio_unlocked or not OS.has_feature("web"):
		return
	var res = JavaScriptBridge.eval("window.hbAudio && window.hbAudio.unlock ? window.hbAudio.unlock() : false", true)
	if res is bool and res:
		_web_audio_unlocked = true

func sfx_click() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("click", _wav_click), randf_range(0.97, 1.04), -3.0)
func sfx_hover() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_hover_ms < 85:
		return
	_last_hover_ms = now
	_play_sfx(_pick_sfx("hover", _wav_hover), randf_range(0.96, 1.08), -7.0)
func sfx_grab() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("grab", _wav_grab), randf_range(0.95, 1.06), -3.0)
func sfx_pick() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("pick", _wav_pick), randf_range(0.97, 1.05), -3.5)
func sfx_card_flip() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("card_flip", _wav_click), randf_range(0.96, 1.06), -2.5)
func sfx_cottage_place() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("cottage_place", _wav_star), randf_range(0.98, 1.04), -2.5)
func sfx_cottage_remove() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("cottage_remove", _wav_click), randf_range(0.96, 1.04), -3.5)
func sfx_success() -> void:
	_play_sfx(_pick_sfx("success", _wav_success), 1.0, -2.5)
func sfx_combo(streak: int) -> void:
	var pitch := clampf(1.0 + float(maxi(0, streak - 1)) * 0.045, 1.0, 1.20)
	_play_sfx(_pick_sfx("success", _wav_success), pitch, -2.5)
func sfx_star() -> void:
	_play_sfx(_pick_sfx("star", _wav_star), randf_range(0.98, 1.05), -3.5)
func sfx_sparkle() -> void:
	_play_sfx(_pick_sfx("sparkle", _wav_sparkle), randf_range(0.96, 1.06), -4.0)
func sfx_wrong() -> void:
	_play_sfx(_pick_sfx("wrong", _wav_wrong), 1.0, -4.5)
func sfx_boing() -> void:
	_play_sfx(_pick_sfx("boing", _wav_boing), randf_range(0.96, 1.06), -3.5)
func sfx_celebrate() -> void:
	_play_sfx(_pick_sfx("celebrate", _wav_celebrate), 1.0, -2.0)
func sfx_pop(step: int = 0) -> void:
	_ensure_web_audio_unlocked()
	var pitch := clampf(0.92 + float(step) * 0.08, 0.90, 1.35)
	_play_sfx(_pick_sfx("pop", _wav_pop), pitch, -2.5)
func sfx_inflate(step: int = 0) -> void:
	_ensure_web_audio_unlocked()
	var pitch := clampf(0.90 + float(step) * 0.09, 0.88, 1.30)
	_play_sfx(_pick_sfx("inflate", _wav_inflate), pitch, -3.5)
func sfx_honk() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_wav_honk, randf_range(0.97, 1.05), -3.5)
func sfx_giggle_chime() -> void:
	_play_sfx(_pick_sfx("giggle", _wav_giggle), 1.0, -2.5)
func sfx_gacha_turn() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("gacha", _wav_gacha), randf_range(0.96, 1.04), -3.0)
func sfx_xylo_note(note_idx: int = 0) -> void:
	_ensure_web_audio_unlocked()
	var idx := clampi(note_idx, 0, 4)
	var key := "xylo_%d" % (idx + 1)
	if has_real_sfx(key):
		_play_sfx(_sfx_streams[key] as AudioStream, 1.0, -2.0)
	else:
		var ratios := [1.0, 1.1225, 1.2599, 1.4983, 1.6818]
		_play_sfx(_wav_xylo, ratios[idx], -3.0)
func sfx_box_knock() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("knock", _wav_knock), randf_range(0.94, 1.08), -2.5)
func sfx_curtain_whoosh() -> void:
	_ensure_web_audio_unlocked()
	_play_sfx(_pick_sfx("whoosh", _wav_whoosh), randf_range(0.96, 1.05), -2.5)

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
	_voice_seq += 1
	_voice_mp3_queue.clear()
	if _voice_wait_timer:
		_voice_wait_timer.stop()
	if _voice_player:
		_voice_player.stop()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.hbSpeech && window.hbSpeech.cancel()")
	else:
		DisplayServer.tts_stop()

func _load_en_voice_manifest() -> void:
	if OS.has_feature("web"):
		return
	var candidates: Array[String] = [
		OS.get_executable_path().get_base_dir().path_join("assets/voices/en"),
		ProjectSettings.globalize_path("res://docs/assets/voices/en"),
		ProjectSettings.globalize_path("res://assets/voices/en"),
	]
	for dir_path in candidates:
		var m_path := dir_path.path_join("manifest.json")
		if FileAccess.file_exists(m_path):
			var f := FileAccess.open(m_path, FileAccess.READ)
			if f:
				var parsed = JSON.parse_string(f.get_as_text())
				f.close()
				if parsed is Dictionary and parsed.has("shared"):
					_voice_manifest = parsed
					_voice_base_dir = dir_path
					return

func has_en_voice_pack() -> bool:
	return not _voice_manifest.is_empty() and _voice_base_dir != ""

func get_en_voice_manifest() -> Dictionary:
	return _voice_manifest

func get_en_voice_base_dir() -> String:
	return _voice_base_dir

static func _norm_voice_key(s: String) -> String:
	var t := s.strip_edges().to_lower()
	while "  " in t:
		t = t.replace("  ", " ")
	return t

func _lookup_en_voice_rel(text: String, effective_buddy: String, actual_buddy: String) -> String:
	if _voice_manifest.is_empty():
		return ""
	var key := _norm_voice_key(text)
	if key == "":
		return ""
	var by_buddy: Dictionary = _voice_manifest.get("by_buddy", {})
	var shared: Dictionary = _voice_manifest.get("shared", {})

	var try_keys: Array[String] = [key]
	var stripped := key.rstrip("!?.").strip_edges()
	if stripped != "" and stripped != key:
		try_keys.append(stripped)

	for k in try_keys:
		if effective_buddy != "" and by_buddy.has(effective_buddy):
			var bdict: Dictionary = by_buddy[effective_buddy]
			if bdict.has(k):
				return str(bdict[k])
		if actual_buddy != "" and actual_buddy != effective_buddy and by_buddy.has(actual_buddy):
			var adict: Dictionary = by_buddy[actual_buddy]
			if adict.has(k):
				return str(adict[k])
		if shared.has(k):
			return str(shared[k])
		# Fallback: check other buddies (e.g. Friend Cameo "Hi! I'm Cat!" while playing as Bunny)
		for ob in BUDDY_ORDER:
			if by_buddy.has(ob):
				var odict: Dictionary = by_buddy[ob]
				if odict.has(k):
					return str(odict[k])
	return ""

func resolve_en_voice_paths(en_text: String, buddy_id: String = "", voice_mode: String = "") -> Array[String]:
	var out: Array[String] = []
	if not has_en_voice_pack():
		return out
	var actual_buddy := buddy_id.to_lower()
	if not BUDDY_VOICE_PROFILES.has(actual_buddy):
		actual_buddy = GameState.animal_id if BUDDY_VOICE_PROFILES.has(GameState.animal_id) else "bunny"
	var mode := voice_mode.to_lower() if voice_mode != "" else GameState.en_voice_mode
	var effective_buddy := actual_buddy
	if BUDDY_VOICE_PROFILES.has(mode):
		effective_buddy = mode
	elif mode == "random":
		effective_buddy = BUDDY_ORDER[_voice_random_idx % BUDDY_ORDER.size()]
		_voice_random_idx += 1

	var single := _lookup_en_voice_rel(en_text, effective_buddy, actual_buddy)
	if single != "":
		var full := _voice_base_dir.path_join(single)
		if FileAccess.file_exists(full):
			out.append(full)
			return out

	# Support composite 2-sentence feedback lines (e.g. "That's the Apple. Find the Banana!")
	var re := RegEx.new()
	re.compile("[^.!?]+[.!?]?")
	var matches := re.search_all(en_text.strip_edges())
	if matches.size() > 1:
		var parts_paths: Array[String] = []
		for m in matches:
			var part := m.get_string().strip_edges()
			if part == "":
				continue
			var rel := _lookup_en_voice_rel(part, effective_buddy, actual_buddy)
			if rel == "":
				return []
			var full_p := _voice_base_dir.path_join(rel)
			if not FileAccess.file_exists(full_p):
				return []
			parts_paths.append(full_p)
		if not parts_paths.is_empty():
			return parts_paths
	return out

func _play_next_voice_mp3() -> void:
	if _voice_mp3_queue.is_empty():
		return
	var path: String = _voice_mp3_queue.pop_front()
	if not FileAccess.file_exists(path):
		_play_next_voice_mp3()
		return
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() < 200:
		_play_next_voice_mp3()
		return
	var stream := AudioStreamMP3.new()
	stream.data = bytes
	stream.loop = false
	_voice_player.stream = stream
	_voice_player.play()

func _on_voice_clip_finished() -> void:
	if not _voice_mp3_queue.is_empty():
		_play_next_voice_mp3()

func _poll_zh_tts_before_en_voice() -> void:
	if _voice_mp3_queue.is_empty():
		_voice_wait_timer.stop()
		return
	if not DisplayServer.tts_is_speaking():
		_voice_wait_timer.stop()
		_play_next_voice_mp3()

func preview_en_voice(voice_key: String, fallback_buddy_id: String = "bunny") -> void:
	stop_speech()
	var k := voice_key.to_lower()
	var chosen := fallback_buddy_id.to_lower()
	if BUDDY_VOICE_PROFILES.has(k):
		chosen = k
	elif k == "random":
		chosen = BUDDY_ORDER[_voice_random_idx % BUDDY_ORDER.size()]
		_voice_random_idx += 1
	elif not BUDDY_VOICE_PROFILES.has(chosen):
		chosen = "bunny"

	if OS.has_feature("web"):
		var js := "window.hbSpeech && window.hbSpeech.previewVoice(%s, %s)" % [
			JSON.stringify(k),
			JSON.stringify(chosen)
		]
		JavaScriptBridge.eval(js)
		return

	if has_en_voice_pack():
		var p := _voice_base_dir.path_join("%s/preview.mp3" % chosen)
		if FileAccess.file_exists(p):
			_voice_mp3_queue = [p]
			_play_next_voice_mp3()
			return
	# Fallback to desktop female TTS
	var all_voices: Array = DisplayServer.tts_get_voices()
	var profile := get_buddy_voice_profile(chosen)
	var vid_en := select_female_voice_from_list(all_voices, false, GameState.zh_dialect, chosen)
	if vid_en != "":
		DisplayServer.tts_speak("Hi! Let's play and learn together!", vid_en, 85, float(profile["en_pitch"]), float(profile["en_rate"]), 0, false)

static func is_male_voice_name(voice_name: String) -> bool:
	if voice_name == "":
		return false
	if _male_word_re == null:
		_male_word_re = RegEx.new()
		_male_word_re.compile("\\bmale\\b")
	if _male_name_re == null:
		_male_name_re = RegEx.new()
		_male_name_re.compile("\\b(?:david|mark|daniel|george|guy|alex|fred|tom|oliver|ryan|christopher|eric|steffan|andrew|brian|roger|tony|jason|davis|jacob|liam|arthur|aaron|albert|bruce|ralph|lee|rishi|danny|kangkang|zhiwei|wanlung|yunxi|yunjian|yunyang)(?:multilingual)?(?:neural)?\\b")
	var norm := voice_name.to_lower().replace("_", " ")
	return _male_word_re.search(norm) != null or _male_name_re.search(norm) != null

static func get_buddy_voice_profile(animal_id: String) -> Dictionary:
	var key := animal_id.to_lower()
	if BUDDY_VOICE_PROFILES.has(key):
		return BUDDY_VOICE_PROFILES[key]
	return BUDDY_VOICE_PROFILES["bunny"]

static func _voice_matches_hint(vname: String, vid: String, hint: String) -> bool:
	var h := hint.to_lower()
	var h_compact := h.replace("-", "")
	for raw_item in [vname, vid]:
		var s: String = str(raw_item).to_lower()
		if s == "":
			continue
		if s.find(h) >= 0 or s.replace("-", "").find(h_compact) >= 0:
			return true
	return false

static func select_female_voice_from_list(voices: Array, is_zh: bool, dialect: String, animal_id: String) -> String:
	if voices.is_empty():
		return ""

	var profile := get_buddy_voice_profile(animal_id)
	var buddy_idx := maxi(0, BUDDY_ORDER.find(str(profile["id"])))

	# Step 1 & 2: Broad language match + strict male exclusion BEFORE sub-dialect ranking
	var non_male: Array[Dictionary] = []
	for raw_v in voices:
		if not (raw_v is Dictionary):
			continue
		var v: Dictionary = raw_v
		var vid := str(v.get("id", v.get("voiceURI", v.get("name", ""))))
		var vname := str(v.get("name", vid))
		var vlang := str(v.get("language", v.get("lang", ""))).to_lower().replace("_", "-")
		var lang_ok := false
		if is_zh:
			lang_ok = vlang.begins_with("zh") or vlang.begins_with("yue") or vlang.begins_with("cmn")
		else:
			lang_ok = vlang.begins_with("en")
		if not lang_ok:
			continue
		if is_male_voice_name(vname) or (vid != vname and is_male_voice_name(vid)):
			continue
		non_male.append({"id": vid, "name": vname, "lang": vlang})

	if non_male.is_empty():
		return ""

	# Step 3: Sub-dialect ranking on non-male pool
	var buckets: Array = []
	if is_zh:
		var want_yue := dialect == "cantonese"
		var primary: Array[Dictionary] = []
		var secondary: Array[Dictionary] = []
		for item in non_male:
			var l: String = item["lang"]
			var is_primary := false
			if want_yue:
				is_primary = l.begins_with("zh-hk") or l.begins_with("yue")
			else:
				is_primary = l.begins_with("zh-tw") or l.begins_with("zh-cn") or l.begins_with("cmn") or l == "zh" or l.begins_with("zh-han")
			if is_primary:
				primary.append(item)
			else:
				secondary.append(item)
		if not primary.is_empty():
			buckets.append(primary)
		if not secondary.is_empty():
			buckets.append(secondary)
	else:
		buckets.append(non_male)

	var prefs: Array = profile["zh_prefs"] if is_zh else profile["en_prefs"]
	var general_hints: Array = []
	if is_zh:
		if dialect == "cantonese":
			general_hints.append_array(ZH_CANTONESE_FEMALE_HINTS)
			general_hints.append_array(ZH_MANDARIN_FEMALE_HINTS)
		else:
			general_hints.append_array(ZH_MANDARIN_FEMALE_HINTS)
			general_hints.append_array(ZH_CANTONESE_FEMALE_HINTS)
	else:
		general_hints.append_array(EN_FEMALE_HINTS)

	for bucket in buckets:
		# 3a. Buddy preferred female voice hints in priority order
		for h in prefs:
			var pref_matches: Array[Dictionary] = []
			for item in bucket:
				if _voice_matches_hint(item["name"], item["id"], str(h)):
					pref_matches.append(item)
			if not pref_matches.is_empty():
				return str(pref_matches[buddy_idx % pref_matches.size()]["id"])

		# 3b. Remaining general female-hinted voices (rotate by buddy index)
		var female_matches: Array[Dictionary] = []
		for item in bucket:
			for gh in general_hints:
				if _voice_matches_hint(item["name"], item["id"], str(gh)):
					female_matches.append(item)
					break
		if not female_matches.is_empty():
			return str(female_matches[buddy_idx % female_matches.size()]["id"])

		# 3c. Any remaining non-male voice in this sub-dialect bucket
		if not bucket.is_empty():
			return str(bucket[buddy_idx % bucket.size()]["id"])

	return ""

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
		var js := "window.hbSpeech && window.hbSpeech.speak(%s, %s, %s, %s)" % [
			JSON.stringify(seg_json),
			JSON.stringify(GameState.zh_dialect),
			JSON.stringify(GameState.animal_id),
			JSON.stringify(GameState.en_voice_mode)
		]
		JavaScriptBridge.eval(js)
	else:
		stop_speech()
		var all_voices: Array = DisplayServer.tts_get_voices()
		var profile := get_buddy_voice_profile(GameState.animal_id)
		var vid_zh := select_female_voice_from_list(all_voices, true, GameState.zh_dialect, GameState.animal_id)
		var vid_en := select_female_voice_from_list(all_voices, false, GameState.zh_dialect, GameState.animal_id)
		var has_zh_tts := false
		for seg in segments:
			var is_zh := bool(seg.get("zh", false))
			var txt := str(seg["text"])
			if not is_zh and has_en_voice_pack():
				var clips := resolve_en_voice_paths(txt, GameState.animal_id, GameState.en_voice_mode)
				if not clips.is_empty():
					_voice_mp3_queue.append_array(clips)
					continue
			var vid := vid_zh if is_zh else vid_en
			if vid != "":
				var pitch := float(profile["zh_pitch"] if is_zh else profile["en_pitch"])
				var rate := float(profile["zh_rate"] if is_zh else profile["en_rate"])
				DisplayServer.tts_speak(txt, vid, 85, pitch, rate, 0, false)
				if is_zh:
					has_zh_tts = true
		if not _voice_mp3_queue.is_empty():
			if has_zh_tts:
				_voice_wait_timer.start()
			else:
				_play_next_voice_mp3()
