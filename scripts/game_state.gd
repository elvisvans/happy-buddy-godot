extends Node

signal lang_changed
signal state_changed

const SAVE_PATH := "user://happy_buddy_save.json"
const WEB_SAVE_KEY := "hb-godot-save-v1"

const VALID_LENGTHS := [5, 10, 15, 20]
const VALID_MEMORY_PAIRS := [2, 3, 6]
const UNLOCK_BY_LENGTH := {
	5: [5],
	10: [5, 8],
	15: [8, 12],
	20: [12, 16],
}

# Settings (persisted)
var play_questions: int = 10
var unlock_min: int = 5
var show_choice_labels: bool = false
var lang: String = "zh" # "zh" | "en" | "both"
var zh_script: String = "trad" # "trad" | "simp"
var zh_dialect: String = "mandarin" # "mandarin" | "cantonese"
var speak_style: String = "sentence" # "sentence" | "word"
var en_voice_mode: String = "buddy" # "buddy" | "random" | animal_id ("bunny".."pig")
var parent_gate: bool = true

const VALID_EN_VOICE_MODES := ["buddy", "random", "bunny", "cat", "dog", "dino", "shark", "bear", "pig"]

# Collections & Streak (persisted)
var unlocked_stickers: Array = []
var unlocked_music: Array = []
var unlocked_accessories: Array = []
var buddy_outfits: Dictionary = {} # animal_id -> {"head": acc_id, "face": acc_id, "neck": acc_id}
var placed_stickers: Array = [] # [{"id": String, "x": float, "y": float}] normalized 0..1 on Quiet Book canvas
var streak_days: int = 0
var streak_last_date: String = ""
var completed_rounds: int = 0

# Runtime session state
var mode: String = "play" # "play" (daily) | "practice" | "find" | "peekaboo" | "memory"
var find_flashlight: bool = false # True = Cozy starry-night Magic Flashlight Find It!
var animal_id: String = "bunny"
var category_id: String = "all"
var scene_id: String = "home"
var level: int = 1 # 1=Easy, 2=Medium, 3=Advanced
var memory_pairs: int = 2:
	set(v):
		memory_pairs = 6 if v == 6 else (3 if v == 3 else 2)
var memory_moves: int = 0
var memory_matched: int = 0

var question_index: int = 0
var results: Array = [] # "", "right", "wrong"
var practice_total: int = 0
var practice_correct: int = 0
var last_reward: Dictionary = {} # {"type": "sticker"|"music", "item": Dict}

func _ready() -> void:
	load_all()

func choice_count() -> int:
	match level:
		1: return 3
		2: return 3
		_: return 4

func find_prop_count() -> int:
	match level:
		1: return 4
		2: return 6
		_: return 8

func is_sticker_unlocked(sid: String) -> bool:
	return sid in unlocked_stickers

func is_music_unlocked(mid: String) -> bool:
	for m in GameData.BASE_MUSIC:
		if m["id"] == mid:
			return true
	return mid in unlocked_music

func is_accessory_unlocked(acc_id: String) -> bool:
	for a in GameData.BASE_ACCESSORIES:
		if a["id"] == acc_id:
			return true
	return acc_id in unlocked_accessories

func sticker_progress() -> String:
	return "%d/%d" % [unlocked_stickers.size(), GameData.all_stickers().size()]

func music_progress() -> String:
	return "%d/%d" % [unlocked_music.size(), GameData.UNLOCK_MUSIC.size()]

func accessory_progress() -> String:
	return "%d/%d" % [unlocked_accessories.size(), GameData.UNLOCK_ACCESSORIES.size()]

func meadow_stage() -> int:
	var prize_cnt := unlocked_stickers.size() + unlocked_music.size() + unlocked_accessories.size()
	return clampi(maxi(completed_rounds, prize_cnt), 0, 8)

func get_buddy_outfit(aid: String) -> Dictionary:
	var raw = buddy_outfits.get(aid, {})
	return raw.duplicate() if raw is Dictionary else {}

