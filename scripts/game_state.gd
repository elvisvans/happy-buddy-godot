extends Node

signal lang_changed
signal state_changed
signal play_lock_changed

const SAVE_SCHEMA_VERSION := 4
const SAVE_PATH := "user://happy_buddy_save.json"
const SAVE_BACKUP_PATH := "user://happy_buddy_save.backup.json"
const WEB_SAVE_KEY := "hb-godot-save-v1"
const WEB_SAVE_BACKUP_KEY := "hb-godot-save-v1-backup"

const VALID_LENGTHS := [5, 10, 15, 20]
const VALID_MEMORY_PAIRS := [2, 3, 6]
const VALID_LIMIT_ROUNDS := [0, 1, 2, 3, 5]
const VALID_LIMIT_MINUTES := [0, 5, 10, 15, 20, 30]
const VALID_COOLDOWN_MINUTES := [5, 10, 15, 30, 60, 0]

const LEARNING_DOMAINS := [
	{"id": "language", "en": "Language & Reading", "zh": "語言與閱讀", "cats": ["phonics", "words"], "suggest_cat": "phonics"},
	{"id": "life",     "en": "Daily Life & Food",  "zh": "生活與常識", "cats": ["food", "home", "clothes", "playground"], "suggest_cat": "food"},
	{"id": "nature",   "en": "Nature & Animals",   "zh": "自然與動物", "cats": ["animals", "treats", "world"], "suggest_cat": "animals"},
	{"id": "math",     "en": "Numbers & Shapes",   "zh": "數感與形狀", "cats": ["numbers", "shapes", "colors"], "suggest_cat": "numbers"},
	{"id": "emotion",  "en": "Emotions & Logic",   "zh": "情緒與思考", "cats": ["feelings", "logic"], "suggest_cat": "feelings"},
]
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

# Parent Play-Limit & Cooldown Lock (persisted across restarts & page reloads!)
var parent_pin: String = "1234"
var limit_enabled: bool = false
var limit_max_rounds: int = 3 # 0 = unlimited
var limit_max_minutes: int = 15 # 0 = unlimited
var limit_cooldown_minutes: int = 15 # 0 = manual PIN unlock only
var limit_rounds_used: int = 0
var limit_play_seconds: int = 0
var limit_locked_until_unix: int = 0 # 0 = unlocked, >0 = unix timestamp, -1 = locked until PIN
var _limit_save_accum: int = 0

# Eye Care & Accessibility (persisted)
var night_warm_mode: bool = false
var reduce_motion: bool = false

# 4-Card Parent Dashboard Analytics (persisted)
var weekly_play_log: Dictionary = {} # "YYYY-MM-DD" -> {"seconds": int, "rounds": int}
var vocab_mastery: Dictionary = {"zh": {}, "en": {}} # lang -> {item_id -> {"seen": int, "right": int, "last_day": String}}
var domain_stats: Dictionary = {} # domain_id -> {"played": int, "right": int}

const VALID_EN_VOICE_MODES := ["buddy", "random", "bunny", "cat", "dog", "dino", "shark", "bear", "pig"]
const MAX_PLACED_STICKERS := 60

# Collections & Streak (persisted)
var unlocked_stickers: Array = []
var unlocked_music: Array = []
var unlocked_accessories: Array = []
var buddy_outfits: Dictionary = {} # animal_id -> {"head": acc_id, "face": acc_id, "neck": acc_id}
var placed_stickers: Array = [] # [{"id": String, "x": float, "y": float}] normalized 0..1 on Quiet Book canvas
var total_play_days: int = 0
var last_play_date: String = ""
var streak_days: int = 0
var streak_last_date: String = ""
var completed_rounds: int = 0
var today_adventure: Dictionary = {} # {"date": "YYYY-MM-DD", "theme_id": String, "current_step": 1..3, "step1_done": bool, "step2_done": bool, "step3_done": bool, "step1_progress": int, "step2_progress": int, "picked_sticker_id": String, "completed": bool}
var cottage_decor: Dictionary = {"bed": [], "table": [], "window": []} # zone_id -> Array of sticker_ids (max 2 each)
var cottage_learned_skills: Array = [] # Purely positive learned-together milestones (no hunger/sickness/guilt!)

# Runtime session state
var adventure_active: bool = false
var adventure_step: int = 0 # 1=Discover | 2=Hands-on | 3=Create & Goodnight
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
var last_reward: Dictionary = {} # {"type": "sticker"|"accessory"|"music", "item": Dict}
var pending_reward_choices: Array = [] # Visible self-pick choices [{"type": "sticker"|"accessory", "item": Dict}]
var schema_version: int = SAVE_SCHEMA_VERSION
var last_migration_status: String = "none" # "none" | "migrated" | "failed_kept_old" | "corrupt_kept_backup" | "corrupt_ignored"
var _migration_override: Callable = Callable()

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

func is_base_sticker(sid: String) -> bool:
	for s in GameData.BASE_STICKERS:
		if s["id"] == sid:
			return true
	return false

func is_sticker_unlocked(sid: String) -> bool:
	if is_base_sticker(sid):
		return true
	return sid in unlocked_stickers

func is_music_unlocked(mid: String) -> bool:
	for m in GameData.all_music():
		if m["id"] == mid:
			return true
	return mid in unlocked_music

func is_accessory_unlocked(acc_id: String) -> bool:
	for a in GameData.BASE_ACCESSORIES:
		if a["id"] == acc_id:
			return true
	return acc_id in unlocked_accessories

func unlocked_sticker_count() -> int:
	var count := 0
	for s in GameData.all_stickers():
		if is_sticker_unlocked(s["id"]):
			count += 1
	return count