func toggle_buddy_accessory(aid: String, acc_id: String) -> bool:
	if not is_accessory_unlocked(acc_id):
		return false
	var acc := GameData.get_accessory(acc_id)
	if acc.is_empty():
		return false
	var slot: String = str(acc.get("slot", "head"))
	var outfit: Dictionary = get_buddy_outfit(aid)
	var equipped := false
	if str(outfit.get(slot, "")) == acc_id:
		outfit.erase(slot)
	else:
		outfit[slot] = acc_id
		equipped = true
	buddy_outfits[aid] = outfit
	save_all()
	state_changed.emit()
	return equipped

func equip_buddy_accessory(aid: String, acc_id: String) -> void:
	if not is_accessory_unlocked(acc_id):
		return
	var acc := GameData.get_accessory(acc_id)
	if acc.is_empty():
		return
	var outfit: Dictionary = get_buddy_outfit(aid)
	outfit[str(acc.get("slot", "head"))] = acc_id
	buddy_outfits[aid] = outfit
	save_all()
	state_changed.emit()

func clear_buddy_outfit(aid: String) -> void:
	buddy_outfits.erase(aid)
	save_all()
	state_changed.emit()

func reset_accessories() -> void:
	unlocked_accessories.clear()
	buddy_outfits.clear()
	save_all()
	state_changed.emit()

func record_completed_round() -> void:
	completed_rounds += 1
	save_all()
	state_changed.emit()

func set_play_questions(q: int) -> void:
	if q in VALID_LENGTHS:
		play_questions = q
		var allowed: Array = UNLOCK_BY_LENGTH.get(q, [5])
		if not (unlock_min in allowed):
			unlock_min = allowed[0]
		save_all()
		state_changed.emit()

func set_unlock_min(u: int) -> void:
	var allowed: Array = UNLOCK_BY_LENGTH.get(play_questions, [8])
	if u in allowed:
		unlock_min = u
		save_all()
		state_changed.emit()

func set_memory_pairs(p: int) -> void:
	memory_pairs = p
	save_all()
	state_changed.emit()

func cycle_lang() -> void:
	var order := ["zh", "en", "both"]
	var idx := order.find(lang)
	lang = order[(idx + 1) % order.size()]
	save_all()
	lang_changed.emit()
	state_changed.emit()

func set_lang(new_lang: String) -> void:
	if new_lang in ["zh", "en", "both"]:
		lang = new_lang
		save_all()
		lang_changed.emit()
		state_changed.emit()

func lang_badge_text() -> String:
	match lang:
		"en": return "EN"
		"both": return GameData.fmt_zh("中/EN", zh_script)
		_: return GameData.fmt_zh("中文", zh_script)

func set_zh_script(s: String) -> void:
	zh_script = "simp" if s == "simp" else "trad"
	save_all()
	lang_changed.emit()
	state_changed.emit()

func set_zh_dialect(d: String) -> void:
	zh_dialect = "cantonese" if d == "cantonese" else "mandarin"
	save_all()
	state_changed.emit()

func set_speak_style(st: String) -> void:
	speak_style = "word" if st == "word" else "sentence"
	save_all()
	state_changed.emit()

func set_en_voice_mode(m: String) -> void:
	en_voice_mode = m if m in VALID_EN_VOICE_MODES else "buddy"
	save_all()
	state_changed.emit()

func set_show_choice_labels(v: bool) -> void:
	show_choice_labels = v
	save_all()
	state_changed.emit()

func set_parent_gate(v: bool) -> void:
	parent_gate = v
	save_all()
	state_changed.emit()

func reset_stickers() -> void:
	unlocked_stickers.clear()
	placed_stickers.clear()
	save_all()
	state_changed.emit()

func add_placed_sticker(sid: String, nx: float, ny: float) -> void:
	placed_stickers.append({"id": sid, "x": clampf(nx, 0.08, 0.92), "y": clampf(ny, 0.12, 0.88)})
	if placed_stickers.size() > 24:
		placed_stickers.pop_front()
	save_all()

func update_placed_sticker(idx: int, nx: float, ny: float) -> void:
	if idx >= 0 and idx < placed_stickers.size():
		placed_stickers[idx]["x"] = clampf(nx, 0.08, 0.92)
		placed_stickers[idx]["y"] = clampf(ny, 0.12, 0.88)
		save_all()

func clear_placed_stickers() -> void:
	placed_stickers.clear()
	save_all()