func sticker_progress() -> String:
	return "%d/%d" % [unlocked_sticker_count(), GameData.all_stickers().size()]

func music_progress() -> String:
	var n := GameData.all_music().size()
	if lang == "en":
		return "%d songs" % n
	elif lang == "both":
		return "%d ♪" % n
	return GameData.fmt_zh("%d 首" % n, zh_script)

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
	var tk := today_key()
	var day_entry: Dictionary = weekly_play_log.get(tk, {"seconds": 0, "rounds": 0})
	day_entry["rounds"] = int(day_entry.get("rounds", 0)) + 1
	weekly_play_log[tk] = day_entry
	_prune_weekly_log()
	if limit_enabled and not is_play_locked():
		limit_rounds_used += 1
		if limit_max_rounds > 0 and limit_rounds_used >= limit_max_rounds:
			trigger_cooldown_lock()
			return
	save_all()
	state_changed.emit()

func today_key(unix_override: int = -1) -> String:
	var dt := Time.get_date_dict_from_unix_time(unix_override) if unix_override > 0 else Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [dt["year"], dt["month"], dt["day"]]

func _prune_weekly_log() -> void:
	var keys: Array = weekly_play_log.keys()
	keys.sort()
	while keys.size() > 14:
		var oldest: String = str(keys.pop_front())
		weekly_play_log.erase(oldest)

func set_night_warm_mode(v: bool) -> void:
	night_warm_mode = v
	save_all()
	state_changed.emit()

func set_reduce_motion(v: bool) -> void:
	reduce_motion = v
	save_all()
	state_changed.emit()

static func domain_for_category(cat_id: String) -> String:
	for dom in LEARNING_DOMAINS:
		if cat_id in dom["cats"]:
			return str(dom["id"])
	return "life"

func record_vocab_attempt(item_id: String, is_correct: bool, cat_id: String = "") -> void:
	if item_id == "":
		return
	var tk := today_key()
	var langs_to_log: Array[String] = []
	if lang == "zh" or lang == "both":
		langs_to_log.append("zh")
	if lang == "en" or lang == "both":
		langs_to_log.append("en")
	for lk in langs_to_log:
		if not vocab_mastery.has(lk) or not (vocab_mastery[lk] is Dictionary):
			vocab_mastery[lk] = {}
		var lang_map: Dictionary = vocab_mastery[lk]
		var rec: Dictionary = lang_map.get(item_id, {"seen": 0, "right": 0, "last_day": tk})
		rec["seen"] = int(rec.get("seen", 0)) + 1
		if is_correct:
			rec["right"] = int(rec.get("right", 0)) + 1
		rec["last_day"] = tk
		lang_map[item_id] = rec
		vocab_mastery[lk] = lang_map

	var dom_id := domain_for_category(cat_id if cat_id != "" else category_id)
	var drec: Dictionary = domain_stats.get(dom_id, {"played": 0, "right": 0})
	drec["played"] = int(drec.get("played", 0)) + 1
	if is_correct:
		drec["right"] = int(drec.get("right", 0)) + 1
	domain_stats[dom_id] = drec
	save_all()

func record_active_play_second(delta_sec: int, now_unix: int = -1) -> bool:
	if delta_sec <= 0:
		return false
	var tk := today_key(now_unix)
	var day_entry: Dictionary = weekly_play_log.get(tk, {"seconds": 0, "rounds": 0})
	day_entry["seconds"] = int(day_entry.get("seconds", 0)) + delta_sec
	weekly_play_log[tk] = day_entry
	_prune_weekly_log()
	_limit_save_accum += delta_sec
	if limit_enabled:
		if is_play_locked(now_unix):
			return true
		limit_play_seconds += delta_sec
		if limit_max_minutes > 0 and limit_play_seconds >= limit_max_minutes * 60:
			trigger_cooldown_lock(now_unix)
			return true
	if _limit_save_accum >= 15:
		_limit_save_accum = 0
		save_all()
	return false

func get_weekly_summary(now_unix: int = -1) -> Dictionary:
	var base_unix := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	var days_played := 0
	var total_sec := 0
	var total_rounds := 0
	var bars: Array = []
	for offset in range(6, -1, -1):
		var u := base_unix - offset * 86400
		var dk := today_key(u)
		var entry: Dictionary = weekly_play_log.get(dk, {})
		var sec := int(entry.get("seconds", 0))
		var rnd := int(entry.get("rounds", 0))
		if sec > 0 or rnd > 0:
			days_played += 1
		total_sec += sec
		total_rounds += rnd
		bars.append({"date": dk, "label": dk.substr(5, 5), "seconds": sec, "rounds": rnd})
	return {
		"days_played": days_played,
		"total_seconds": total_sec,
		"total_minutes": int(roundf(float(total_sec) / 60.0)),
		"total_rounds": total_rounds,
		"daily_bars": bars,
	}

func get_vocab_tiers(lang_key: String) -> Dictionary:
	var seen_list: Array[String] = []
	var prac_list: Array[String] = []
	var mast_list: Array[String] = []
	var lang_map: Dictionary = vocab_mastery.get(lang_key, {}) if vocab_mastery.get(lang_key, {}) is Dictionary else {}
	for iid in lang_map:
		var rec = lang_map[iid]
		if not (rec is Dictionary):
			continue
		var r := int(rec.get("right", 0))
		var s := int(rec.get("seen", 0))
		if r >= 4:
			mast_list.append(str(iid))
		elif r >= 2:
			prac_list.append(str(iid))
		elif s >= 1:
			seen_list.append(str(iid))
	seen_list.sort()
	prac_list.sort()
	mast_list.sort()
	return {"seen": seen_list, "practicing": prac_list, "mastered": mast_list}

func get_domain_progress() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for dom in LEARNING_DOMAINS:
		var did: String = str(dom["id"])
		var rec: Dictionary = domain_stats.get(did, {"played": 0, "right": 0})
		var played := int(rec.get("played", 0))
		var right := int(rec.get("right", 0))
		var pct := clampi(int(roundf(float(right) / 10.0 * 100.0)), 0, 100) if played > 0 else 0
		out.append({
			"id": did,
			"en": dom["en"],
			"zh": dom["zh"],
			"played": played,
			"right": right,
			"pct": pct,
			"suggest_cat": dom["suggest_cat"],
		})
	return out

func get_coplay_suggestions() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var doms := get_domain_progress()
	# 1. Suggest least-explored domain
	var min_dom: Dictionary = doms[0]
	for d in doms:
		if int(d["played"]) < int(min_dom["played"]):
			min_dom = d
	out.append({
		"cat": str(min_dom["suggest_cat"]),
		"en": "Try '%s' together — talk about 2 items you see at home!" % str(min_dom["en"]),
		"zh": "今天可以一起探索「%s」，順便在生活中找 2 個一樣的東西喔！" % str(min_dom["zh"]),
	})
	# 2. Suggest practicing vocabulary word
	var prac_zh: Array = get_vocab_tiers("zh")["practicing"]
	var prac_en: Array = get_vocab_tiers("en")["practicing"]
	var pick_id := str(prac_zh[0]) if not prac_zh.is_empty() else (str(prac_en[0]) if not prac_en.is_empty() else "apple")
	var it: Dictionary = GameData.get_item(pick_id)
	out.append({
		"cat": "all",
		"en": "Practice word: Say '%s' aloud together and let your child point to it!" % str(it.get("en", "Apple")),
		"zh": "生活共玩詞彙：吃飯或散步時一起大聲唸出「%s / %s」並指給彼此看！" % [str(it.get("zh", "蘋果")), str(it.get("en", "Apple"))],
	})
	return out

# ------------------------------------------------------------------------------
# Parent Play-Limit & Cooldown Lock (PIN-protected)
# ------------------------------------------------------------------------------
static func is_valid_pin(pin: String) -> bool:
	if pin.length() != 4:
		return false
	for i in range(4):
		var c := pin.unicode_at(i)
		if c < 48 or c > 57:
			return false
	return true

func verify_parent_pin(pin: String) -> bool:
	return pin == parent_pin

func set_parent_pin(new_pin: String) -> bool:
	if not is_valid_pin(new_pin):
		return false
	parent_pin = new_pin
	save_all()
	state_changed.emit()
	return true

func set_limit_config(max_rounds: int, max_minutes: int, cooldown_minutes: int) -> void:
	limit_max_rounds = max_rounds if max_rounds in VALID_LIMIT_ROUNDS else 3
	limit_max_minutes = max_minutes if max_minutes in VALID_LIMIT_MINUTES else 15
	limit_cooldown_minutes = cooldown_minutes if cooldown_minutes in VALID_COOLDOWN_MINUTES else 15
	save_all()
	state_changed.emit()

func arm_play_limit(max_rounds: int = -1, max_minutes: int = -1, cooldown_minutes: int = -1) -> void:
	if max_rounds >= 0:
		limit_max_rounds = max_rounds if max_rounds in VALID_LIMIT_ROUNDS else 3
	if max_minutes >= 0:
		limit_max_minutes = max_minutes if max_minutes in VALID_LIMIT_MINUTES else 15
	if cooldown_minutes >= 0:
		limit_cooldown_minutes = cooldown_minutes if cooldown_minutes in VALID_COOLDOWN_MINUTES else 15
	if limit_max_rounds == 0 and limit_max_minutes == 0:
		limit_max_rounds = 3
	limit_enabled = true
	limit_rounds_used = 0
	limit_play_seconds = 0
	limit_locked_until_unix = 0
	_limit_save_accum = 0
	save_all()
	play_lock_changed.emit()
	state_changed.emit()

func trigger_cooldown_lock(now_unix: int = -1) -> void:
	var now := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	if limit_cooldown_minutes <= 0:
		limit_locked_until_unix = -1
	else:
		limit_locked_until_unix = now + limit_cooldown_minutes * 60
	save_all()
	play_lock_changed.emit()
	state_changed.emit()

func unlock_play_limit(disable_rule: bool = false) -> void:
	limit_locked_until_unix = 0
	limit_rounds_used = 0
	limit_play_seconds = 0
	_limit_save_accum = 0
	if disable_rule:
		limit_enabled = false
	save_all()
	play_lock_changed.emit()
	state_changed.emit()

func is_play_locked(now_unix: int = -1) -> bool:
	if limit_locked_until_unix == -1:
		return true
	if limit_locked_until_unix > 0:
		var now := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
		if now < limit_locked_until_unix:
			return true
		# Cooldown expired naturally -> auto-unlock for a fresh play session!
		limit_locked_until_unix = 0
		limit_rounds_used = 0
		limit_play_seconds = 0
		_limit_save_accum = 0
		save_all()
		play_lock_changed.emit()
		state_changed.emit()
	return false

func cooldown_remaining_seconds(now_unix: int = -1) -> int:
	if limit_locked_until_unix == -1:
		return -1
	if limit_locked_until_unix <= 0:
		return 0
	var now := now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	return maxi(0, limit_locked_until_unix - now)

func limit_remaining_rounds() -> int:
	if not limit_enabled or limit_max_rounds <= 0:
		return -1
	return maxi(0, limit_max_rounds - limit_rounds_used)

func limit_remaining_play_seconds() -> int:
	if not limit_enabled or limit_max_minutes <= 0:
		return -1
	return maxi(0, limit_max_minutes * 60 - limit_play_seconds)