func reset_music() -> void:
	unlocked_music.clear()
	save_all()
	state_changed.emit()

func bump_streak() -> void:
	var dt := Time.get_date_dict_from_system()
	var today := "%04d-%02d-%02d" % [dt["year"], dt["month"], dt["day"]]
	if streak_last_date == today:
		return
	var unix_yday := int(Time.get_unix_time_from_system()) - 86400
	var yd := Time.get_date_dict_from_unix_time(unix_yday)
	var yesterday := "%04d-%02d-%02d" % [yd["year"], yd["month"], yd["day"]]
	if streak_last_date == yesterday:
		streak_days += 1
	else:
		streak_days = 1
	streak_last_date = today
	save_all()
	state_changed.emit()

func next_locked_sticker() -> Dictionary:
	for s in GameData.all_stickers():
		if not is_sticker_unlocked(s["id"]):
			return s
	return {}

func pick_random_locked_sticker() -> Dictionary:
	var pool: Array = []
	for s in GameData.all_stickers():
		if not is_sticker_unlocked(s["id"]):
			pool.append(s)
	if pool.is_empty():
		return {}
	return pool[randi() % pool.size()]

func next_locked_music() -> Dictionary:
	for m in GameData.UNLOCK_MUSIC:
		if not (m["id"] in unlocked_music):
			return m
	return {}

func pick_random_locked_music() -> Dictionary:
	var pool: Array = []
	for m in GameData.UNLOCK_MUSIC:
		if not (m["id"] in unlocked_music):
			pool.append(m)
	if pool.is_empty():
		return {}
	return pool[randi() % pool.size()]

func next_locked_accessory() -> Dictionary:
	for a in GameData.UNLOCK_ACCESSORIES:
		if not (a["id"] in unlocked_accessories):
			return a
	return {}

func pick_random_locked_accessory() -> Dictionary:
	var pool: Array = []
	for a in GameData.UNLOCK_ACCESSORIES:
		if not (a["id"] in unlocked_accessories):
			pool.append(a)
	if pool.is_empty():
		return {}
	return pool[randi() % pool.size()]

func unlock_any_reward() -> Dictionary:
	last_reward = {}
	var st := pick_random_locked_sticker()
	var mu := pick_random_locked_music()
	var ac := pick_random_locked_accessory()
	if st.is_empty() and mu.is_empty() and ac.is_empty():
		return {}

	var choice := ""
	# Toddler pacing: Game 1 -> Random Sticker (1/29), Game 2 -> Random Song (1/8), Game 3 -> Random Accessory (1/8), then joyful mix!
	if unlocked_stickers.is_empty() and not st.is_empty():
		choice = "sticker"
	elif unlocked_music.is_empty() and not mu.is_empty():
		choice = "music"
	elif unlocked_accessories.is_empty() and not ac.is_empty():
		choice = "accessory"
	else:
		var pool: Array[String] = []
		if not st.is_empty():
			pool.append("sticker")
			pool.append("sticker")
		if not mu.is_empty():
			pool.append("music")
		if not ac.is_empty():
			pool.append("accessory")
			pool.append("accessory")
		choice = pool[randi() % pool.size()]

	if choice == "music":
		if not (mu["id"] in unlocked_music):
			unlocked_music.append(mu["id"])
		last_reward = {"type": "music", "item": mu}
	elif choice == "accessory":
		if not (ac["id"] in unlocked_accessories):
			unlocked_accessories.append(ac["id"])
		last_reward = {"type": "accessory", "item": ac}
	else:
		if not (st["id"] in unlocked_stickers):
			unlocked_stickers.append(st["id"])
		last_reward = {"type": "sticker", "item": st}
	save_all()
	state_changed.emit()
	return last_reward

func try_unlock_reward(rights: int) -> Dictionary:
	last_reward = {}
	var is_first_reward := unlocked_stickers.is_empty() and unlocked_music.is_empty() and unlocked_accessories.is_empty()
	if not is_first_reward and rights < unlock_min:
		return {}
	return unlock_any_reward()

func available_music_tracks() -> Array:
	var out: Array = []
	for m in GameData.BASE_MUSIC:
		out.append(m)
	for m in GameData.UNLOCK_MUSIC:
		if m["id"] in unlocked_music:
			out.append(m)
	return out