func tick_play_limit(delta_sec: int, now_unix: int = -1) -> bool:
	if not limit_enabled or delta_sec <= 0:
		return false
	if is_play_locked(now_unix):
		return true
	limit_play_seconds += delta_sec
	_limit_save_accum += delta_sec
	if limit_max_minutes > 0 and limit_play_seconds >= limit_max_minutes * 60:
		trigger_cooldown_lock(now_unix)
		return true
	if _limit_save_accum >= 15:
		_limit_save_accum = 0
		save_all()
	return false

static func format_mm_ss(total_sec: int) -> String:
	var s := maxi(0, total_sec)
	var mins := s / 60
	var secs := s % 60
	return "%02d:%02d" % [mins, secs]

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

func add_placed_sticker(sid: String, nx: float, ny: float) -> bool:
	# Never silently delete/evict the child's earliest sticker!
	if placed_stickers.size() >= MAX_PLACED_STICKERS:
		return false
	placed_stickers.append({"id": sid, "x": clampf(nx, 0.08, 0.92), "y": clampf(ny, 0.12, 0.88)})
	save_all()
	state_changed.emit()
	return true

func remove_placed_sticker(idx: int) -> bool:
	if idx < 0 or idx >= placed_stickers.size():
		return false
	placed_stickers.remove_at(idx)
	save_all()
	state_changed.emit()
	return true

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

static func _date_to_day_index(date_str: String) -> int:
	var parts := date_str.split("-")
	if parts.size() != 3:
		return -1
	var y := int(parts[0])
	var m := int(parts[1])
	var d := int(parts[2])
	if y < 1970 or m < 1 or m > 12 or d < 1 or d > 31:
		return -1
	var unix_t := Time.get_unix_time_from_datetime_dict({"year": y, "month": m, "day": d, "hour": 12, "minute": 0, "second": 0})
	return int(floor(float(unix_t) / 86400.0))

func days_since_last_play(now_unix: int = -1) -> int:
	var prev_date := last_play_date if last_play_date != "" else streak_last_date
	if prev_date == "":
		return 0
	var prev_idx := _date_to_day_index(prev_date)
	var today_idx := _date_to_day_index(today_key(now_unix))
	if prev_idx < 0 or today_idx < 0:
		return 0
	return maxi(0, today_idx - prev_idx)

func is_returning_after_break(now_unix: int = -1) -> bool:
	return total_play_days > 0 and days_since_last_play(now_unix) >= 2

func record_play_day(now_unix: int = -1) -> void:
	var today := today_key(now_unix)
	var prev_date := last_play_date if last_play_date != "" else streak_last_date
	total_play_days = maxi(total_play_days, streak_days)
	if prev_date == today:
		if total_play_days <= 0:
			total_play_days = 1
			streak_days = 1
		last_play_date = today
		streak_last_date = today
		return
	# Cumulative "days played together": never resets or subtracts even after a multi-day break!
	total_play_days += 1
	streak_days = total_play_days
	last_play_date = today
	streak_last_date = today
	save_all()
	state_changed.emit()

func bump_streak(now_unix: int = -1) -> void:
	record_play_day(now_unix)

# ------------------------------------------------------------------------------
# Today's Little Adventure (今日小冒險 — Same daily theme, 3 footprints, resumable)
# ------------------------------------------------------------------------------
func ensure_today_adventure(now_unix: int = -1) -> Dictionary:
	var today := today_key(now_unix)
	if today_adventure is Dictionary and str(today_adventure.get("date", "")) == today:
		var saved_tid := str(today_adventure.get("theme_id", ""))
		var valid_tid := false
		for th in GameData.ADVENTURE_THEMES:
			if str(th["id"]) == saved_tid:
				valid_tid = true
				break
		if valid_tid:
			return today_adventure
	var day_idx := _date_to_day_index(today)
	if day_idx < 0:
		day_idx = 0
	var picked_theme := GameData.get_adventure_theme_by_index(day_idx)
	today_adventure = {
		"date": today,
		"theme_id": str(picked_theme["id"]),
		"current_step": 1,
		"step1_done": false,
		"step2_done": false,
		"step3_done": false,
		"step1_progress": 0,
		"step2_progress": 0,
		"picked_sticker_id": "",
		"completed": false,
	}
	return today_adventure

func get_today_adventure_theme(now_unix: int = -1) -> Dictionary:
	var adv := ensure_today_adventure(now_unix)
	return GameData.get_adventure_theme(str(adv.get("theme_id", "")))

func get_adventure_completed_steps(now_unix: int = -1) -> int:
	var adv := ensure_today_adventure(now_unix)
	return int(bool(adv.get("step1_done", false))) + int(bool(adv.get("step2_done", false))) + int(bool(adv.get("step3_done", false)))

func get_adventure_next_step(now_unix: int = -1) -> int:
	var adv := ensure_today_adventure(now_unix)
	if not bool(adv.get("step1_done", false)):
		return 1
	if not bool(adv.get("step2_done", false)):
		return 2
	return 3

func is_adventure_active() -> bool:
	return adventure_active and adventure_step in [1, 2, 3]

func enter_adventure_step(step_num: int, now_unix: int = -1) -> Dictionary:
	var adv := ensure_today_adventure(now_unix)
	adventure_active = true
	adventure_step = clampi(step_num, 1, 3)
	adv["current_step"] = adventure_step
	today_adventure = adv
	save_all()
	state_changed.emit()
	return adv

func record_adventure_substep(step_num: int, sub_done: int, now_unix: int = -1) -> void:
	var adv := ensure_today_adventure(now_unix)
	if step_num == 1:
		adv["step1_progress"] = clampi(sub_done, 0, 3)
	elif step_num == 2:
		adv["step2_progress"] = clampi(sub_done, 0, 3)
	today_adventure = adv
	save_all()

func complete_adventure_step(step_num: int, now_unix: int = -1) -> void:
	var adv := ensure_today_adventure(now_unix)
	if step_num == 1:
		adv["step1_done"] = true
		adv["step1_progress"] = 3
		adv["current_step"] = 2 if not bool(adv.get("step2_done", false)) else 3
	elif step_num == 2:
		adv["step2_done"] = true
		adv["step2_progress"] = 3
		adv["current_step"] = 3
	elif step_num == 3:
		adv["step3_done"] = true
		adv["completed"] = true
		adv["current_step"] = 3
		today_adventure = adv
		record_play_day(now_unix)
		record_completed_round()
		return
	today_adventure = adv
	save_all()
	state_changed.emit()

func set_adventure_picked_sticker(sid: String, now_unix: int = -1) -> void:
	if sid == "":
		return
	var adv := ensure_today_adventure(now_unix)
	adv["picked_sticker_id"] = sid
	today_adventure = adv
	if not is_base_sticker(sid) and not (sid in unlocked_stickers):
		unlocked_stickers.append(sid)
	save_all()
	state_changed.emit()

func leave_adventure() -> void:
	if adventure_active:
		adventure_active = false
		adventure_step = 0
		save_all()
		state_changed.emit()

func reset_today_adventure_steps(now_unix: int = -1) -> Dictionary:
	var adv := ensure_today_adventure(now_unix)
	adv["current_step"] = 1
	adv["step1_done"] = false
	adv["step2_done"] = false
	adv["step3_done"] = false
	adv["step1_progress"] = 0
	adv["step2_progress"] = 0
	adv["picked_sticker_id"] = ""
	adv["completed"] = false
	today_adventure = adv
	save_all()
	state_changed.emit()
	return adv

# ------------------------------------------------------------------------------
# Buddy's Cozy Cottage (夥伴溫暖小屋 — Gentle zone decorating & positive milestones)
# ------------------------------------------------------------------------------
func _normalize_cottage_decor(raw: Variant) -> Dictionary:
	var out := {}
	for z in GameData.COTTAGE_ZONES:
		var zid: String = str(z["id"])
		var max_n: int = int(z.get("max_items", 2))
		var clean_arr: Array = []
		if raw is Dictionary and raw.has(zid) and raw[zid] is Array:
			for entry in raw[zid]:
				var sid := str(entry)
				if sid != "" and clean_arr.size() < max_n:
					clean_arr.append(sid)
		out[zid] = clean_arr
	return out

func get_cottage_zone_items(zone_id: String) -> Array:
	cottage_decor = _normalize_cottage_decor(cottage_decor)
	var arr = cottage_decor.get(zone_id, [])
	return arr.duplicate() if arr is Array else []

func get_cottage_total_items() -> int:
	cottage_decor = _normalize_cottage_decor(cottage_decor)
	var total := 0
	for z in GameData.COTTAGE_ZONES:
		total += (cottage_decor.get(str(z["id"]), []) as Array).size()
	return total

func get_cottage_max_items() -> int:
	var total := 0
	for z in GameData.COTTAGE_ZONES:
		total += int(z.get("max_items", 2))
	return total

func cottage_progress() -> String:
	return "%d/%d" % [get_cottage_total_items(), get_cottage_max_items()]

func place_cottage_sticker(zone_id: String, sticker_id: String, slot_idx: int = -1) -> bool:
	var valid_zone := false
	var max_n := 2
	for z in GameData.COTTAGE_ZONES:
		if str(z["id"]) == zone_id:
			valid_zone = true
			max_n = int(z.get("max_items", 2))
			break
	if not valid_zone:
		return false
	if not is_sticker_unlocked(sticker_id) or GameData.get_sticker(sticker_id).is_empty():
		return false
	cottage_decor = _normalize_cottage_decor(cottage_decor)
	var arr: Array = cottage_decor[zone_id]
	if slot_idx >= 0 and slot_idx < arr.size():
		arr[slot_idx] = sticker_id
	elif arr.size() < max_n:
		arr.append(sticker_id)
	else:
		return false
	cottage_decor[zone_id] = arr
	if not ("decorated_home" in cottage_learned_skills):
		cottage_learned_skills.append("decorated_home")
	save_all()
	state_changed.emit()
	return true

func remove_cottage_sticker(zone_id: String, slot_idx: int) -> bool:
	cottage_decor = _normalize_cottage_decor(cottage_decor)
	if not cottage_decor.has(zone_id):
		return false
	var arr: Array = cottage_decor[zone_id]
	if slot_idx < 0 or slot_idx >= arr.size():
		return false
	arr.remove_at(slot_idx)
	cottage_decor[zone_id] = arr
	save_all()
	state_changed.emit()
	return true

func unlock_buddy_skill(skill_id: String) -> void:
	if skill_id == "":
		return
	if not (skill_id in cottage_learned_skills):
		cottage_learned_skills.append(skill_id)
		save_all()
		state_changed.emit()

func has_buddy_milestone(skill_id: String) -> bool:
	if skill_id in cottage_learned_skills:
		return true
	match skill_id:
		"grew_flower":
			return meadow_stage() >= 1
		"picked_outfit":
			return (not get_buddy_outfit(animal_id).is_empty()) or (not unlocked_accessories.is_empty())
		"decorated_home":
			return get_cottage_total_items() >= 1
		"shared_adventure":
			return bool(today_adventure.get("completed", false)) or completed_rounds >= 1
		_:
			return false