func to_dict() -> Dictionary:
	return {
		"play_questions": play_questions,
		"unlock_min": unlock_min,
		"show_choice_labels": show_choice_labels,
		"lang": lang,
		"zh_script": zh_script,
		"zh_dialect": zh_dialect,
		"speak_style": speak_style,
		"en_voice_mode": en_voice_mode,
		"parent_gate": parent_gate,
		"unlocked_stickers": unlocked_stickers,
		"unlocked_music": unlocked_music,
		"unlocked_accessories": unlocked_accessories,
		"buddy_outfits": buddy_outfits,
		"placed_stickers": placed_stickers,
		"streak_days": streak_days,
		"streak_last_date": streak_last_date,
		"completed_rounds": completed_rounds,
		"animal_id": animal_id,
		"memory_pairs": memory_pairs,
	}

func apply_dict(d: Dictionary) -> void:
	if d.is_empty():
		return
	var q := int(d.get("play_questions", 10))
	play_questions = q if q in VALID_LENGTHS else 10
	var allowed: Array = UNLOCK_BY_LENGTH.get(play_questions, [5])
	var u := int(d.get("unlock_min", allowed[0]))
	unlock_min = u if u in allowed else allowed[0]
	show_choice_labels = bool(d.get("show_choice_labels", false))
	var l := str(d.get("lang", "zh"))
	lang = l if l in ["zh", "en", "both"] else "zh"
	zh_script = "simp" if str(d.get("zh_script", "trad")) == "simp" else "trad"
	zh_dialect = "cantonese" if str(d.get("zh_dialect", "mandarin")) == "cantonese" else "mandarin"
	speak_style = "word" if str(d.get("speak_style", "sentence")) == "word" else "sentence"
	var evm := str(d.get("en_voice_mode", "buddy"))
	en_voice_mode = evm if evm in VALID_EN_VOICE_MODES else "buddy"
	parent_gate = bool(d.get("parent_gate", true))
	var st = d.get("unlocked_stickers", [])
	unlocked_stickers = st.duplicate() if st is Array else []
	var mu = d.get("unlocked_music", [])
	unlocked_music = mu.duplicate() if mu is Array else []
	var ac = d.get("unlocked_accessories", [])
	unlocked_accessories = ac.duplicate() if ac is Array else []
	var bo = d.get("buddy_outfits", {})
	buddy_outfits = bo.duplicate(true) if bo is Dictionary else {}
	var ps = d.get("placed_stickers", [])
	placed_stickers = ps.duplicate(true) if ps is Array else []
	streak_days = int(d.get("streak_days", 0))
	streak_last_date = str(d.get("streak_last_date", ""))
	completed_rounds = maxi(0, int(d.get("completed_rounds", 0)))
	var aid := str(d.get("animal_id", "bunny"))
	animal_id = aid if aid != "" else "bunny"
	var mp := int(d.get("memory_pairs", 2))
	memory_pairs = mp if mp in VALID_MEMORY_PAIRS else 2

func save_all() -> void:
	var json_str := JSON.stringify(to_dict())
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(json_str)
		f.close()
	if OS.has_feature("web"):
		var storage_iface = JavaScriptBridge.get_interface("hbStorage")
		if storage_iface != null:
			storage_iface.set(WEB_SAVE_KEY, json_str)
		else:
			JavaScriptBridge.eval("window.hbStorage && window.hbStorage.set(%s, %s)" % [JSON.stringify(WEB_SAVE_KEY), JSON.stringify(json_str)], true)

func load_all() -> void:
	var raw := ""
	if OS.has_feature("web"):
		var storage_iface = JavaScriptBridge.get_interface("hbStorage")
		var web_res: Variant = ""
		if storage_iface != null:
			web_res = storage_iface.get(WEB_SAVE_KEY)
		else:
			web_res = JavaScriptBridge.eval("window.hbStorage ? window.hbStorage.get(%s) : ''" % JSON.stringify(WEB_SAVE_KEY), true)
		if web_res is String and web_res != "":
			raw = web_res
	if raw == "" and FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f:
			raw = f.get_as_text()
			f.close()
	if raw != "":
		var parsed = JSON.parse_string(raw)
		if parsed is Dictionary:
			apply_dict(parsed)