func get_buddy_positive_milestones() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in GameData.COTTAGE_MILESTONES:
		var mid: String = str(m["id"])
		out.append({
			"id": mid,
			"en": str(m["en"]),
			"zh": str(m["zh"]),
			"icon": str(m["icon"]),
			"learned": has_buddy_milestone(mid),
		})
	return out

func switch_active_buddy(new_animal_id: String) -> bool:
	var valid := false
	for a in GameData.ANIMALS:
		if str(a["id"]) == new_animal_id:
			valid = true
			break
	if not valid:
		return false
	# Switching buddies NEVER clears learning progress, collections, adventure, or cottage decor!
	animal_id = new_animal_id
	save_all()
	state_changed.emit()
	return true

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
	# All 14 songs (6 base + 8 extra) are freely open from the first visit!
	return {}

func pick_random_locked_music() -> Dictionary:
	# All 14 songs are freely playable without gacha/unlock gating.
	return {}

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

func locked_stickers() -> Array:
	var pool: Array = []
	for s in GameData.all_stickers():
		if not is_sticker_unlocked(s["id"]):
			pool.append(s)
	return pool

func locked_accessories() -> Array:
	var pool: Array = []
	for a in GameData.UNLOCK_ACCESSORIES:
		if not (a["id"] in unlocked_accessories):
			pool.append(a)
	return pool

func build_reward_choices(count: int = 3) -> Array:
	var target := clampi(count, 1, 3)
	var st_pool := locked_stickers()
	var ac_pool := locked_accessories()
	st_pool.shuffle()
	ac_pool.shuffle()

	var choices: Array = []
	if st_pool.is_empty() and ac_pool.is_empty():
		return choices

	if not st_pool.is_empty() and not ac_pool.is_empty():
		# Show a joyful visible mix of stickers + dress-up accessory so the child chooses freely!
		var want_st := mini(st_pool.size(), maxi(1, target - 1))
		var want_ac := mini(ac_pool.size(), target - want_st)
		while want_st + want_ac < target and want_st < st_pool.size():
			want_st += 1
		while want_st + want_ac < target and want_ac < ac_pool.size():
			want_ac += 1
		for i in range(want_st):
			choices.append({"type": "sticker", "item": st_pool[i]})
		for j in range(want_ac):
			choices.append({"type": "accessory", "item": ac_pool[j]})
	elif not st_pool.is_empty():
		for i in range(mini(target, st_pool.size())):
			choices.append({"type": "sticker", "item": st_pool[i]})
	else:
		for j in range(mini(target, ac_pool.size())):
			choices.append({"type": "accessory", "item": ac_pool[j]})
	return choices

func prepare_reward_choices(count: int = 3) -> Array:
	last_reward = {}
	pending_reward_choices = build_reward_choices(count)
	return pending_reward_choices

func try_prepare_reward_choices(rights: int, count: int = 3) -> Array:
	last_reward = {}
	var is_first_reward := unlocked_stickers.is_empty() and unlocked_accessories.is_empty()
	if not is_first_reward and rights < unlock_min:
		pending_reward_choices = []
		return []
	return prepare_reward_choices(count)

func claim_reward_choice(choice_idx: int) -> Dictionary:
	if choice_idx < 0 or choice_idx >= pending_reward_choices.size():
		return {}
	var chosen: Dictionary = (pending_reward_choices[choice_idx] as Dictionary).duplicate(true)
	# Clear immediately so double-tap or screen rebuild can never claim twice
	pending_reward_choices = []
	var rtype := str(chosen.get("type", ""))
	var item: Dictionary = chosen.get("item", {})
	var iid := str(item.get("id", ""))
	if iid == "":
		return {}
	if rtype == "sticker":
		if not is_base_sticker(iid) and not (iid in unlocked_stickers):
			unlocked_stickers.append(iid)
	elif rtype == "accessory":
		if not (iid in unlocked_accessories):
			unlocked_accessories.append(iid)
	else:
		return {}
	last_reward = chosen
	save_all()
	state_changed.emit()
	return last_reward

func unlock_any_reward() -> Dictionary:
	last_reward = {}
	pending_reward_choices = []
	var st := pick_random_locked_sticker()
	var mu := pick_random_locked_music()
	var ac := pick_random_locked_accessory()
	if st.is_empty() and mu.is_empty() and ac.is_empty():
		return {}

	var choice := ""
	# Toddler pacing: Game 1 -> Sticker, Game 2 -> Accessory (all songs open!), then joyful mix!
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
	var is_first_reward := unlocked_stickers.is_empty() and unlocked_accessories.is_empty()
	if not is_first_reward and rights < unlock_min:
		return {}
	return unlock_any_reward()

func available_music_tracks() -> Array:
	return GameData.all_music()

func to_dict() -> Dictionary:
	return {
		"schema_version": SAVE_SCHEMA_VERSION,
		"play_questions": play_questions,
		"unlock_min": unlock_min,
		"show_choice_labels": show_choice_labels,
		"lang": lang,
		"zh_script": zh_script,
		"zh_dialect": zh_dialect,
		"speak_style": speak_style,
		"en_voice_mode": en_voice_mode,
		"parent_gate": parent_gate,
		"parent_pin": parent_pin,
		"limit_enabled": limit_enabled,
		"limit_max_rounds": limit_max_rounds,
		"limit_max_minutes": limit_max_minutes,
		"limit_cooldown_minutes": limit_cooldown_minutes,
		"limit_rounds_used": limit_rounds_used,
		"limit_play_seconds": limit_play_seconds,
		"limit_locked_until_unix": limit_locked_until_unix,
		"night_warm_mode": night_warm_mode,
		"reduce_motion": reduce_motion,
		"weekly_play_log": weekly_play_log,
		"vocab_mastery": vocab_mastery,
		"domain_stats": domain_stats,
		"unlocked_stickers": unlocked_stickers,
		"unlocked_music": unlocked_music,
		"unlocked_accessories": unlocked_accessories,
		"buddy_outfits": buddy_outfits,
		"placed_stickers": placed_stickers,
		"total_play_days": total_play_days,
		"last_play_date": last_play_date,
		"streak_days": streak_days,
		"streak_last_date": streak_last_date,
		"completed_rounds": completed_rounds,
		"today_adventure": today_adventure,
		"cottage_decor": _normalize_cottage_decor(cottage_decor),
		"cottage_learned_skills": cottage_learned_skills,
		"animal_id": animal_id,
		"memory_pairs": memory_pairs,
	}

func apply_dict(d: Dictionary) -> void:
	if d.is_empty():
		return
	var det_v := detect_schema_version(d)
	schema_version = clampi(det_v, 1, SAVE_SCHEMA_VERSION) if det_v >= 1 else SAVE_SCHEMA_VERSION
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
	var pp := str(d.get("parent_pin", "1234"))
	parent_pin = pp if is_valid_pin(pp) else "1234"
	limit_enabled = bool(d.get("limit_enabled", false))
	var lmr := int(d.get("limit_max_rounds", 3))
	limit_max_rounds = lmr if lmr in VALID_LIMIT_ROUNDS else 3
	var lmm := int(d.get("limit_max_minutes", 15))
	limit_max_minutes = lmm if lmm in VALID_LIMIT_MINUTES else 15
	var lcm := int(d.get("limit_cooldown_minutes", 15))
	limit_cooldown_minutes = lcm if lcm in VALID_COOLDOWN_MINUTES else 15
	limit_rounds_used = maxi(0, int(d.get("limit_rounds_used", 0)))
	limit_play_seconds = maxi(0, int(d.get("limit_play_seconds", 0)))
	limit_locked_until_unix = int(d.get("limit_locked_until_unix", 0))
	night_warm_mode = bool(d.get("night_warm_mode", false))
	reduce_motion = bool(d.get("reduce_motion", false))
	var wpl = d.get("weekly_play_log", {})
	weekly_play_log = wpl.duplicate(true) if wpl is Dictionary else {}
	var vm = d.get("vocab_mastery", {})
	if vm is Dictionary:
		vocab_mastery = {
			"zh": (vm.get("zh", {}) as Dictionary).duplicate(true) if vm.get("zh", {}) is Dictionary else {},
			"en": (vm.get("en", {}) as Dictionary).duplicate(true) if vm.get("en", {}) is Dictionary else {},
		}
	else:
		vocab_mastery = {"zh": {}, "en": {}}
	var ds = d.get("domain_stats", {})
	domain_stats = ds.duplicate(true) if ds is Dictionary else {}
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
	streak_days = maxi(0, int(d.get("streak_days", 0)))
	streak_last_date = str(d.get("streak_last_date", ""))
	total_play_days = maxi(maxi(0, int(d.get("total_play_days", 0))), streak_days)
	var lpd := str(d.get("last_play_date", ""))
	last_play_date = lpd if lpd != "" else streak_last_date
	completed_rounds = maxi(0, int(d.get("completed_rounds", 0)))
	var ta = d.get("today_adventure", {})
	today_adventure = ta.duplicate(true) if ta is Dictionary else {}
	cottage_decor = _normalize_cottage_decor(d.get("cottage_decor", {}))
	var cls = d.get("cottage_learned_skills", [])
	cottage_learned_skills = cls.duplicate() if cls is Array else []
	var aid := str(d.get("animal_id", "bunny"))
	animal_id = aid if aid != "" else "bunny"
	var mp := int(d.get("memory_pairs", 2))
	memory_pairs = mp if mp in VALID_MEMORY_PAIRS else 2

static func detect_schema_version(d: Dictionary) -> int:
	if not d.has("schema_version"):
		return 1
	var raw_v = d.get("schema_version")
	if raw_v is int:
		return raw_v if raw_v >= 1 else -1
	if raw_v is float and is_equal_approx(raw_v, floor(raw_v)):
		var iv := int(raw_v)
		return iv if iv >= 1 else -1
	return -1

static func needs_migration(d: Dictionary) -> bool:
	if not d.has("schema_version"):
		return true
	var v := detect_schema_version(d)
	return v < SAVE_SCHEMA_VERSION

func migrate_save_dict(d: Dictionary) -> Dictionary:
	if d.is_empty():
		return {"ok": false, "data": {}, "from_version": 0, "to_version": SAVE_SCHEMA_VERSION, "error": "empty_save"}
	var from_v := detect_schema_version(d)
	if from_v < 1:
		return {"ok": false, "data": {}, "from_version": from_v, "to_version": SAVE_SCHEMA_VERSION, "error": "invalid_schema_version"}
	if from_v > SAVE_SCHEMA_VERSION:
		return {"ok": false, "data": {}, "from_version": from_v, "to_version": SAVE_SCHEMA_VERSION, "error": "unsupported_future_version"}

	var working: Dictionary = d.duplicate(true)
	if _migration_override.is_valid():
		var custom_res = _migration_override.call(working, from_v)
		if not (custom_res is Dictionary) or not bool(custom_res.get("ok", false)):
			var err_msg := str(custom_res.get("error", "migration_step_failed")) if custom_res is Dictionary else "migration_step_failed"
			return {"ok": false, "data": {}, "from_version": from_v, "to_version": SAVE_SCHEMA_VERSION, "error": err_msg}
		var custom_data = custom_res.get("data", null)
		if not (custom_data is Dictionary) or (custom_data as Dictionary).is_empty():
			return {"ok": false, "data": {}, "from_version": from_v, "to_version": SAVE_SCHEMA_VERSION, "error": "invalid_migrated_payload"}
		working = custom_data

	var cur_v := from_v
	while cur_v < SAVE_SCHEMA_VERSION:
		if cur_v == 1:
			working = _migrate_v1_to_v2(working)
		elif cur_v == 2:
			working = _migrate_v2_to_v3(working)
		elif cur_v == 3:
			working = _migrate_v3_to_v4(working)
		cur_v += 1

	working["schema_version"] = SAVE_SCHEMA_VERSION
	return {"ok": true, "data": working, "from_version": from_v, "to_version": SAVE_SCHEMA_VERSION, "error": ""}

static func _migrate_v1_to_v2(d: Dictionary) -> Dictionary:
	var out := d.duplicate(true)
	var old_streak := maxi(0, int(out.get("streak_days", 0)))
	var cur_total := maxi(0, int(out.get("total_play_days", 0)))
	out["total_play_days"] = maxi(cur_total, old_streak)
	var old_last := str(out.get("streak_last_date", ""))
	if str(out.get("last_play_date", "")) == "":
		out["last_play_date"] = old_last
	out["schema_version"] = 2
	return out

static func _migrate_v2_to_v3(d: Dictionary) -> Dictionary:
	var out := d.duplicate(true)
	if not out.has("today_adventure") or not (out["today_adventure"] is Dictionary):
		out["today_adventure"] = {}
	out["schema_version"] = 3
	return out

static func _migrate_v3_to_v4(d: Dictionary) -> Dictionary:
	var out := d.duplicate(true)
	if not out.has("cottage_decor") or not (out["cottage_decor"] is Dictionary):
		out["cottage_decor"] = {"bed": [], "table": [], "window": []}
	if not out.has("cottage_learned_skills") or not (out["cottage_learned_skills"] is Array):
		out["cottage_learned_skills"] = []
	out["schema_version"] = 4
	return out

func _web_storage_get(key: String) -> String:
	if not OS.has_feature("web"):
		return ""
	var storage_iface = JavaScriptBridge.get_interface("hbStorage")
	var web_res: Variant = ""
	if storage_iface != null:
		web_res = storage_iface.get(key)
	else:
		web_res = JavaScriptBridge.eval("window.hbStorage ? window.hbStorage.get(%s) : ''" % JSON.stringify(key), true)
	return web_res if web_res is String else ""

func _web_storage_set(key: String, val: String) -> void:
	if not OS.has_feature("web"):
		return
	var storage_iface = JavaScriptBridge.get_interface("hbStorage")
	if storage_iface != null:
		storage_iface.set(key, val)
	else:
		JavaScriptBridge.eval("window.hbStorage && window.hbStorage.set(%s, %s)" % [JSON.stringify(key), JSON.stringify(val)], true)

func _write_save_backup(raw_json: String) -> bool:
	if raw_json.strip_edges() == "":
		return false
	var check = JSON.parse_string(raw_json)
	if not (check is Dictionary) or (check as Dictionary).is_empty():
		return false
	var wrote := false
	var bf := FileAccess.open(SAVE_BACKUP_PATH, FileAccess.WRITE)
	if bf:
		bf.store_string(raw_json)
		bf.close()
		wrote = true
	if OS.has_feature("web"):
		_web_storage_set(WEB_SAVE_BACKUP_KEY, raw_json)
		wrote = true
	return wrote

func _read_save_backup() -> String:
	var raw := _web_storage_get(WEB_SAVE_BACKUP_KEY)
	if raw == "" and FileAccess.file_exists(SAVE_BACKUP_PATH):
		var bf := FileAccess.open(SAVE_BACKUP_PATH, FileAccess.READ)
		if bf:
			raw = bf.get_as_text()
			bf.close()
	return raw

func save_all() -> void:
	var json_str := JSON.stringify(to_dict())
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(json_str)
		f.close()
	_web_storage_set(WEB_SAVE_KEY, json_str)

func load_all() -> void:
	last_migration_status = "none"
	var raw := _web_storage_get(WEB_SAVE_KEY)
	if raw == "" and FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f:
			raw = f.get_as_text()
			f.close()
	if raw == "":
		return

	var parsed = JSON.parse_string(raw)
	if not (parsed is Dictionary) or (parsed as Dictionary).is_empty():
		# Corrupt or empty save: NEVER overwrite existing backup and NEVER write blank data!
		push_warning("Happy Buddy: save data is corrupted; preserving backup and skipping blank overwrite.")
		var bak_raw := _read_save_backup()
		if bak_raw != "":
			var bak_parsed = JSON.parse_string(bak_raw)
			if bak_parsed is Dictionary and not (bak_parsed as Dictionary).is_empty():
				apply_dict(bak_parsed)
				last_migration_status = "corrupt_kept_backup"
				return
		last_migration_status = "corrupt_ignored"
		return

	var save_dict: Dictionary = parsed
	var det_v := detect_schema_version(save_dict)
	if needs_migration(save_dict) or det_v > SAVE_SCHEMA_VERSION:
		# Back up raw legacy/older save BEFORE attempting migration (skip if schema_version itself is invalid/corrupt)
		if det_v >= 1 and det_v <= SAVE_SCHEMA_VERSION:
			_write_save_backup(raw)
		var mig := migrate_save_dict(save_dict)
		if bool(mig.get("ok", false)):
			apply_dict(mig["data"])
			last_migration_status = "migrated"
			save_all()
		else:
			# Migration failed: keep using the old save in memory and NEVER overwrite with blank data
			push_warning("Happy Buddy: save migration failed (%s); keeping old save intact." % str(mig.get("error", "")))
			apply_dict(save_dict)
			last_migration_status = "failed_kept_old"
		return

	apply_dict(save_dict)
