extends Control

# Happy Buddy — True Wool-Felt Toy Game (Zero Webpage DNA!)
# - Living Wool-Felt Village Meadow Hub (7 buddies in the grass + 5 toy landmarks + zoom-in transitions)
# - Tactile Playroom (Hanging Star Garland + Cloud Speech Bubble + Wooden Toy Tray + Tap OR Drag-to-Buddy!)
# - Physical Toy Reactions (Wearable Hats/Glasses, Physics Bouncing Ball, Soap Bubble Bath, Munch/Hug/Sleep)
# - Living Find-It Diorama (Micro-parallax, per-item toy animations, golden felt aura hints)
# - 7-Buddy Dance Party & Spinning Wool-Felt Record Player
# - Interactive Free-Stick Quiet-Book Sticker Canvas + 3-Book Flip Album

var _stage: FeltStage
var _screen_host: Control
var _modal_layer: Control

var _current_screen: String = "title"
var _locked: bool = false
var _misses: int = 0
var _question_missed: bool = false
var _combo_streak: int = 0
var _last_drag_sparkle_ms: int = 0
var _recent_round_ids: Array = []
var _find_used_targets: Array = []
var _find_active_props: Array = []
var _current_round: Dictionary = {}

# Live references across screens
var _play_buddy: FeltPuppets.FeltBuddy
var _play_bubble: ToyWidgets.FeltSpeechBubble
var _play_visual_holder: CenterContainer
var _play_tray_row: Container
var _play_tray_wrap: Control
var _play_wood_tray: ToyWidgets.WoodenToyTray
var _play_find_stage: Control
var _play_garland: ToyWidgets.StarGarland
var _play_practice_lbl: Label
var _play_music_btn: Button
var _hint_tween: Tween
var _find_bob_tweens: Array = []

# Responsive Web layout state (Windows Desktop stays locked to "desktop" 1024x768)
var _layout_profile: String = "desktop" # desktop | ipad_land | ipad_port | phone_port | phone_land
var _in_responsive_update: bool = false
var _outer_margin: MarginContainer
var _active_playboard_kind: String = ""
var _active_playboard_origin: Vector2 = Vector2(-1, -1)

# Music party live refs
var _party_buddies: Array = []
var _party_player: ToyWidgets.FeltRecordPlayer
var _party_note_timer: float = 0.0

# Quiet book state
var _sticker_tab: String = "canvas" # "canvas" | "album"
var _sticker_book_idx: int = 0

# Memory Match live refs & state
var _memory_board_gen: int = 0
var _memory_locked: bool = false
var _memory_cards: Array = [] # [{"id": String, "flipped": bool, "matched": bool, "node": ToyWidgets.FeltMemoryCard}]
var _memory_flipped: Array = [] # Array[int]
var _memory_grid: GridContainer
var _memory_title_lbl: Label
var _memory_sub_lbl: Label
var _memory_prog_lbl: Label
var _memory_restart_btn: Button
var _memory_lang_btn: Button
var _memory_music_btn: Button
var _memory_size_btns: Dictionary = {}

const FIND_ITEM_ANCHORS := {
	"home": {
		"clock": Vector2(0.26, 0.22),
		"door": Vector2(0.10, 0.65),
		"lamp": Vector2(0.28, 0.44),
		"book": Vector2(0.68, 0.45),
		"bed": Vector2(0.24, 0.78),
		"chair": Vector2(0.76, 0.78),
		"toy": Vector2(0.41, 0.84),
		"ball": Vector2(0.58, 0.86),
	},
	"playground": {
		"sun": Vector2(0.82, 0.16),
		"tree": Vector2(0.20, 0.58),
		"swing": Vector2(0.42, 0.58),
		"slide": Vector2(0.62, 0.62),
		"carousel": Vector2(0.82, 0.60),
		"flower": Vector2(0.16, 0.80),
		"ball": Vector2(0.64, 0.78),
		"bike": Vector2(0.84, 0.76),
	},
	"kitchen": {
		"apple": Vector2(0.57, 0.24),
		"banana": Vector2(0.72, 0.24),
		"cup": Vector2(0.87, 0.24),
		"milk": Vector2(0.29, 0.44),
		"juice": Vector2(0.18, 0.76),
		"bread": Vector2(0.39, 0.78),
		"cake": Vector2(0.61, 0.76),
		"cookie": Vector2(0.82, 0.78),
	},
	"closet": {
		"hat": Vector2(0.32, 0.15),
		"glasses": Vector2(0.68, 0.15),
		"dress": Vector2(0.22, 0.39),
		"shirt": Vector2(0.41, 0.39),
		"coat": Vector2(0.60, 0.39),
		"scarf": Vector2(0.79, 0.39),
		"socks": Vector2(0.34, 0.80),
		"shoes": Vector2(0.66, 0.80),
	},
	"street": {
		"sun": Vector2(0.24, 0.16),
		"cloud": Vector2(0.44, 0.18),
		"plane": Vector2(0.64, 0.16),
		"helicopter": Vector2(0.84, 0.20),
		"car": Vector2(0.18, 0.76),
		"bus": Vector2(0.40, 0.70),
		"truck": Vector2(0.62, 0.78),
		"taxi": Vector2(0.84, 0.72),
	},
	"picnic": {
		"gift": Vector2(0.13, 0.68),
		"watermelon": Vector2(0.36, 0.64),
		"pizza": Vector2(0.56, 0.62),
		"ice-cream": Vector2(0.76, 0.64),
		"strawberry": Vector2(0.28, 0.84),
		"grape": Vector2(0.46, 0.84),
		"orange": Vector2(0.64, 0.84),
		"pear": Vector2(0.82, 0.82),
	},
	"weather": {
		"sun": Vector2(0.24, 0.18),
		"cloud": Vector2(0.42, 0.22),
		"rainbow": Vector2(0.60, 0.20),
		"moon": Vector2(0.82, 0.18),
		"star": Vector2(0.74, 0.36),
		"rain": Vector2(0.26, 0.42),
		"snow": Vector2(0.48, 0.44),
		"umbrella": Vector2(0.56, 0.80),
	},
	"classroom": {
		"clock": Vector2(0.18, 0.26),
		"star": Vector2(0.52, 0.26),
		"apple": Vector2(0.26, 0.54),
		"book": Vector2(0.44, 0.54),
		"pencil": Vector2(0.62, 0.54),
		"glasses": Vector2(0.80, 0.54),
		"bag": Vector2(0.32, 0.84),
		"chair": Vector2(0.70, 0.84),
	},
	"zoo": {
		"ani-owl": Vector2(0.14, 0.34),
		"ani-butterfly": Vector2(0.42, 0.22),
		"ani-monkey": Vector2(0.84, 0.34),
		"ani-giraffe": Vector2(0.28, 0.54),
		"ani-elephant": Vector2(0.46, 0.76),
		"ani-lion": Vector2(0.20, 0.80),
		"ani-panda": Vector2(0.62, 0.68),
		"ani-frog": Vector2(0.82, 0.82),
	},
}

const ITEM_REACTION := {
	"apple": "eat", "banana": "eat", "carrot": "eat", "cookie": "eat", "fish": "eat",
	"bone": "eat", "bread": "eat", "ice-cream": "eat", "orange": "eat", "watermelon": "eat",
	"grape": "eat", "strawberry": "eat", "pear": "eat", "egg": "eat", "rice": "eat",
	"pizza": "eat", "cake": "eat",
	"milk": "drink", "water": "drink", "juice": "drink", "cup": "drink",
	"soap": "wash", "brush": "wash",
	"hug": "hug", "flower": "hug", "gift": "hug", "feel-love": "hug",
	"bed": "sleep", "moon": "sleep", "feel-sleepy": "sleep",
	"hat": "wear", "cap": "wear", "glasses": "wear", "eyeglasses": "wear", "scarf": "wear",
	"coat": "wear", "dress": "wear", "shirt": "wear", "tshirt": "wear", "womans-clothes": "wear",
	"jeans": "wear", "shorts": "wear", "bikini": "wear", "necktie": "wear",
	"shoes": "wear", "boot": "wear", "boots": "wear", "flat-shoe": "wear", "mans-shoe": "wear", "socks": "wear", "gloves": "wear",
	"ball": "bounce", "ball-beach": "bounce", "toy": "bounce",
}

const DISC_COLORS := [
	Color("#ff8fa3"), Color("#ffd166"), Color("#72d6c9"), Color("#7ec4f8"),
	Color("#b99cf8"), Color("#ffa566"), Color("#9ee088"), Color("#f794c4"),
	Color("#75b8e8"), Color("#f2c263"), Color("#8ed9a4"), Color("#d69af2"),
	Color("#ff9b82"), Color("#80d4e6"),
]

func _ready() -> void:
	randomize()
	_build_root()
	_apply_responsive_layout(false)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	GameState.lang_changed.connect(_refresh_current_screen)
	AudioMgr.music_state_changed.connect(_on_music_changed)
	show_screen("title", false)
	if OS.has_feature("web"):
		call_deferred("_check_responsive_after_boot")

func _build_root() -> void:
	_stage = FeltStage.new()
	add_child(_stage)

	_outer_margin = MarginContainer.new()
	_outer_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outer_margin.add_theme_constant_override("margin_left", 16)
	_outer_margin.add_theme_constant_override("margin_right", 16)
	_outer_margin.add_theme_constant_override("margin_top", 12)
	_outer_margin.add_theme_constant_override("margin_bottom", 12)
	_outer_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_outer_margin)

	_screen_host = Control.new()
	_screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outer_margin.add_child(_screen_host)

	_modal_layer = Control.new()
	_modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	add_child(_modal_layer)

	_stage.create_overlay_layers(self)

func _is_portrait() -> bool:
	return _layout_profile in ["phone_port", "ipad_port"]

func _is_phone() -> bool:
	return _layout_profile in ["phone_port", "phone_land"]

func _is_phone_port() -> bool:
	return _layout_profile == "phone_port"

func _get_web_viewport_info() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var raw: Variant = JavaScriptBridge.eval("window.hbViewport ? window.hbViewport.info() : ''", true)
	if raw is String and raw != "":
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			return parsed
	return {}

func _detect_layout_profile() -> String:
	if not OS.has_feature("web"):
		return "desktop"
	var info := _get_web_viewport_info()
	var w := float(info.get("w", 0))
	var h := float(info.get("h", 0))
	var is_touch := bool(info.get("touch", false))
	if w <= 0.0 or h <= 0.0:
		var win_sz := DisplayServer.window_get_size()
		w = float(win_sz.x)
		h = float(win_sz.y)
	if h > w:
		return "phone_port" if w < 620.0 else "ipad_port"
	if h < 520.0:
		return "phone_land"
	if is_touch or w < 1024.0 or h < 680.0:
		return "ipad_land"
	return "desktop"

func _target_scale_size_for_profile(prof: String) -> Vector2i:
	match prof:
		"phone_port":
			return Vector2i(500, 860)
		"phone_land":
			return Vector2i(820, 520)
		"ipad_port":
			return Vector2i(680, 920)
		"ipad_land":
			return Vector2i(880, 660)
		_:
			return Vector2i(1024, 768)

func _apply_outer_margins() -> void:
	if not is_instance_valid(_outer_margin):
		return
	match _layout_profile:
		"phone_port":
			_outer_margin.add_theme_constant_override("margin_left", 10)
			_outer_margin.add_theme_constant_override("margin_right", 10)
			_outer_margin.add_theme_constant_override("margin_top", 18)
			_outer_margin.add_theme_constant_override("margin_bottom", 14)
		"phone_land":
			_outer_margin.add_theme_constant_override("margin_left", 14)
			_outer_margin.add_theme_constant_override("margin_right", 14)
			_outer_margin.add_theme_constant_override("margin_top", 8)
			_outer_margin.add_theme_constant_override("margin_bottom", 8)
		"ipad_port":
			_outer_margin.add_theme_constant_override("margin_left", 14)
			_outer_margin.add_theme_constant_override("margin_right", 14)
			_outer_margin.add_theme_constant_override("margin_top", 14)
			_outer_margin.add_theme_constant_override("margin_bottom", 14)
		"ipad_land":
			_outer_margin.add_theme_constant_override("margin_left", 14)
			_outer_margin.add_theme_constant_override("margin_right", 14)
			_outer_margin.add_theme_constant_override("margin_top", 10)
			_outer_margin.add_theme_constant_override("margin_bottom", 10)
		_:
			_outer_margin.add_theme_constant_override("margin_left", 16)
			_outer_margin.add_theme_constant_override("margin_right", 16)
			_outer_margin.add_theme_constant_override("margin_top", 12)
			_outer_margin.add_theme_constant_override("margin_bottom", 12)

func _apply_responsive_layout(allow_rebuild: bool) -> void:
	if _in_responsive_update:
		return
	_in_responsive_update = true
	var new_prof := _detect_layout_profile()
	var changed := (new_prof != _layout_profile)
	_layout_profile = new_prof
	if OS.has_feature("web") and is_inside_tree():
		var root_win := get_tree().root
		var target_sz := _target_scale_size_for_profile(_layout_profile)
		if root_win.content_scale_size != target_sz:
			root_win.content_scale_size = target_sz
	_apply_outer_margins()
	_in_responsive_update = false

	if allow_rebuild and changed and is_inside_tree():
		var reopen_kind := _active_playboard_kind
		var reopen_origin := _active_playboard_origin
		show_screen(_current_screen, false)
		if reopen_kind != "" and _current_screen == "title":
			call_deferred("_open_toy_playboard", reopen_kind, reopen_origin)

func _on_viewport_size_changed() -> void:
	if not OS.has_feature("web"):
		return
	_apply_responsive_layout(true)

func _check_responsive_after_boot() -> void:
	if is_inside_tree():
		_apply_responsive_layout(true)

func _process(delta: float) -> void:
	# Gentle micro-parallax in Find rooms & Village Hub following pointer/touch!
	if _current_screen in ["title", "play"]:
		var vp := get_viewport_rect().size
		if vp.x > 10.0 and vp.y > 10.0:
			var mp := get_viewport().get_mouse_position()
			var norm := Vector2((mp.x / vp.x) * 2.0 - 1.0, (mp.y / vp.y) * 2.0 - 1.0)
			_stage.set_parallax(norm * (0.75 if (_current_screen == "play" and GameState.mode == "find") else 0.45))
	else:
		_stage.set_parallax(Vector2.ZERO)

	# Music party floating musical notes emitter!
	if _current_screen == "music" and AudioMgr.music_on and is_instance_valid(_party_player):
		_party_note_timer += delta
		if _party_note_timer >= 0.42:
			_party_note_timer = 0.0
			var spk_origin := _party_player.global_position + Vector2(_party_player.size.x * 0.80, _party_player.size.y * 0.36)
			_stage.emit_music_note(spk_origin)

func _t(key: String) -> String:
	return GameData.t(key, GameState.lang, GameState.zh_script)

func _fmt_num(key: String, n: int) -> String:
	return _t(key).replace("%d", str(n))

func _tp(en_s: String, zh_s: String) -> String:
	return GameData.t_pair(en_s, zh_s, GameState.lang, GameState.zh_script)

func _format_memory_sub(matched: int, pairs: int) -> String:
	var en_s := GameData.t("memory_sub_fmt", "en", GameState.zh_script) % [matched, pairs]
	var zh_s := GameData.t("memory_sub_fmt", "zh", GameState.zh_script) % [matched, pairs]
	if GameState.lang == "en":
		return en_s
	elif GameState.lang == "both":
		return zh_s + " / " + en_s
	return zh_s

func _clear_host() -> void:
	_memory_board_gen += 1
	_memory_locked = false
	_memory_cards.clear()
	_memory_flipped.clear()
	_memory_size_btns.clear()
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	for tw in _find_bob_tweens:
		if tw and tw.is_valid():
			tw.kill()
	_find_bob_tweens.clear()
	_party_buddies.clear()
	for ch in _screen_host.get_children():
		ch.queue_free()

func _refresh_current_screen() -> void:
	if _current_screen == "play":
		_update_play_prompt_text()
	elif _current_screen == "memory":
		_update_memory_texts()
	else:
		show_screen(_current_screen, false)

func _on_music_changed() -> void:
	if _current_screen == "title":
		show_screen("title", false)
	elif _current_screen == "music":
		_sync_music_party_visuals()
	elif _current_screen == "play" and is_instance_valid(_play_music_btn):
		var bg := UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM
		UIFactory.style_button(_play_music_btn, bg, 28, Color(0, 0, 0, 0), 22, 5, true)
	elif _current_screen == "memory" and is_instance_valid(_memory_music_btn):
		var bg := UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM
		UIFactory.style_button(_memory_music_btn, bg, 28, Color(0, 0, 0, 0), 22, 5, true)

func show_screen(screen_name: String, use_wipe: bool = true, zoom_from: Vector2 = Vector2(-1, -1)) -> void:
	if use_wipe and is_instance_valid(_stage) and _stage.is_transitioning():
		return
	var instant_bg := use_wipe
	var do_switch := func():
		_current_screen = screen_name
		_clear_host()
		_close_modal()
		_stage.set_night_mood(false)
		match screen_name:
			"title":
				_stage.set_scene("meadow", instant_bg)
				_build_village_hub()
			"play":
				if GameState.mode == "find":
					_stage.set_scene("room_" + GameState.scene_id, instant_bg)
				else:
					_stage.set_scene(FeltStage.get_buddy_scene_key(GameState.animal_id), instant_bg)
				_build_play_screen()
			"memory":
				_stage.set_scene(FeltStage.get_buddy_scene_key(GameState.animal_id), instant_bg)
				_build_memory_screen()
			"celebrate":
				_stage.set_scene("meadow", instant_bg)
				_build_celebrate_screen()
			"stickers":
				_stage.set_scene("meadow", instant_bg)
				_build_quiet_book_screen()
			"music":
				_stage.set_scene("playroom", instant_bg)
				_build_music_party_screen()
			"settings":
				_stage.set_scene("meadow", instant_bg)
				_build_settings_screen()

	if use_wipe and is_inside_tree():
		if zoom_from.x >= 0.0:
			_stage.zoom_transition_at(zoom_from, do_switch)
		else:
			_stage.play_wipe_transition(do_switch)
	else:
		do_switch.call()

# ==============================================================================
# 1. LIVING WOOL-FELT VILLAGE HUB (No 4-page funnel, No webpage boxes!)
# ==============================================================================
func _build_village_hub() -> void:
	var is_port := _is_portrait()
	var is_ph_port := _is_phone_port()
	var is_ph_land := (_layout_profile == "phone_land")
	var is_ipad_land := (_layout_profile == "ipad_land")

	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.add_theme_constant_override("separation", 4 if is_ph_land else 6)
	root_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(root_vb)

	# --- MINIMAL CORNER TOY BUTTONS ---
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 6 if is_ph_port else (8 if is_ph_land else 10))
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(top_bar)

	# Cute hanging wooden streak charm on top-left
	var streak_pill := PanelContainer.new()
	var streak_pad_x := 10 if is_ph_port else 14
	var streak_pad_y := 5 if (is_ph_port or is_ph_land) else 6
	streak_pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4d2"), 22, 2, UIFactory.COL_ORANGE, 4, streak_pad_x, streak_pad_y, 4))
	UIFactory.add_stitch_to_panel(streak_pill, Color("#fff4d2"), 22)
	var shb := HBoxContainer.new()
	shb.add_theme_constant_override("separation", 5 if is_ph_port else 6)
	var s_ic := "res://assets/ui/fire.svg" if GameState.streak_days > 0 else "res://assets/ui/star.svg"
	var s_ic_sz := 18 if is_ph_port else 22
	shb.add_child(UIFactory.make_tex_rect(s_ic, Vector2(s_ic_sz, s_ic_sz), true, 1.8))
	var s_txt := _fmt_num("streak_fmt", GameState.streak_days) if GameState.streak_days > 0 else _t("first_play_today")
	shb.add_child(UIFactory.make_label(s_txt, 14 if is_ph_port else (15 if is_ph_land else 16), UIFactory.COL_INK))
	streak_pill.add_child(shb)
	top_bar.add_child(streak_pill)

	var title_txt := _t("app_title")
	if is_port:
		var top_spacer := Control.new()
		top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_bar.add_child(top_spacer)
	else:
		# Center storybook title floating cleanly in the felt sky!
		var title_mid := CenterContainer.new()
		title_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t_sz := 26 if is_ph_land else (32 if is_ipad_land else 38)
		if GameState.lang == "both" and _layout_profile != "desktop":
			t_sz = 20 if is_ph_land else 24
		title_mid.add_child(UIFactory.make_label(title_txt, t_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
		top_bar.add_child(title_mid)

	# Compact round utility buttons on top-right
	var util_sz := 48 if is_ph_port else (46 if is_ph_land else (52 if is_ipad_land else 54))
	var lang_w := 68 if (is_ph_port or is_ph_land) else (74 if is_ipad_land else 78)
	var btn_music := UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, util_sz)
	btn_music.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	top_bar.add_child(btn_music)

	var btn_lang := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 14 if is_ph_port else 16, util_sz)
	btn_lang.custom_minimum_size = Vector2(lang_w, util_sz)
	btn_lang.pressed.connect(func(): AudioMgr.sfx_click(); GameState.cycle_lang())
	top_bar.add_child(btn_lang)

	var btn_set := UIFactory.make_icon_circle_button("res://assets/ui/gear.svg", "G", UIFactory.COL_CREAM, util_sz)
	btn_set.pressed.connect(func():
		AudioMgr.sfx_click()
		if GameState.parent_gate:
			_open_parent_gate(func(): show_screen("settings"))
		else:
			show_screen("settings")
	)
	top_bar.add_child(btn_set)

	if is_port:
		var port_title_sz := 32 if is_ph_port else 38
		if GameState.lang == "both":
			port_title_sz = 22 if is_ph_port else 28
		var title_lbl := UIFactory.make_label(title_txt, port_title_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root_vb.add_child(title_lbl)

	# --- 6 HANDCRAFTED WOOL-FELT VILLAGE LANDMARKS IN 2 ROWS x 3 COLUMNS! ---
	var village_stage := VBoxContainer.new()
	village_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	village_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	village_stage.add_theme_constant_override("separation", 4 if is_ph_land else 6)
	village_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(village_stage)

	var lm_center := CenterContainer.new()
	lm_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lm_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lm_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(lm_center)

	var lm_grid := GridContainer.new()
	lm_grid.columns = 3
	var lm_sz := Vector2(210, 196)
	var lm_hsep := 28
	var lm_vsep := 12
	var lm_lbl_sz := 18
	var lm_badge_sz := 15
	match _layout_profile:
		"phone_port":
			lm_sz = Vector2(150, 168)
			lm_hsep = 12
			lm_vsep = 12
			lm_lbl_sz = 15
			lm_badge_sz = 13
		"ipad_port":
			lm_sz = Vector2(204, 198)
			lm_hsep = 14
			lm_vsep = 14
			lm_lbl_sz = 18
			lm_badge_sz = 15
		"ipad_land":
			lm_sz = Vector2(208, 174)
			lm_hsep = 22
			lm_vsep = 10
			lm_lbl_sz = 17
			lm_badge_sz = 14
		"phone_land":
			lm_sz = Vector2(172, 134)
			lm_hsep = 18
			lm_vsep = 8
			lm_lbl_sz = 15
			lm_badge_sz = 12
	lm_grid.add_theme_constant_override("h_separation", lm_hsep)
	lm_grid.add_theme_constant_override("v_separation", lm_vsep)
	lm_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lm_center.add_child(lm_grid)

	var lm_specs := [
		{
			"kind": "cottage",
			"label": _t("mode_daily"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.mode = "play"
				_open_toy_playboard("topic", pt),
		},
		{
			"kind": "balloon",
			"label": _t("mode_practice"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.mode = "practice"
				_open_toy_playboard("topic", pt),
		},
		{
			"kind": "treehouse",
			"label": _t("mode_find"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.mode = "find"
				_open_toy_playboard("room", pt),
		},
		{
			"kind": "memory",
			"label": _t("mode_memory"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.mode = "memory"
				show_screen("memory", true, pt),
		},
		{
			"kind": "jukebox",
			"label": _t("btn_songs"),
			"badge": GameState.music_progress(),
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				show_screen("music", true, pt),
		},
		{
			"kind": "quietbook",
			"label": _t("btn_stickers"),
			"badge": GameState.sticker_progress(),
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				show_screen("stickers", true, pt),
		},
	]
	for spec in lm_specs:
		var lm := ToyWidgets.VillageLandmark.new()
		lm.kind = spec["kind"]
		lm.label_text = spec["label"]
		lm.badge_text = spec["badge"]
		lm.label_font_size = lm_lbl_sz
		lm.badge_font_size = lm_badge_sz
		lm.custom_minimum_size = lm_sz
		var cb: Callable = spec["cb"]
		lm.activated.connect(cb)
		lm_grid.add_child(lm)

	# --- ALL 7 LIVING WOOL-FELT BUDDIES SITTING RIGHT IN THE MEADOW GRASS! ---
	var hint_sz := 16 if (is_ph_port or is_ph_land) else 18
	var hint_lbl := UIFactory.make_label(_t("village_hint"), hint_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(hint_lbl)

	var make_buddy_slot := func(a: Dictionary, active_sz: int, other_sz: int, active_font: int, other_font: int) -> VBoxContainer:
		var is_active: bool = (a["id"] == GameState.animal_id)
		var slot := VBoxContainer.new()
		slot.alignment = BoxContainer.ALIGNMENT_END
		slot.add_theme_constant_override("separation", 0)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var sz := active_sz if is_active else other_sz
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(sz, sz)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(holder)

		if is_active:
			var halo := ActiveBuddyRing.new()
			halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.add_child(halo)

		var pup := FeltPuppets.FeltBuddy.new()
		pup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pup.setup(a["id"], "happy", true, true, "grass")
		var cap_a: Dictionary = a
		pup.tapped.connect(func():
			AudioMgr.sfx_pick()
			var bpos := pup.global_position + pup.size * 0.5
			_stage.burst_hearts(bpos, 8)
			_stage.burst_stars(bpos, 12, Color("#ffe066"))
			AudioMgr.speak_bilingual("Hi! I'm %s!" % cap_a["en"], "哈囉！我是%s！" % cap_a["zh"])
			if GameState.animal_id != cap_a["id"]:
				GameState.animal_id = cap_a["id"]
				GameState.save_all()
				show_screen("title", false)
		)
		holder.add_child(pup)

		var nl := UIFactory.make_label(_tp(a["en"], a["zh"]), active_font if is_active else other_font, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(nl)
		return slot

	if is_port:
		# Portrait: 2 cozy meadow rows (4 + 3) so every plush buddy stays big & finger-friendly!
		var buddies_vb := VBoxContainer.new()
		buddies_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		buddies_vb.add_theme_constant_override("separation", 2 if is_ph_port else 4)
		buddies_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		village_stage.add_child(buddies_vb)

		var b_act := 114 if is_ph_port else 148
		var b_oth := 98 if is_ph_port else 130
		var f_act := 14 if is_ph_port else 16
		var f_oth := 13 if is_ph_port else 15
		var row_sep := 10 if is_ph_port else 14

		for slice_range in [[0, 4], [4, GameData.ANIMALS.size()]]:
			var brow := HBoxContainer.new()
			brow.alignment = BoxContainer.ALIGNMENT_CENTER
			brow.add_theme_constant_override("separation", row_sep)
			brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			buddies_vb.add_child(brow)
			for idx in range(slice_range[0], mini(slice_range[1], GameData.ANIMALS.size())):
				brow.add_child(make_buddy_slot.call(GameData.ANIMALS[idx], b_act, b_oth, f_act, f_oth))
	else:
		var buddy_row := HBoxContainer.new()
		buddy_row.alignment = BoxContainer.ALIGNMENT_CENTER
		buddy_row.add_theme_constant_override("separation", 6)
		buddy_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		village_stage.add_child(buddy_row)

		var b_act := 104 if is_ph_land else (138 if is_ipad_land else 162)
		var b_oth := 84 if is_ph_land else (108 if is_ipad_land else 124)
		var f_act := 13 if is_ph_land else (15 if is_ipad_land else 16)
		var f_oth := 12 if is_ph_land else (13 if is_ipad_land else 14)
		for a in GameData.ANIMALS:
			buddy_row.add_child(make_buddy_slot.call(a, b_act, b_oth, f_act, f_oth))

# ==============================================================================
# QUICK FLOATING VISUAL TOY PLAYBOARD (Replaces 3 separate webpage menus!)
# ==============================================================================
func _open_toy_playboard(kind: String, launch_origin: Vector2, animate_open: bool = true) -> void:
	_clear_modal()
	_active_playboard_kind = kind
	_active_playboard_origin = launch_origin
	_modal_layer.visible = true

	var is_port := _is_portrait()
	var is_ph_port := _is_phone_port()
	var is_ph_land := (_layout_profile == "phone_land")
	var vp := get_viewport_rect().size

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.54)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var board_w := minf(896.0, vp.x - (18.0 if is_ph_port else 36.0))
	var max_port_h := (890.0 if kind == "topic" else 810.0) if is_ph_port else 880.0
	var max_land_h := 688.0 if _layout_profile == "desktop" else 630.0
	var board_h := minf(max_port_h, vp.y - (32.0 if is_ph_port else 48.0)) if is_port else minf(max_land_h, vp.y - (24.0 if is_ph_land else 36.0))
	var board := PanelContainer.new()
	board.custom_minimum_size = Vector2(board_w, board_h)
	var b_pad_x := 12 if is_ph_port else (18 if is_ph_land else 22)
	var b_pad_y := 12 if (is_ph_port or is_ph_land) else 16
	board.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fcf4e6"), 34, 4, Color("#cf9e6e"), 10, b_pad_x, b_pad_y, 8))
	UIFactory.add_stitch_to_panel(board, Color("#fcf4e6"), 34)
	center.add_child(board)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8 if (is_ph_port or is_ph_land) else 10)
	board.add_child(vb)

	# --- HEADER: Close + Centered Board Title ---
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var close_sz := 44 if (is_ph_port or is_ph_land) else 48
	var close_b := UIFactory.make_icon_circle_button("", "", Color("#f5e8d6"), close_sz)
	UIFactory.set_button_felt_icon(close_b, "close", 20 if is_ph_port else 22)
	close_b.pressed.connect(func(): AudioMgr.sfx_click(); _close_modal())
	hdr.add_child(close_b)

	var h_title := _t("where_look") if kind == "room" else _t("pick_topic")
	var tl := UIFactory.make_label(h_title, 21 if (is_ph_port or is_ph_land) else 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tl)

	var sym_sp := Control.new()
	sym_sp.custom_minimum_size = Vector2(close_sz, close_sz)
	hdr.add_child(sym_sp)

	# --- STEP 1: PROMINENT DEDICATED STITCHED DIFFICULTY BANNER (Unmissable on Desktop, iPad & iPhone!) ---
	var lvl_banner := PanelContainer.new()
	lvl_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ban_pad_x := 10 if is_ph_port else 14
	var ban_pad_y := 8 if (is_ph_port or is_ph_land) else 10
	lvl_banner.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff1cc"), 24, 3, Color("#e3a84f"), 5, ban_pad_x, ban_pad_y, 5))
	UIFactory.add_stitch_to_panel(lvl_banner, Color("#f7dfaa"), 24)
	vb.add_child(lvl_banner)

	var ban_wrap: BoxContainer = VBoxContainer.new() if is_ph_port else HBoxContainer.new()
	ban_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	ban_wrap.add_theme_constant_override("separation", 6 if is_ph_port else 12)
	lvl_banner.add_child(ban_wrap)

	var step1_chip := PanelContainer.new()
	step1_chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	step1_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	step1_chip.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#ffda75"), 16, 2, Color("#d88b28"), 3, 12, 4, 2))
	step1_chip.add_child(UIFactory.make_label(_t("step1_pick_level"), 15 if (is_ph_port or is_ph_land) else 17, UIFactory.COL_INK))
	ban_wrap.add_child(step1_chip)

	var lvl_box := HBoxContainer.new()
	lvl_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvl_box.alignment = BoxContainer.ALIGNMENT_CENTER
	lvl_box.add_theme_constant_override("separation", 8 if is_ph_port else 12)
	ban_wrap.add_child(lvl_box)

	var is_room := (kind == "room")
	var lvl_defs := [
		[1, _t("lvl1_name"), _t("lvl1_find_desc" if is_room else "lvl1_desc"), Color("#8ae6a6"), Color("#dcf7e4")],
		[2, _t("lvl2_name"), _t("lvl2_find_desc" if is_room else "lvl2_desc"), Color("#ffd55a"), Color("#fff3c9")],
		[3, _t("lvl3_name"), _t("lvl3_find_desc" if is_room else "lvl3_desc"), Color("#ff9dc4"), Color("#ffe0ed")],
	]
	var lv_font_sz := 16 if (is_ph_port or is_ph_land) else 18
	var lv_sub_sz := 12 if (is_ph_port or is_ph_land) else 13
	var lv_star_sz := 16 if (is_ph_port or is_ph_land) else 20
	var lv_h := 62.0 if is_ph_port else (52.0 if is_ph_land else 66.0)

	for ld in lvl_defs:
		var lv_num: int = ld[0]
		var lv_name: String = ld[1]
		var lv_sub: String = ld[2]
		var is_sel: bool = (GameState.level == lv_num)
		var bg_col: Color = ld[3] if is_sel else ld[4]
		var rim_col: Color = Color("#d96b18") if is_sel else Color("#d8c2a6")
		var lb := Button.new()
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.custom_minimum_size = Vector2(0.0, lv_h)
		UIFactory.style_button(lb, bg_col, 22, rim_col, lv_font_sz, 6 if is_sel else 3, true)

		var lvb := VBoxContainer.new()
		lvb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lvb.offset_left = 6
		lvb.offset_right = -6
		lvb.offset_top = 4
		lvb.offset_bottom = -6
		lvb.alignment = BoxContainer.ALIGNMENT_CENTER
		lvb.add_theme_constant_override("separation", 2)
		lvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lb.add_child(lvb)

		var top_r := HBoxContainer.new()
		top_r.alignment = BoxContainer.ALIGNMENT_CENTER
		top_r.add_theme_constant_override("separation", 4 if is_ph_port else 6)
		top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lvb.add_child(top_r)

		var stars := UIFactory.make_star_cluster(lv_num, lv_star_sz)
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_r.add_child(stars)

		var llbl := UIFactory.make_label(lv_name, lv_font_sz, UIFactory.COL_INK)
		llbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_r.add_child(llbl)

		if not is_ph_land:
			var slbl := UIFactory.make_label(lv_sub, lv_sub_sz, Color("#5d4232") if is_sel else UIFactory.COL_INK_SOFT)
			slbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lvb.add_child(slbl)

		lb.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.level = lv_num
			_open_toy_playboard(kind, launch_origin, false)
		)
		lvl_box.add_child(lb)

		if is_sel and not animate_open:
			lb.pivot_offset = Vector2(80, lv_h * 0.5)
			lb.scale = Vector2(1.07, 1.07)
			lb.create_tween().tween_property(lb, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# --- STEP 2 LABEL ---
	var step2_lbl := UIFactory.make_label(_t("step2_pick_room" if is_room else "step2_pick_topic"), 15 if (is_ph_port or is_ph_land) else 17, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(step2_lbl)

	# Scrollable visual felt patch grid (15 Topics OR 9 Rooms)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	vb.add_child(scroll)

	var gcenter := CenterContainer.new()
	gcenter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(gcenter)

	var grid := GridContainer.new()
	var g_sep := 9 if is_ph_port else 10
	var cols := 3 if is_room else 5
	var tile_sz := Vector2(236, 122) if is_room else Vector2(152, 118)
	var tile_ic := 54
	var tile_font := 16
	match _layout_profile:
		"phone_port":
			cols = 2 if is_room else 3
			tile_sz = Vector2(204, 120) if is_room else Vector2(136, 114)
			tile_ic = 50
			tile_font = 15
		"ipad_port":
			cols = 3
			tile_sz = Vector2(184, 130) if is_room else Vector2(184, 118)
			tile_ic = 56
			tile_font = 16
		"ipad_land":
			cols = 3 if is_room else 5
			tile_sz = Vector2(226, 116) if is_room else Vector2(142, 112)
			tile_ic = 52
			tile_font = 15
		"phone_land":
			cols = 3 if is_room else 5
			tile_sz = Vector2(206, 102) if is_room else Vector2(132, 98)
			tile_ic = 44
			tile_font = 14
	grid.columns = cols
	grid.add_theme_constant_override("h_separation", g_sep)
	grid.add_theme_constant_override("v_separation", g_sep)
	gcenter.add_child(grid)

	if is_room:
		for s in GameData.FIND_SCENES:
			var card := _make_playboard_tile(s["icon"], _tp(s["en"], s["zh"]), s["color"], tile_sz, tile_ic, tile_font)
			var sid: String = s["id"]
			card.pressed.connect(func():
				AudioMgr.sfx_pick()
				GameState.scene_id = sid
				_close_modal()
				_begin_session(launch_origin)
			)
			grid.add_child(card)
	else:
		for c in GameData.CATEGORIES:
			var card := _make_playboard_tile(c["icon"], _tp(c["en"], c["zh"]), c["color"], tile_sz, tile_ic, tile_font)
			var cid: String = c["id"]
			card.pressed.connect(func():
				AudioMgr.sfx_pick()
				GameState.category_id = cid
				_close_modal()
				_begin_session(launch_origin)
			)
			grid.add_child(card)

	# Pop-in bounce only when opening fresh (stay rock-steady when switching difficulty!)
	if animate_open:
		board.scale = Vector2(0.88, 0.88)
		board.pivot_offset = board.custom_minimum_size * 0.5
		board.create_tween().tween_property(board, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _make_playboard_tile(icon_path: String, text_str: String, bg: Color, sz: Vector2, ic_sz: int = 58, font_sz: int = 16) -> Button:
	var b := Button.new()
	b.custom_minimum_size = sz
	UIFactory.style_button(b, bg, 24, Color(0, 0, 0, 0), font_sz + 1, 6, true)
	var cv := VBoxContainer.new()
	cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cv.offset_left = 6
	cv.offset_right = -6
	cv.offset_top = 8
	cv.offset_bottom = -10
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 4)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(cv)
	var ic := CenterContainer.new()
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(UIFactory.make_tex_rect(icon_path, Vector2(ic_sz, ic_sz), true, 3.4))
	cv.add_child(ic)
	var nl := UIFactory.make_label(text_str, font_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_child(nl)
	return b

# ==============================================================================
# 2. TRUE INTERACTIVE PLAYROOM & FIND ROOMS (Garland + Cloud Bubble + Wood Tray!)
# ==============================================================================
func _begin_session(zoom_from: Vector2 = Vector2(-1, -1)) -> void:
	_locked = false
	_misses = 0
	_question_missed = false
	_combo_streak = 0
	_recent_round_ids.clear()
	_find_used_targets.clear()
	GameState.question_index = 0
	GameState.results = []
	if GameState.mode in ["play", "find"]:
		for _i in range(GameState.play_questions):
			GameState.results.append("")
	else:
		GameState.practice_total = 0
		GameState.practice_correct = 0

	if GameState.mode == "find":
		var sc := GameData.get_find_scene(GameState.scene_id)
		var all_props: Array = sc["props"].duplicate()
		all_props.shuffle()
		_find_active_props = all_props.slice(0, GameState.find_prop_count())

	show_screen("play", true, zoom_from)

func _build_play_screen() -> void:
	var is_port := _is_portrait()
	var is_ph_port := _is_phone_port()
	var is_ph_land := (_layout_profile == "phone_land")
	var is_ipad_land := (_layout_profile == "ipad_land")
	var vp := get_viewport_rect().size

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 4 if is_ph_land else 6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(vb)

	# --- MINIMAL TOP BAR + HANGING STAR GARLAND ---
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 6 if is_ph_port else 10)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hud)

	var hud_btn_sz := 48 if (is_ph_port or is_ph_land) else 56
	var btn_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, hud_btn_sz)
	btn_home.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.stop_speech()
		show_screen("title")
	)
	hud.add_child(btn_home)

	if GameState.mode in ["play", "find"]:
		_play_garland = ToyWidgets.StarGarland.new()
		_play_garland.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_garland.custom_minimum_size = Vector2(0, 48 if is_ph_land else 56)
		_play_garland.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(_play_garland)
		_play_garland.set_results(GameState.results)
	else:
		# Practice mode: cute Star Jar counter + compact toy switchers!
		var prac_hb := HBoxContainer.new()
		prac_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prac_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		prac_hb.add_theme_constant_override("separation", 8 if is_ph_port else 10)
		hud.add_child(prac_hb)

		var star_jar := PanelContainer.new()
		star_jar.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4cf"), 20, 2, UIFactory.COL_ORANGE, 3, 12 if is_ph_port else 14, 5, 3))
		var sj_hb := HBoxContainer.new()
		sj_hb.add_theme_constant_override("separation", 6)
		sj_hb.add_child(UIFactory.make_tex_rect("res://assets/ui/star.svg", Vector2(20 if is_ph_port else 22, 20 if is_ph_port else 22), true, 1.8))
		_play_practice_lbl = UIFactory.make_label(str(GameState.practice_correct), 17 if is_ph_port else 19, UIFactory.COL_INK)
		sj_hb.add_child(_play_practice_lbl)
		star_jar.add_child(sj_hb)
		prac_hb.add_child(star_jar)

		var b_top := Button.new()
		var top_fsz := 14 if is_ph_port else 16
		UIFactory.style_button(b_top, UIFactory.COL_CREAM, 22, Color(0, 0, 0, 0), top_fsz, 5, true)
		var top_txt := _t("prac_topic")
		var top_font := b_top.get_theme_font("font")
		var top_w := top_font.get_string_size(top_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, top_fsz).x if top_font else float(top_txt.length()) * float(top_fsz)
		b_top.custom_minimum_size = Vector2(maxf(96.0 if is_ph_port else 112.0, ceilf(top_w + 20.0 + 7.0 + (26.0 if is_ph_port else 34.0))), 44.0)

		var top_hb := HBoxContainer.new()
		top_hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		top_hb.offset_left = 8 if is_ph_port else 10
		top_hb.offset_right = -8 if is_ph_port else -10
		top_hb.offset_top = 0
		top_hb.offset_bottom = -3
		top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		top_hb.add_theme_constant_override("separation", 6 if is_ph_port else 7)
		top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b_top.add_child(top_hb)

		var top_star := UIFactory.make_tex_rect("res://assets/felt/ui/star.png", Vector2(20 if is_ph_port else 22, 20 if is_ph_port else 22))
		top_star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_hb.add_child(top_star)

		var top_lbl := UIFactory.make_label(top_txt, top_fsz, UIFactory.COL_INK)
		top_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_hb.add_child(top_lbl)

		b_top.pressed.connect(func():
			AudioMgr.sfx_click()
			AudioMgr.stop_speech()
			_open_toy_playboard("topic", Vector2(-1, -1))
		)
		prac_hb.add_child(b_top)

	var lang_h := 46 if (is_ph_port or is_ph_land) else 52
	var btn_lang_sm := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 14 if is_ph_port else 15, lang_h)
	btn_lang_sm.custom_minimum_size = Vector2(62 if is_ph_port else 72, lang_h)
	btn_lang_sm.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
		btn_lang_sm.text = GameState.lang_badge_text()
	)
	hud.add_child(btn_lang_sm)

	_play_music_btn = UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, hud_btn_sz)
	_play_music_btn.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	hud.add_child(_play_music_btn)

	# --- LIVE DIORAMA STAGE ---
	if GameState.mode == "find":
		_play_find_stage = Control.new()
		_play_find_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_play_find_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_find_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(_play_find_stage)

		var find_buddy_sz := 92 if is_ph_port else (96 if is_ph_land else 114)
		_play_buddy = FeltPuppets.FeltBuddy.new()
		_play_buddy.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_play_buddy.offset_left = 4
		_play_buddy.offset_top = 4
		_play_buddy.offset_right = 4 + find_buddy_sz
		_play_buddy.offset_bottom = 4 + find_buddy_sz
		_play_buddy.setup(GameState.animal_id, "happy", true, true, _stage.get_surface_tone_for_scene("room_" + GameState.scene_id))
		_play_buddy.tapped.connect(_on_tap_play_buddy)
		_play_find_stage.add_child(_play_buddy)

		var bub_center := CenterContainer.new()
		bub_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(bub_center)
		_play_bubble = ToyWidgets.FeltSpeechBubble.new()
		_play_bubble.font_size = 20 if (is_ph_port or is_ph_land) else 23
		_play_bubble.speaker_size = 48 if (is_ph_port or is_ph_land) else 54
		_play_bubble.max_bubble_width = vp.x - 28.0 if is_port else 0.0
		_play_bubble.speaker_tapped.connect(_speak_current_prompt)
		bub_center.add_child(_play_bubble)

		call_deferred("_build_find_round")
	else:
		# PLAY / PRACTICE: Big Plush Buddy + Cloud Speech Bubble + Carved Wooden Toy Tray!
		var buddy_sz := Vector2(256, 250)
		match _layout_profile:
			"phone_port":
				buddy_sz = Vector2(184, 178)
			"ipad_port":
				buddy_sz = Vector2(236, 230)
			"ipad_land":
				buddy_sz = Vector2(220, 214)
			"phone_land":
				buddy_sz = Vector2(166, 162)

		var mid_stage: BoxContainer = VBoxContainer.new() if is_port else HBoxContainer.new()
		mid_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		mid_stage.alignment = BoxContainer.ALIGNMENT_CENTER
		mid_stage.add_theme_constant_override("separation", 10 if is_port else (16 if is_ph_land else 22))
		mid_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(mid_stage)

		var buddy_holder := Control.new()
		buddy_holder.custom_minimum_size = buddy_sz
		buddy_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		buddy_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		buddy_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid_stage.add_child(buddy_holder)

		# Soft cozy stitched wool-felt seat mat beneath Playroom Buddy so it sits warmly grounded!
		var seat_mat := FeltSeatMat.new()
		seat_mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		seat_mat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		buddy_holder.add_child(seat_mat)

		_play_buddy = FeltPuppets.FeltBuddy.new()
		_play_buddy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_play_buddy.setup(GameState.animal_id, "happy", true, true, _stage.get_surface_tone_for_scene(FeltStage.get_buddy_scene_key(GameState.animal_id)))
		_play_buddy.tapped.connect(_on_tap_play_buddy)
		buddy_holder.add_child(_play_buddy)

		# Right (landscape) or Below (portrait) of Buddy: Cloud Speech Bubble + Optional Math/Clock/Pattern Easel!
		var right_col := VBoxContainer.new()
		right_col.alignment = BoxContainer.ALIGNMENT_CENTER
		right_col.add_theme_constant_override("separation", 8 if is_ph_port else 12)
		right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid_stage.add_child(right_col)

		_play_bubble = ToyWidgets.FeltSpeechBubble.new()
		_play_bubble.show_left_tail = not is_port
		_play_bubble.font_size = 20 if (is_ph_port or is_ph_land) else 23
		_play_bubble.speaker_size = 48 if (is_ph_port or is_ph_land) else 54
		if is_port:
			_play_bubble.max_bubble_width = vp.x - 24.0
		elif _layout_profile != "desktop":
			_play_bubble.max_bubble_width = maxf(300.0, vp.x - buddy_sz.x - 72.0)
		_play_bubble.speaker_tapped.connect(_speak_current_prompt)
		right_col.add_child(_play_bubble)

		_play_visual_holder = CenterContainer.new()
		_play_visual_holder.visible = false
		_play_visual_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		right_col.add_child(_play_visual_holder)

		# Bottom: Carved Honey-Wood Tabletop Play Tray holding free-standing Draggable Felt Toys!
		_play_tray_wrap = Control.new()
		var base_tray_h := 215
		if _layout_profile == "ipad_land":
			base_tray_h = 196
		elif _layout_profile == "phone_land":
			base_tray_h = 166
		elif _layout_profile == "phone_port":
			base_tray_h = 200
		elif _layout_profile == "ipad_port":
			base_tray_h = 226
		_play_tray_wrap.custom_minimum_size = Vector2(0, base_tray_h)
		_play_tray_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_tray_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(_play_tray_wrap)

		_play_wood_tray = ToyWidgets.WoodenToyTray.new()
		_play_wood_tray.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_play_wood_tray.side_margin = 10.0 if is_ph_port else (16.0 if is_port else 26.0)
		_play_wood_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_play_tray_wrap.add_child(_play_wood_tray)

		if is_port:
			var tray_center := CenterContainer.new()
			tray_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tray_center.offset_left = 18
			tray_center.offset_right = -18
			tray_center.offset_top = 8
			tray_center.offset_bottom = -16
			tray_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_play_tray_wrap.add_child(tray_center)

			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 14 if is_ph_port else 22)
			grid.add_theme_constant_override("v_separation", 8 if is_ph_port else 12)
			grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tray_center.add_child(grid)
			_play_tray_row = grid
		else:
			var row := HBoxContainer.new()
			row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			row.offset_left = 36 if is_ph_land else 48
			row.offset_right = -36 if is_ph_land else -48
			row.offset_top = 4
			row.offset_bottom = -16
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 18 if is_ph_land else (24 if is_ipad_land else 36))
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_play_tray_wrap.add_child(row)
			_play_tray_row = row

		_build_choice_round()

func _set_buddy_feeling(feeling: String) -> void:
	if is_instance_valid(_play_buddy):
		_play_buddy.set_feeling(feeling)
	_stage.set_night_mood(feeling == "sleepy")

func _fill_buddy_name(txt: String, is_zh: bool) -> String:
	var ani := GameData.get_animal(GameState.animal_id)
	var nm: String = ani["zh"] if is_zh else ani["en"]
	return txt.replace("{name}", nm)

func _build_choice_round() -> void:
	_locked = false
	_misses = 0
	_question_missed = false
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	if is_instance_valid(_play_buddy):
		_play_buddy.clear_wearable()
		_play_buddy.set_excited(false)

	var pool := GameData.get_rounds_for(GameState.category_id, GameState.animal_id, GameState.level)
	var fresh: Array = []
	for r in pool:
		if not (r["id"] in _recent_round_ids):
			fresh.append(r)
	if fresh.is_empty():
		_recent_round_ids.clear()
		fresh = pool

	var tmpl: Dictionary = fresh[randi() % fresh.size()]
	_recent_round_ids.append(tmpl["id"])
	if _recent_round_ids.size() > mini(12, maxi(1, pool.size() - 1)):
		_recent_round_ids.pop_front()

	var corr_pool: Array = tmpl["correct"]
	var correct_id: String = corr_pool[randi() % corr_pool.size()]
	var wrong_pool: Array = tmpl["wrong"].duplicate()
	wrong_pool.shuffle()
	var options: Array = [correct_id]
	for wid in wrong_pool:
		if options.size() >= GameState.choice_count():
			break
		if wid != correct_id and not (wid in options) and GameData.ITEMS.has(wid):
			options.append(wid)
	var all_keys := GameData.ITEMS.keys()
	while options.size() < GameState.choice_count():
		var rand_k: String = all_keys[randi() % all_keys.size()]
		if not (rand_k in options):
			options.append(rand_k)
	options.shuffle()

	var corr_item := GameData.get_item(correct_id)
	_current_round = {
		"id": tmpl["id"],
		"feeling": tmpl.get("feeling", "happy"),
		"correct_id": correct_id,
		"prompt_en": _fill_buddy_name(tmpl["prompt_en"], false),
		"prompt_zh": _fill_buddy_name(tmpl["prompt_zh"], true),
		"praise_en": _fill_buddy_name(tmpl["praise_en"], false),
		"praise_zh": _fill_buddy_name(tmpl["praise_zh"], true),
		"word_en": corr_item.get("en", ""),
		"word_zh": corr_item.get("zh", ""),
		"options": options,
		"visual": tmpl.get("visual", {}),
	}

	_set_buddy_feeling(_current_round["feeling"])
	_update_play_prompt_text()

	if is_instance_valid(_play_visual_holder):
		for ch in _play_visual_holder.get_children():
			ch.queue_free()
		var vis: Dictionary = _current_round["visual"]
		if not vis.is_empty():
			_play_visual_holder.visible = true
			_play_visual_holder.add_child(UIFactory.make_question_visual(vis))
		else:
			_play_visual_holder.visible = false

	# Place Free-Standing Draggable Wool-Felt Toys right onto the Wooden Play Tray!
	for ch in _play_tray_row.get_children():
		ch.queue_free()
	var n_opts := options.size()
	var toy_w := 196 if n_opts == 2 else (172 if n_opts == 3 else 154)
	var toy_h := 178
	var art_sz := 142 if n_opts == 2 else (126 if n_opts == 3 else 112)
	match _layout_profile:
		"phone_port":
			if _play_tray_row is GridContainer:
				(_play_tray_row as GridContainer).columns = 2 if n_opts != 3 else 3
				(_play_tray_row as GridContainer).add_theme_constant_override("h_separation", 8 if n_opts == 3 else 16)
			if is_instance_valid(_play_tray_wrap) and is_instance_valid(_play_wood_tray):
				var two_rows := (n_opts >= 4)
				_play_tray_wrap.custom_minimum_size.y = 330 if two_rows else 198
				_play_wood_tray.top_lip_ratio = 0.08 if two_rows else 0.24
				_play_wood_tray.queue_redraw()
			if n_opts == 2:
				toy_w = 196; toy_h = 172; art_sz = 136
			elif n_opts == 3:
				toy_w = 134; toy_h = 166; art_sz = 104
			else:
				toy_w = 194; toy_h = 148; art_sz = 114
		"ipad_port":
			if _play_tray_row is GridContainer:
				(_play_tray_row as GridContainer).columns = 2 if n_opts != 3 else 3
				(_play_tray_row as GridContainer).add_theme_constant_override("h_separation", 16 if n_opts == 3 else 24)
			if is_instance_valid(_play_tray_wrap) and is_instance_valid(_play_wood_tray):
				var two_rows := (n_opts >= 4)
				_play_tray_wrap.custom_minimum_size.y = 376 if two_rows else 224
				_play_wood_tray.top_lip_ratio = 0.08 if two_rows else 0.24
				_play_wood_tray.queue_redraw()
			if n_opts == 2:
				toy_w = 248; toy_h = 194; art_sz = 156
			elif n_opts == 3:
				toy_w = 184; toy_h = 188; art_sz = 134
			else:
				toy_w = 244; toy_h = 170; art_sz = 132
		"ipad_land":
			toy_w = 186 if n_opts == 2 else (162 if n_opts == 3 else 146)
			toy_h = 166
			art_sz = 132 if n_opts == 2 else (118 if n_opts == 3 else 104)
		"phone_land":
			toy_w = 164 if n_opts == 2 else (146 if n_opts == 3 else 132)
			toy_h = 146
			art_sz = 114 if n_opts == 2 else (102 if n_opts == 3 else 90)

	for idx in range(options.size()):
		var oid: String = options[idx]
		var item := GameData.get_item(oid)
		var toy := ToyWidgets.DraggableFeltToy.new()
		toy.name = "Toy_" + oid
		toy.item_id = oid
		toy.item_data = item
		toy.art_size = art_sz
		toy.show_label = GameState.show_choice_labels
		toy.label_text = _tp(item["en"], item["zh"])
		toy.custom_minimum_size = Vector2(toy_w, toy_h)

		toy.toy_hovered.connect(func(_tid: String, gpos: Vector2):
			if _locked:
				return
			if is_instance_valid(_play_buddy):
				_play_buddy.look_toward(gpos)
			_stage.emit_drag_sparkle(gpos + Vector2(0, -18.0), Color("#ffe066"))
		)
		toy.toy_drag_moved.connect(func(gpos: Vector2):
			if is_instance_valid(_play_buddy):
				_play_buddy.look_toward(gpos)
				var bcenter := _play_buddy.global_position + _play_buddy.size * 0.5
				var near := gpos.distance_to(bcenter) < 240.0
				_play_buddy.set_excited(near)
				_play_buddy.set_drop_target_glow(near)
			var now_ms := Time.get_ticks_msec()
			if now_ms - _last_drag_sparkle_ms >= 55:
				_last_drag_sparkle_ms = now_ms
				_stage.emit_drag_sparkle(gpos, Color("#ffe066"))
		)
		toy.toy_tapped.connect(func(tid: String, node: Control):
			_on_toy_chosen(tid, node.global_position + node.size * 0.5, node, false)
		)
		toy.toy_dropped.connect(func(tid: String, drop_pos: Vector2, node: Control):
			if is_instance_valid(_play_buddy):
				_play_buddy.set_excited(false)
				_play_buddy.set_drop_target_glow(false)
			_on_toy_chosen(tid, drop_pos, node, true)
		)
		_play_tray_row.add_child(toy)

		# Playful pop-onto-tray entrance with soft toybox dust puff!
		toy.scale = Vector2(0.45, 0.45)
		toy.pivot_offset = Vector2(float(toy_w) * 0.5, 92.0)
		var ptw := toy.create_tween()
		ptw.tween_interval(float(idx) * 0.08)
		ptw.tween_property(toy, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var cap_toy: Control = toy
		ptw.tween_callback(func():
			if is_instance_valid(cap_toy) and is_instance_valid(_stage):
				_stage.burst_dust_puff(cap_toy.global_position + Vector2(cap_toy.size.x * 0.5, cap_toy.size.y * 0.82), Color("#fff5e0"), 5)
		)

	_speak_current_prompt()

func _on_toy_chosen(chosen_id: String, origin_pos: Vector2, toy_node: Control, was_dragged: bool) -> void:
	if _locked or _current_round.is_empty():
		return
	if is_instance_valid(_play_buddy):
		_play_buddy.set_excited(false)
		_play_buddy.set_drop_target_glow(false)
		_play_buddy.look_toward(origin_pos)

	if chosen_id == _current_round["correct_id"]:
		_handle_play_correct(chosen_id, origin_pos, toy_node, was_dragged)
	else:
		_handle_play_wrong(toy_node, chosen_id, false)

func _pick_praise_sticker(combo: int) -> String:
	var is_en := (GameState.lang == "en")
	if combo >= 2:
		return ("%dx COMBO!" % combo) if is_en else ("%d 連勝！" % combo)
	var zh_list := ["好棒！", "答對了！", "太厲害了！", "真聰明！"]
	var en_list := ["YAY!", "GREAT!", "AWESOME!", "SUPER!"]
	var raw: String = en_list[randi() % en_list.size()] if is_en else zh_list[randi() % zh_list.size()]
	return raw if is_en else GameData.fmt_zh(raw, GameState.zh_script)

func _handle_play_correct(correct_id: String, origin_pos: Vector2, toy_node: Control, was_dragged: bool) -> void:
	_locked = true
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()

	if not _question_missed:
		_combo_streak += 1
	else:
		_combo_streak = 0

	# Fade & shrink unchosen toys so all eyes focus on the joyful magic!
	if is_instance_valid(_play_tray_row):
		for ch in _play_tray_row.get_children():
			if ch is ToyWidgets.DraggableFeltToy:
				ch.locked = true
				if ch != toy_node:
					ch.fade_away_unchosen()
	if GameState.mode == "find" and is_instance_valid(_play_find_stage):
		for ch in _play_find_stage.get_children():
			if ch != _play_buddy and ch != toy_node and ch is Control:
				var ctrl: Control = ch as Control
				ctrl.create_tween().tween_property(ctrl, "modulate:a", 0.30, 0.22)

	var item := GameData.get_item(correct_id)
	var reaction: String = ITEM_REACTION.get(correct_id, "play")
	var buddy_pos := (_play_buddy.global_position + _play_buddy.size * 0.5) if is_instance_valid(_play_buddy) else (get_viewport_rect().size * 0.5)

	# Instant golden shockwave + sparkle burst right at the tapped answer!
	# Buddy lights up with eager catch-halo watching the wool plushie arc gracefully toward them!
	_stage.burst_shockwave(origin_pos, Color("#ffd84d"), 130.0, 5.5)
	_stage.burst_stars(origin_pos, 16, Color("#ffe066"))
	AudioMgr.sfx_pick()
	AudioMgr.sfx_sparkle()
	if is_instance_valid(_play_buddy):
		_play_buddy.look_toward(origin_pos)
		_play_buddy.set_excited(true)
		_play_buddy.set_drop_target_glow(true)

	if is_instance_valid(toy_node):
		if toy_node is ToyWidgets.DraggableFeltToy:
			# Keep HBoxContainer layout slot rock-solid so unchosen toys don't shift sideways!
			toy_node.modulate.a = 0.0
		else:
			toy_node.visible = false

	var on_land := func():
		if _current_screen != "play":
			return
		AudioMgr.sfx_combo(maxi(1, _combo_streak))
		AudioMgr.sfx_star()
		if is_instance_valid(_play_buddy):
			_play_buddy.set_excited(false)
			_play_buddy.set_drop_target_glow(false)
			if reaction == "wear":
				_play_buddy.wear_item(item)
				_play_buddy.play_celebrate_dance("play")
			elif reaction == "bounce":
				_play_buddy.play_celebrate_dance("play")
				var fx_host := _stage.get_fx_layer()
				if is_instance_valid(fx_host):
					var ball := ToyWidgets.PhysicsBouncingBall.new()
					ball.setup(item, buddy_pos + Vector2(0, -30.0), get_viewport_rect().size)
					fx_host.add_child(ball)
			elif _combo_streak >= 2 and not (reaction in ["eat", "drink", "wash", "sleep", "hug"]):
				_play_buddy.play_combo_hop()
			else:
				_play_buddy.play_celebrate_dance(reaction)
		if GameState.mode != "find":
			_set_buddy_feeling("sleepy" if reaction == "sleep" else ("love" if reaction in ["hug", "eat"] else "happy"))

		_stage.burst_reaction(buddy_pos, reaction, maxi(1, _combo_streak))
		var sticker_fill := Color("#ffd6ec") if _combo_streak >= 2 else Color("#ffe675")
		var sticker_rim := Color("#e86399") if _combo_streak >= 2 else Color("#e08b28")
		_stage.show_floating_badge(buddy_pos + Vector2(0, -108.0), _pick_praise_sticker(_combo_streak), sticker_fill, sticker_rim, true, true)

		AudioMgr.speak_bilingual(_current_round["praise_en"], _current_round["praise_zh"])
		if is_instance_valid(_play_bubble):
			_play_bubble.set_prompt(_tp(_current_round["praise_en"], _current_round["praise_zh"]), "praise")

		if GameState.mode in ["play", "find"]:
			var cur_idx := GameState.question_index
			if cur_idx < GameState.results.size():
				GameState.results[cur_idx] = "wrong" if _question_missed else "right"
				if is_instance_valid(_play_garland):
					var slot_pos := _play_garland.get_slot_global_pos(cur_idx)
					var cap_idx: int = cur_idx
					_stage.fly_star_to_hud(buddy_pos, slot_pos, func():
						if is_instance_valid(_play_garland):
							_play_garland.set_results(GameState.results, cap_idx)
							_play_garland.pop_star(cap_idx)
						AudioMgr.sfx_star()
					)
		else:
			GameState.practice_total += 1
			if not _question_missed:
				GameState.practice_correct += 1
			if is_instance_valid(_play_practice_lbl):
				_play_practice_lbl.text = str(GameState.practice_correct)
				var jar_panel := _play_practice_lbl.get_parent().get_parent() as Control
				if is_instance_valid(jar_panel):
					jar_panel.pivot_offset = jar_panel.size * 0.5
					var jtw := jar_panel.create_tween()
					jtw.tween_property(jar_panel, "scale", Vector2(1.24, 1.24), 0.12).set_trans(Tween.TRANS_BACK)
					jtw.tween_property(jar_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_ELASTIC)

		# Give toddlers a warm, unhurried 2.15s to savor the munch/sip/scrub/hug/bounce payoff!
		var t := get_tree().create_timer(2.15)
		t.timeout.connect(func():
			if _current_screen != "play":
				return
			if GameState.mode in ["play", "find"]:
				GameState.question_index += 1
				if GameState.question_index >= GameState.play_questions:
					_finish_session()
				elif GameState.mode == "find":
					_build_find_round()
				else:
					_build_choice_round()
			else:
				_build_choice_round()
		)

	var already_at_buddy := was_dragged and origin_pos.distance_to(buddy_pos) < 175.0
	_stage.fly_item_to_target(item, origin_pos, buddy_pos, on_land, reaction, already_at_buddy)

func _handle_play_wrong(node: Control, tapped_id: String, is_find: bool) -> void:
	_misses += 1
	_question_missed = true
	_combo_streak = 0
	AudioMgr.sfx_boing()
	_stage.micro_shake(6.0)

	var tap_center := (node.global_position + node.size * 0.5) if is_instance_valid(node) else (get_viewport_rect().size * 0.5)
	_stage.burst_dust_puff(tap_center, Color("#ffe3d4"), 11)
	var oops_txt := "Oops~ ?" if GameState.lang == "en" else GameData.fmt_zh("哎呀~ 再找找！", GameState.zh_script)
	_stage.show_floating_badge(tap_center + Vector2(0, -68.0), oops_txt, Color("#fff0e4"), Color("#e89a72"), false)

	if is_instance_valid(_play_buddy):
		_play_buddy.play_confused_tilt()
	if is_instance_valid(_play_bubble) and not _current_round.is_empty():
		_play_bubble.set_prompt(_tp(_current_round["prompt_en"], _current_round["prompt_zh"]), "oops")

	if node is ToyWidgets.DraggableFeltToy:
		node.play_wrong_wobble()
	else:
		# Fun per-item micro toy reaction + squishy bounce + gentle dim on wrong Find prop!
		_play_prop_reaction(node, tapped_id)
		if is_instance_valid(node):
			node.create_tween().tween_property(node, "modulate", Color(0.88, 0.85, 0.82, 0.72), 0.24)

	if is_find:
		var tapped := GameData.get_item(tapped_id)
		var want := GameData.get_item(_current_round["correct_id"])
		AudioMgr.speak_bilingual(
			"That's the %s. Find the %s!" % [tapped["en"], want["en"]],
			"那是%s，找%s喔！" % [tapped["zh"], want["zh"]]
		)
	else:
		AudioMgr.speak_bilingual("Try again!", "再試一次喔！")

	var container: Node = _play_find_stage if is_find else _play_tray_row
	var target_name: String = ("Prop_" if is_find else "Toy_") + str(_current_round["correct_id"])
	if is_instance_valid(container):
		var right_node := container.get_node_or_null(target_name) as Control
		if right_node:
			var hint_lvl := 2 if _misses >= 2 else 1
			if hint_lvl >= 2:
				AudioMgr.sfx_sparkle()
			if right_node is ToyWidgets.DraggableFeltToy:
				right_node.set_hint_guide(hint_lvl)
			else:
				var art := right_node.find_child("_ItemArt", true, false)
				if art and art.material is ShaderMaterial:
					(art.material as ShaderMaterial).set_shader_parameter("hint_glow", 1.0)
				var spot := right_node.find_child("_FindSpot", true, false)
				if spot is ToyWidgets.ToySpotlightMat:
					(spot as ToyWidgets.ToySpotlightMat).hint_mode = true
					(spot as ToyWidgets.ToySpotlightMat).highlight = true
				if hint_lvl >= 2 and right_node.find_child("_GuidePtr", true, false) == null:
					var ptr := ToyWidgets.GuideStarPointer.new()
					ptr.name = "_GuidePtr"
					ptr.set_anchors_preset(Control.PRESET_TOP_WIDE)
					ptr.offset_top = -38
					ptr.offset_bottom = 12
					ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
					right_node.add_child(ptr)
			if _hint_tween and _hint_tween.is_valid():
				_hint_tween.kill()
			right_node.pivot_offset = right_node.size * 0.5
			_hint_tween = right_node.create_tween().set_loops()
			_hint_tween.tween_property(right_node, "scale", Vector2(1.13, 1.13), 0.38).set_trans(Tween.TRANS_SINE)
			_hint_tween.tween_property(right_node, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_SINE)

func _play_prop_reaction(node: Control, item_id: String) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	if item_id in ["car", "bus", "truck", "taxi", "train", "bike", "plane", "helicopter", "rocket"]:
		var ox := node.position.x
		tw.tween_property(node, "position:x", ox + 26.0, 0.14).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(node, "scale", Vector2(1.14, 0.88), 0.10)
		tw.tween_property(node, "position:x", ox, 0.24).set_trans(Tween.TRANS_BACK)
		tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.20)
	elif item_id in ["flower", "sun", "star", "clock", "carousel"]:
		tw.tween_property(node, "rotation_degrees", 26.0, 0.11)
		tw.parallel().tween_property(node, "scale", Vector2(1.16, 0.86), 0.10)
		tw.tween_property(node, "rotation_degrees", -24.0, 0.13)
		tw.tween_property(node, "rotation_degrees", 0.0, 0.14).set_trans(Tween.TRANS_ELASTIC)
		tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.16)
	else:
		# Expressive squishy felt jelly-wobble!
		tw.tween_property(node, "scale", Vector2(1.22, 0.78), 0.08).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(node, "rotation_degrees", -13.0, 0.08)
		tw.tween_property(node, "scale", Vector2(0.88, 1.14), 0.09)
		tw.parallel().tween_property(node, "rotation_degrees", 11.0, 0.09)
		tw.tween_property(node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
		tw.parallel().tween_property(node, "rotation_degrees", 0.0, 0.14)

# ==============================================================================
# SPATIAL LIVING FIND ROOMS
# ==============================================================================
func _build_find_round() -> void:
	if not is_instance_valid(_play_find_stage):
		return
	_locked = false
	_misses = 0
	_question_missed = false
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	for tw in _find_bob_tweens:
		if tw and tw.is_valid():
			tw.kill()
	_find_bob_tweens.clear()

	for ch in _play_find_stage.get_children():
		if ch != _play_buddy:
			ch.queue_free()

	var unused: Array = []
	for pid in _find_active_props:
		if not (pid in _find_used_targets):
			unused.append(pid)
	if unused.is_empty():
		_find_used_targets.clear()
		unused = _find_active_props.duplicate()
	var target_id: String = unused[randi() % unused.size()]
	_find_used_targets.append(target_id)

	var item := GameData.get_item(target_id)
	_current_round = {
		"id": "find-" + target_id,
		"feeling": "happy",
		"correct_id": target_id,
		"prompt_en": "Find the %s!" % item["en"],
		"prompt_zh": "找一找：%s在哪裡？" % item["zh"],
		"praise_en": "Yes! You found the %s!" % item["en"],
		"praise_zh": "找到了！是%s！好棒！" % item["zh"],
		"word_en": item["en"],
		"word_zh": item["zh"],
	}
	_update_play_prompt_text()

	var scene_anchors: Dictionary = FIND_ITEM_ANCHORS.get(GameState.scene_id, FIND_ITEM_ANCHORS["home"])
	var stage_sz := _play_find_stage.size
	if stage_sz.x < 100.0:
		stage_sz = Vector2(get_viewport_rect().size.x - 32.0, get_viewport_rect().size.y - 190.0)

	var n_props := _find_active_props.size()
	var prop_px := 134 if n_props <= 4 else (118 if n_props <= 6 else 104)
	match _layout_profile:
		"phone_port":
			prop_px = 122 if n_props <= 4 else (108 if n_props <= 6 else 96)
		"ipad_port":
			prop_px = 138 if n_props <= 4 else (122 if n_props <= 6 else 110)
		"phone_land":
			prop_px = 114 if n_props <= 4 else (102 if n_props <= 6 else 90)

	for i in range(n_props):
		var pid: String = _find_active_props[i]
		var pit := GameData.get_item(pid)
		var norm_pt: Vector2 = scene_anchors.get(pid, Vector2(0.5, 0.6))
		var pos := Vector2(norm_pt.x * stage_sz.x - prop_px * 0.5, norm_pt.y * stage_sz.y - prop_px * 0.5)
		if _layout_profile != "desktop":
			pos.x = clampf(pos.x, 4.0, maxf(4.0, stage_sz.x - float(prop_px) - 4.0))
			pos.y = clampf(pos.y, 6.0, maxf(6.0, stage_sz.y - float(prop_px) - 6.0))
			if _is_phone_port() and pos.x < 98.0 and pos.y < 98.0:
				pos.x = minf(maxf(4.0, stage_sz.x - float(prop_px) - 4.0), 98.0)

		var btn := Button.new()
		btn.name = "Prop_" + pid
		btn.flat = true
		btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.position = pos
		btn.size = Vector2(prop_px, prop_px)
		btn.pivot_offset = Vector2(prop_px * 0.5, prop_px * 0.5)

		var spot := ToyWidgets.ToySpotlightMat.new()
		spot.name = "_FindSpot"
		spot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(spot)

		var sh := FeltPuppets.GroundShadow.new()
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sh.configure(0.90, 0.80, 0.25)
		sh.set_surface_tone(_stage.get_surface_tone_for_scene("room_" + GameState.scene_id))
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(sh)

		var art := UIFactory.make_item_visual(pit, int(prop_px * 0.88), 5.6)
		art.name = "_ItemArt"
		art.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		var half := int(prop_px * 0.44)
		art.offset_left = -half
		art.offset_right = half
		art.offset_top = -half - 4
		art.offset_bottom = half - 4
		btn.add_child(art)

		var captured_id: String = pid
		var cap_btn: Button = btn
		var cap_spot: ToyWidgets.ToySpotlightMat = spot
		var cap_sh: FeltPuppets.GroundShadow = sh
		btn.mouse_entered.connect(func():
			if _locked or not is_instance_valid(cap_btn):
				return
			cap_spot.highlight = true
			cap_sh.set_dynamic(0.92, 0.46)
			AudioMgr.sfx_hover()
			var cpos := cap_btn.global_position + cap_btn.size * 0.5
			if is_instance_valid(_play_buddy):
				_play_buddy.look_toward(cpos)
			_stage.emit_drag_sparkle(cpos + Vector2(0, -14.0), Color("#ffe066"))
			var htw := cap_btn.create_tween()
			htw.tween_property(cap_btn, "scale", Vector2(1.14, 1.14), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
		btn.mouse_exited.connect(func():
			if not is_instance_valid(cap_btn):
				return
			if not cap_spot.hint_mode:
				cap_spot.highlight = false
			cap_sh.set_dynamic(1.0, 0.0)
			if not _locked:
				cap_btn.create_tween().tween_property(cap_btn, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_SINE)
		)
		btn.pressed.connect(func():
			if _locked or _current_round.is_empty():
				return
			if captured_id == _current_round["correct_id"]:
				_handle_play_correct(captured_id, cap_btn.global_position + cap_btn.size * 0.5, cap_btn, false)
			else:
				_handle_play_wrong(cap_btn, captured_id, true)
		)
		_play_find_stage.add_child(btn)

		# Playful pop-in entrance + gentle floating bob!
		btn.scale = Vector2(0.4, 0.4)
		var pop := btn.create_tween()
		pop.tween_interval(float(i) * 0.06)
		pop.tween_property(btn, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		var base_y := btn.position.y
		var bob := btn.create_tween().set_loops()
		bob.tween_interval(float(i % 4) * 0.18)
		bob.tween_property(btn, "position:y", base_y - 5.0, 1.15).set_trans(Tween.TRANS_SINE)
		bob.tween_property(btn, "position:y", base_y + 3.0, 1.15).set_trans(Tween.TRANS_SINE)
		_find_bob_tweens.append(bob)

	_speak_current_prompt()

func _update_play_prompt_text() -> void:
	if not is_instance_valid(_play_bubble) or _current_round.is_empty():
		return
	_play_bubble.set_prompt(_tp(_current_round["prompt_en"], _current_round["prompt_zh"]))

func _speak_current_prompt() -> void:
	if _current_round.is_empty():
		return
	AudioMgr.speak_bilingual(
		_current_round.get("prompt_en", ""),
		_current_round.get("prompt_zh", ""),
		_current_round.get("word_en", ""),
		_current_round.get("word_zh", "")
	)

func _on_tap_play_buddy() -> void:
	AudioMgr.sfx_pick()
	if is_instance_valid(_play_buddy):
		var bpos := _play_buddy.global_position + _play_buddy.size * 0.5
		_stage.burst_hearts(bpos, 8)
		_stage.burst_stars(bpos, 12, Color("#ffe066"))
	var ani := GameData.get_animal(GameState.animal_id)
	AudioMgr.speak_bilingual("Yay! %s loves you!" % ani["en"], "%s最喜歡你了！" % ani["zh"])

func _finish_session() -> void:
	var rights := 0
	for r in GameState.results:
		if r == "right":
			rights += 1
	GameState.bump_streak()
	GameState.try_unlock_reward(rights)
	show_screen("celebrate")

# ==============================================================================
# 2B. MATCH PAIR (MEMORY MATCH) SCREEN
# ==============================================================================
func _build_memory_screen() -> void:
	GameState.mode = "memory"
	var is_port := _is_portrait()
	var is_ph_port := _is_phone_port()
	var is_ph_land := (_layout_profile == "phone_land")
	var is_ipad_land := (_layout_profile == "ipad_land")

	var mem_root := Control.new()
	mem_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mem_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(mem_root)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 6 if (is_ph_port or is_ph_land) else 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mem_root.add_child(vb)

	# --- TOP HUD ---
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 6 if is_ph_port else (8 if is_ph_land else 10))
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hud)

	var btn_sz := 46 if (is_ph_port or is_ph_land) else (52 if is_ipad_land else 56)
	var btn_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, btn_sz)
	btn_home.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.stop_speech()
		_memory_board_gen += 1
		show_screen("title")
	)
	hud.add_child(btn_home)

	var mid_h := VBoxContainer.new()
	mid_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_h.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_h.add_theme_constant_override("separation", 1)
	mid_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title_fsz := 24 if is_ph_port else (22 if is_ph_land else (26 if is_ipad_land else 28))
	var sub_fsz := 14 if (is_ph_port or is_ph_land) else 16
	_memory_title_lbl = UIFactory.make_label(_t("memory_title"), title_fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, is_port, true)
	mid_h.add_child(_memory_title_lbl)
	_memory_sub_lbl = UIFactory.make_label(_format_memory_sub(0, GameState.memory_pairs), sub_fsz, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, is_port, true)
	mid_h.add_child(_memory_sub_lbl)

	if is_port:
		var hud_sp := Control.new()
		hud_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hud_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(hud_sp)
	else:
		hud.add_child(mid_h)

	var prog_pill := PanelContainer.new()
	prog_pill.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_YELLOW, 20, 2, UIFactory.COL_ORANGE, 4, 10 if is_ph_port else 14, 5 if is_ph_port else 6, 4))
	UIFactory.add_stitch_to_panel(prog_pill, UIFactory.COL_YELLOW, 20)
	_memory_prog_lbl = UIFactory.make_label("%d/%d" % [0, GameState.memory_pairs], 16 if is_ph_port else 18, UIFactory.COL_INK)
	prog_pill.add_child(_memory_prog_lbl)
	hud.add_child(prog_pill)

	_memory_restart_btn = UIFactory.make_pill_button(_t("memory_restart"), UIFactory.COL_CREAM, "res://assets/ui/sparkles.svg", 14 if is_ph_port else 16, 44 if (is_ph_port or is_ph_land) else 48)
	_memory_restart_btn.pressed.connect(func():
		AudioMgr.sfx_pick()
		AudioMgr.stop_speech()
		_start_memory_board(GameState.memory_pairs)
	)
	hud.add_child(_memory_restart_btn)

	var lang_h := 44 if (is_ph_port or is_ph_land) else 52
	_memory_lang_btn = UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 14 if is_ph_port else 15, lang_h)
	_memory_lang_btn.custom_minimum_size = Vector2(60 if is_ph_port else 72, lang_h)
	_memory_lang_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
	)
	hud.add_child(_memory_lang_btn)

	_memory_music_btn = UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, btn_sz)
	_memory_music_btn.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	hud.add_child(_memory_music_btn)

	if is_port:
		vb.add_child(mid_h)

	# --- SIZE BAR (2 / 3 / 6 PAIRS) ---
	var size_bar := HBoxContainer.new()
	size_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	size_bar.add_theme_constant_override("separation", 10 if is_ph_port else 12)
	size_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(size_bar)

	_memory_size_btns.clear()
	var sz_h := 42 if (is_ph_port or is_ph_land) else 46
	var sz_w := 100 if is_ph_port else 116
	for psz in GameState.VALID_MEMORY_PAIRS:
		var p_val: int = psz
		var btn := UIFactory.make_pill_button(_t("memory_size_%d" % p_val), UIFactory.COL_CREAM, "", 15 if is_ph_port else 17, sz_h)
		btn.custom_minimum_size = Vector2(sz_w, sz_h)
		btn.pressed.connect(func():
			AudioMgr.sfx_pick()
			AudioMgr.stop_speech()
			_start_memory_board(p_val)
		)
		size_bar.add_child(btn)
		_memory_size_btns[p_val] = btn

	# --- CENTERED CARD GRID ---
	var board_center := CenterContainer.new()
	board_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(board_center)

	_memory_grid = GridContainer.new()
	_memory_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_memory_grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_memory_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_center.add_child(_memory_grid)

	# --- BUDDY COMPANION (Clear of centered grid on EVERY device!) ---
	var surface_tone := _stage.get_surface_tone_for_scene(FeltStage.get_buddy_scene_key(GameState.animal_id))
	var buddy_holder := Control.new()
	buddy_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_port:
		var b_dim := 92 if is_ph_port else 112
		buddy_holder.custom_minimum_size = Vector2(b_dim, b_dim)
		var b_center := CenterContainer.new()
		b_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b_center.add_child(buddy_holder)
		vb.add_child(b_center)
	else:
		var b_dim := 92 if is_ph_land else (110 if is_ipad_land else 132)
		buddy_holder.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		buddy_holder.offset_left = 4 if (is_ph_land or is_ipad_land) else 8
		buddy_holder.offset_right = buddy_holder.offset_left + b_dim
		buddy_holder.offset_bottom = -6 if (is_ph_land or is_ipad_land) else -8
		buddy_holder.offset_top = buddy_holder.offset_bottom - b_dim
		mem_root.add_child(buddy_holder)

	var seat_mat := FeltSeatMat.new()
	seat_mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seat_mat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buddy_holder.add_child(seat_mat)

	_play_buddy = FeltPuppets.FeltBuddy.new()
	_play_buddy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_play_buddy.setup(GameState.animal_id, "happy", true, true, surface_tone)
	_play_buddy.tapped.connect(_on_tap_play_buddy)
	buddy_holder.add_child(_play_buddy)

	_start_memory_board(GameState.memory_pairs)

func _memory_card_layout_for(p: int) -> Dictionary:
	match _layout_profile:
		"phone_port":
			if p == 2:
				return {"cols": 2, "size": Vector2(204, 188), "hsep": 14, "vsep": 14}
			if p == 3:
				return {"cols": 2, "size": Vector2(188, 154), "hsep": 14, "vsep": 12}
			return {"cols": 3, "size": Vector2(144, 124), "hsep": 10, "vsep": 10}
		"ipad_port":
			if p == 2:
				return {"cols": 2, "size": Vector2(228, 210), "hsep": 20, "vsep": 18}
			if p == 3:
				return {"cols": 2, "size": Vector2(204, 176), "hsep": 18, "vsep": 14}
			return {"cols": 3, "size": Vector2(176, 136), "hsep": 14, "vsep": 12}
		"ipad_land":
			if p == 2:
				return {"cols": 2, "size": Vector2(168, 156), "hsep": 18, "vsep": 14}
			if p == 3:
				return {"cols": 3, "size": Vector2(156, 146), "hsep": 16, "vsep": 14}
			return {"cols": 4, "size": Vector2(140, 120), "hsep": 12, "vsep": 10}
		"phone_land":
			if p == 2:
				return {"cols": 2, "size": Vector2(148, 138), "hsep": 14, "vsep": 10}
			if p == 3:
				return {"cols": 3, "size": Vector2(140, 128), "hsep": 12, "vsep": 10}
			return {"cols": 4, "size": Vector2(126, 102), "hsep": 10, "vsep": 8}
		_:
			return {
				"cols": 2 if p == 2 else (3 if p == 3 else 4),
				"size": ToyWidgets.FeltMemoryCard.size_for_pairs(p),
				"hsep": 20 if p == 2 else (18 if p == 3 else 16),
				"vsep": 16 if p <= 3 else 12,
			}

func _start_memory_board(pairs: int = -1) -> void:
	_memory_board_gen += 1
	var p: int = GameState.memory_pairs if pairs <= 0 else (6 if pairs == 6 else (3 if pairs == 3 else 2))
	GameState.set_memory_pairs(p)
	GameState.memory_moves = 0
	GameState.memory_matched = 0
	_memory_locked = false
	_memory_flipped.clear()
	_memory_cards.clear()

	_sync_memory_size_bar()
	_update_memory_hud()

	if not is_instance_valid(_memory_grid):
		return

	var old_children := _memory_grid.get_children()
	for ch in old_children:
		_memory_grid.remove_child(ch)
		ch.queue_free()

	var mlay := _memory_card_layout_for(p)
	_memory_grid.columns = int(mlay["cols"])
	_memory_grid.add_theme_constant_override("h_separation", int(mlay["hsep"]))
	_memory_grid.add_theme_constant_override("v_separation", int(mlay["vsep"]))

	var pool := GameData.MEMORY_ITEM_POOL.duplicate()
	pool.shuffle()
	var chosen := pool.slice(0, p)
	var deck_ids: Array[String] = []
	for cid in chosen:
		deck_ids.append(str(cid))
		deck_ids.append(str(cid))
	deck_ids.shuffle()

	var card_sz: Vector2 = mlay["size"]
	var surface_tone := _stage.get_surface_tone_for_scene(FeltStage.get_buddy_scene_key(GameState.animal_id))
	for idx in range(deck_ids.size()):
		var cid: String = deck_ids[idx]
		var item := GameData.get_item(cid)
		var card := ToyWidgets.FeltMemoryCard.new()
		card.setup(idx, item, _tp(item["en"], item["zh"]), p, surface_tone, card_sz)
		card.card_tapped.connect(_on_memory_card_tap)
		_memory_grid.add_child(card)
		_memory_cards.append({
			"id": cid,
			"flipped": false,
			"matched": false,
			"node": card,
		})

		card.scale = Vector2(0.55, 0.55)
		card.pivot_offset = card.custom_minimum_size * 0.5
		var ptw := card.create_tween()
		ptw.tween_interval(float(idx) * 0.04)
		ptw.tween_property(card, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _sync_memory_size_bar() -> void:
	for psz in _memory_size_btns:
		var btn: Button = _memory_size_btns[psz]
		if not is_instance_valid(btn):
			continue
		var is_act: bool = (int(psz) == GameState.memory_pairs)
		var bg := UIFactory.COL_YELLOW if is_act else UIFactory.COL_CREAM
		var rim := UIFactory.COL_ORANGE if is_act else Color(0, 0, 0, 0)
		UIFactory.style_button(btn, bg, 23, rim, 17, 5, true)

func _update_memory_hud() -> void:
	if is_instance_valid(_memory_prog_lbl):
		_memory_prog_lbl.text = "%d/%d" % [GameState.memory_matched, GameState.memory_pairs]
	if is_instance_valid(_memory_sub_lbl):
		_memory_sub_lbl.text = _format_memory_sub(GameState.memory_matched, GameState.memory_pairs)

func _update_memory_texts() -> void:
	if is_instance_valid(_memory_title_lbl):
		_memory_title_lbl.text = _t("memory_title")
	if is_instance_valid(_memory_restart_btn):
		_memory_restart_btn.text = _t("memory_restart")
	if is_instance_valid(_memory_lang_btn):
		_memory_lang_btn.text = GameState.lang_badge_text()
	for psz in _memory_size_btns:
		var btn: Button = _memory_size_btns[psz]
		if is_instance_valid(btn):
			btn.text = _t("memory_size_%d" % int(psz))
	_update_memory_hud()
	for entry in _memory_cards:
		var card: ToyWidgets.FeltMemoryCard = entry["node"]
		if is_instance_valid(card):
			var item := GameData.get_item(str(entry["id"]))
			card.label_text = _tp(item["en"], item["zh"])
			for desc in card.find_children("*", "Label", true, false):
				(desc as Label).text = card.label_text

func _on_memory_card_tap(idx: int) -> void:
	if _memory_locked or _current_screen != "memory":
		return
	if idx < 0 or idx >= _memory_cards.size():
		return
	var entry: Dictionary = _memory_cards[idx]
	if entry["flipped"] or entry["matched"]:
		return

	entry["flipped"] = true
	_memory_flipped.append(idx)
	var card_node: ToyWidgets.FeltMemoryCard = entry["node"]
	if is_instance_valid(card_node):
		card_node.set_flipped(true, true)
	AudioMgr.sfx_click()

	var item := GameData.get_item(str(entry["id"]))
	AudioMgr.speak_bilingual(item["en"], item["zh"], item["en"], item["zh"])

	if _memory_flipped.size() < 2:
		return

	GameState.memory_moves += 1
	var i1: int = _memory_flipped[0]
	var i2: int = _memory_flipped[1]
	var c1: Dictionary = _memory_cards[i1]
	var c2: Dictionary = _memory_cards[i2]

	if c1["id"] == c2["id"]:
		c1["matched"] = true
		c2["matched"] = true
		c1["flipped"] = false
		c2["flipped"] = false
		_memory_flipped.clear()
		GameState.memory_matched += 1
		_update_memory_hud()

		for matched_card in [c1["node"], c2["node"]]:
			if is_instance_valid(matched_card):
				matched_card.set_matched(true)
				_stage.burst_stars(matched_card.global_position + matched_card.size * 0.5, 12, Color("#ffe066"))
		AudioMgr.sfx_success()
		AudioMgr.sfx_star()
		if is_instance_valid(_play_buddy):
			_play_buddy.play_celebrate_dance("play")

		if GameState.memory_matched >= GameState.memory_pairs:
			_memory_locked = true
			var gen := _memory_board_gen
			var wt := get_tree().create_timer(0.85)
			wt.timeout.connect(func():
				if gen != _memory_board_gen or _current_screen != "memory":
					return
				_win_memory_session()
			)
	else:
		_memory_locked = true
		if is_instance_valid(_play_buddy):
			_play_buddy.play_confused_tilt()
		AudioMgr.sfx_boing()
		var gen := _memory_board_gen
		var mt := get_tree().create_timer(0.90)
		mt.timeout.connect(func():
			if gen != _memory_board_gen or _current_screen != "memory":
				return
			for mi in [i1, i2]:
				if mi >= 0 and mi < _memory_cards.size():
					_memory_cards[mi]["flipped"] = false
					var mn: ToyWidgets.FeltMemoryCard = _memory_cards[mi]["node"]
					if is_instance_valid(mn):
						mn.play_mismatch_wobble()
						mn.set_flipped(false, true)
			_memory_flipped.clear()
			_memory_locked = false
		)

func _win_memory_session() -> void:
	GameState.bump_streak()
	if GameState.memory_pairs >= 3:
		GameState.unlock_any_reward()
	else:
		GameState.last_reward = {}
	show_screen("celebrate")

# ==============================================================================
# 3. 7-BUDDY DANCE PARTY & SPINNING WOOL-FELT RECORD PLAYER (Replaces Song List!)
# ==============================================================================
func _build_music_party_screen() -> void:
	_party_buddies.clear()
	var is_port := _is_portrait()
	var is_ph_port := _is_phone_port()
	var is_ph_land := (_layout_profile == "phone_land")
	var is_ipad_land := (_layout_profile == "ipad_land")

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 6 if is_ph_land else 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(vb)

	# Minimal top header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8 if is_ph_port else 12)
	vb.add_child(hdr)
	var b_back := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 48 if (is_ph_port or is_ph_land) else 58)
	b_back.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("title"))
	hdr.add_child(b_back)

	var mid_h := VBoxContainer.new()
	mid_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_h.add_child(UIFactory.make_label(_t("dance_party_title"), 22 if is_ph_port else (24 if is_ph_land else 30), UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	mid_h.add_child(UIFactory.make_label(_t("dance_party_hint"), 14 if (is_ph_port or is_ph_land) else 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	hdr.add_child(mid_h)

	var prog := PanelContainer.new()
	prog.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_YELLOW, 20, 2, UIFactory.COL_ORANGE, 3, 12 if is_ph_port else 14, 6, 3))
	prog.add_child(UIFactory.make_label(GameState.music_progress(), 16 if is_ph_port else 18, UIFactory.COL_INK))
	hdr.add_child(prog)

	# --- 7 WOOL-FELT BUDDIES DANCING TOGETHER ON THE PLAYROOM STAGE! ---
	var make_party_pup := func(a: Dictionary, psz: Vector2) -> FeltPuppets.FeltBuddy:
		var pup := FeltPuppets.FeltBuddy.new()
		pup.custom_minimum_size = psz
		pup.size_flags_vertical = Control.SIZE_SHRINK_END
		pup.setup(a["id"], "happy", true, true, "wood")
		pup.set_dance_mode(AudioMgr.music_on)
		pup.tapped.connect(func():
			AudioMgr.sfx_star()
			var bpos := pup.global_position + pup.size * 0.5
			_stage.burst_hearts(bpos, 8)
			_stage.burst_stars(bpos, 12, Color("#ffe066"))
		)
		_party_buddies.append(pup)
		return pup

	if is_port:
		var stage_vb := VBoxContainer.new()
		stage_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		stage_vb.add_theme_constant_override("separation", 4)
		stage_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stage_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(stage_vb)

		var psz := Vector2(104, 114) if is_ph_port else Vector2(138, 146)
		for slice_range in [[0, 4], [4, GameData.ANIMALS.size()]]:
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 8 if is_ph_port else 12)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stage_vb.add_child(row)
			for idx in range(slice_range[0], mini(slice_range[1], GameData.ANIMALS.size())):
				row.add_child(make_party_pup.call(GameData.ANIMALS[idx], psz))
	else:
		var stage_hb := HBoxContainer.new()
		stage_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		stage_hb.add_theme_constant_override("separation", 4)
		stage_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stage_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(stage_hb)

		var psz := Vector2(96, 102) if is_ph_land else (Vector2(114, 128) if is_ipad_land else Vector2(130, 148))
		for a in GameData.ANIMALS:
			stage_hb.add_child(make_party_pup.call(a, psz))

	# --- CENTER SPINNING RECORD PLAYER ---
	var rec_center := CenterContainer.new()
	vb.add_child(rec_center)

	var rec_sz := Vector2(360, 210)
	match _layout_profile:
		"phone_port":
			rec_sz = Vector2(352, 198)
		"ipad_port":
			rec_sz = Vector2(380, 218)
		"ipad_land":
			rec_sz = Vector2(336, 190)
		"phone_land":
			rec_sz = Vector2(296, 152)
	_party_player = ToyWidgets.FeltRecordPlayer.new()
	_party_player.custom_minimum_size = rec_sz
	_party_player.toggle_play_pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.toggle_music()
	)
	rec_center.add_child(_party_player)

	# --- BOTTOM HORIZONTAL CRATE OF COLORFUL YARN VINYL DISCS! ---
	var crate := PanelContainer.new()
	crate.custom_minimum_size = Vector2(0, 158 if is_ph_land else 188)
	crate.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.97, 0.91, 0.88), 26, 3, Color("#d8b690"), 5, 16, 10, 5))
	UIFactory.add_stitch_to_panel(crate, Color("#fcf4e6"), 26)
	vb.add_child(crate)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	crate.add_child(scroll)

	var disc_row := HBoxContainer.new()
	disc_row.add_theme_constant_override("separation", 12)
	scroll.add_child(disc_row)

	var all_tracks := GameData.all_music()
	for i in range(all_tracks.size()):
		var tr: Dictionary = all_tracks[i]
		var unlocked := GameState.is_music_unlocked(tr["id"])
		var disc := ToyWidgets.YarnDiscButton.new()
		disc.disc_color = DISC_COLORS[i % DISC_COLORS.size()]
		disc.unlocked = unlocked
		disc.is_current = (AudioMgr.music_on and AudioMgr.current_track_id == tr["id"])
		disc.title_str = _tp(tr["en"], tr["zh"]) if unlocked else _t("locked")
		var cap_tr: Dictionary = tr
		var cap_col: Color = disc.disc_color
		disc.pressed.connect(func():
			if not unlocked:
				AudioMgr.sfx_wrong()
				return
			AudioMgr.sfx_pick()
			if AudioMgr.music_on and AudioMgr.current_track_id == cap_tr["id"]:
				AudioMgr.stop_music()
			else:
				AudioMgr.play_track(cap_tr)
				_party_player.set_state(true, cap_col, _tp(cap_tr["en"], cap_tr["zh"]))
		)
		disc_row.add_child(disc)

	_sync_music_party_visuals()

func _sync_music_party_visuals() -> void:
	for pup in _party_buddies:
		if is_instance_valid(pup):
			pup.set_dance_mode(AudioMgr.music_on)
	if is_instance_valid(_party_player):
		var col := DISC_COLORS[0]
		var title := ""
		var all_tracks := GameData.all_music()
		for i in range(all_tracks.size()):
			if all_tracks[i]["id"] == AudioMgr.current_track_id:
				col = DISC_COLORS[i % DISC_COLORS.size()]
				title = _tp(all_tracks[i]["en"], all_tracks[i]["zh"])
				break
		_party_player.set_state(AudioMgr.music_on, col, title)

# ==============================================================================
# 4. INTERACTIVE QUIET-BOOK STICKER CANVAS + 3-BOOK FLIP ALBUM!
# ==============================================================================
func _build_quiet_book_screen() -> void:
	var is_ph_port := _is_phone_port()
	var is_ph_land := (_layout_profile == "phone_land")

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 8 if (is_ph_port or is_ph_land) else 10)
	_screen_host.add_child(vb)

	# Top bar: Home + Mode Tabs (Free-Stick Canvas | 3-Book Flip Album) + Progress
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10 if is_ph_port else 12)
	vb.add_child(hdr)

	var b_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 48 if (is_ph_port or is_ph_land) else 58)
	b_home.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("title"))
	hdr.add_child(b_home)

	var tabs := HBoxContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 10 if is_ph_port else 12)

	var tab_fsz := 16 if is_ph_port else 19
	var tab_h := 46 if (is_ph_port or is_ph_land) else 52
	var t_canvas := UIFactory.make_pill_button(_t("quiet_book_play"), UIFactory.COL_YELLOW if _sticker_tab == "canvas" else UIFactory.COL_CREAM, "res://assets/ui/sparkles.svg", tab_fsz, tab_h)
	t_canvas.pressed.connect(func(): AudioMgr.sfx_click(); _sticker_tab = "canvas"; show_screen("stickers", false))
	tabs.add_child(t_canvas)

	var t_album := UIFactory.make_pill_button(_t("quiet_book_album"), UIFactory.COL_YELLOW if _sticker_tab == "album" else UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", tab_fsz, tab_h)
	t_album.pressed.connect(func(): AudioMgr.sfx_click(); _sticker_tab = "album"; show_screen("stickers", false))
	tabs.add_child(t_album)

	if is_ph_port:
		var sp := Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr.add_child(sp)
	else:
		hdr.add_child(tabs)

	var prog := PanelContainer.new()
	prog.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_YELLOW, 20, 2, UIFactory.COL_ORANGE, 3, 14, 6, 3))
	prog.add_child(UIFactory.make_label(GameState.sticker_progress(), 16 if is_ph_port else 18, UIFactory.COL_INK))
	hdr.add_child(prog)

	if is_ph_port:
		vb.add_child(tabs)

	if _sticker_tab == "canvas":
		_build_sticker_play_canvas(vb)
	else:
		_build_sticker_flip_album(vb)

func _build_sticker_play_canvas(parent_vb: VBoxContainer) -> void:
	# Open interactive wool-felt meadow canvas where stickers can be dragged freely!
	var canvas := Control.new()
	canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_vb.add_child(canvas)

	# Soft stitched quiet-book corner/ribbon felt patches around meadow canvas (no flat rectangle box)
	var frame := QuietBookCanvasFrame.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(frame)

	if GameState.placed_stickers.is_empty():
		var half_tip := minf(300.0, get_viewport_rect().size.x * 0.44)
		var tip := UIFactory.make_label(_t("canvas_empty"), 20 if _is_phone_port() else 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
		tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		tip.offset_left = -half_tip
		tip.offset_right = half_tip
		tip.offset_top = -36
		tip.offset_bottom = 36
		tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(tip)
	else:
		# Clear button in top-right of canvas
		var b_clr := UIFactory.make_pill_button(_t("canvas_clear"), Color("#fad8dc"), "", 15, 42)
		b_clr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		b_clr.offset_left = -126
		b_clr.offset_top = 10
		b_clr.offset_right = -12
		b_clr.offset_bottom = 52
		b_clr.pressed.connect(func():
			AudioMgr.sfx_click()
			GameState.clear_placed_stickers()
			show_screen("stickers", false)
		)
		canvas.add_child(b_clr)

	# Render every placed sticker as a draggable, bouncy wool-felt sticker on the meadow!
	call_deferred("_populate_placed_stickers", canvas)

	# Bottom ribbon tray of unlocked stickers to stick onto the canvas!
	var tray := PanelContainer.new()
	tray.custom_minimum_size = Vector2(0, 120 if _layout_profile == "phone_land" else 128)
	tray.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.97, 0.91, 0.92), 26, 3, Color("#d8b690"), 5, 14, 10, 5))
	UIFactory.add_stitch_to_panel(tray, Color("#fcf4e6"), 26)
	parent_vb.add_child(tray)

	var scroll := ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	tray.add_child(scroll)

	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 12)
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll.add_child(srow)

	var unlocked_list: Array = []
	for st in GameData.all_stickers():
		if GameState.is_sticker_unlocked(st["id"]):
			unlocked_list.append(st)

	if unlocked_list.is_empty():
		var empty_w := minf(880.0, maxf(260.0, get_viewport_rect().size.x - 64.0))
		var empty_lbl := UIFactory.make_label(_t("sticker_hint"), 17 if _is_phone_port() else 19, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_lbl.custom_minimum_size = Vector2(empty_w, 88)
		srow.add_child(empty_lbl)
	else:
		for st in unlocked_list:
			var b := Button.new()
			b.custom_minimum_size = Vector2(106, 94)
			UIFactory.style_button(b, Color("#fffaf0"), 18, Color("#e2c29c"), 14, 4, false)
			var img := UIFactory.make_tex_rect(st["src"], Vector2(88, 76))
			img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			img.offset_left = -44
			img.offset_right = 44
			img.offset_top = -38
			img.offset_bottom = 38
			b.add_child(img)
			var cap_st: Dictionary = st
			b.pressed.connect(func():
				AudioMgr.sfx_star()
				GameState.add_placed_sticker(cap_st["id"], randf_range(0.22, 0.78), randf_range(0.24, 0.72))
				AudioMgr.speak_bilingual(cap_st["en"] + "!", cap_st["zh"] + "！")
				show_screen("stickers", false)
			)
			srow.add_child(b)

func _populate_placed_stickers(canvas: Control) -> void:
	if not is_instance_valid(canvas):
		return
	var csz := canvas.size
	if csz.x < 100.0:
		csz = Vector2(get_viewport_rect().size.x - 32.0, get_viewport_rect().size.y - 240.0)
	var st_sz := Vector2(124, 96) if _is_phone_port() else Vector2(152, 118)
	var all_st := GameData.all_stickers()
	for i in range(GameState.placed_stickers.size()):
		var entry: Dictionary = GameState.placed_stickers[i]
		var st_def := {}
		for s in all_st:
			if s["id"] == entry["id"]:
				st_def = s
				break
		if st_def.is_empty():
			continue
		var ps := PlacedStickerNode.new()
		ps.sticker_def = st_def
		ps.placed_idx = i
		ps.canvas_ref = canvas
		ps.size = st_sz
		var px := clampf(float(entry["x"]) * csz.x - st_sz.x * 0.5, 4.0, maxf(4.0, csz.x - st_sz.x - 4.0))
		var py := clampf(float(entry["y"]) * csz.y - st_sz.y * 0.5, 4.0, maxf(4.0, csz.y - st_sz.y - 4.0))
		ps.position = Vector2(px, py)
		ps.tapped_sticker.connect(func(sdef: Dictionary, gpos: Vector2):
			AudioMgr.sfx_star()
			_stage.burst_hearts(gpos, 7)
			_stage.burst_stars(gpos, 12, Color("#ffe066"))
			AudioMgr.speak_bilingual(sdef["en"] + "!", sdef["zh"] + "！")
		)
		canvas.add_child(ps)

class PlacedStickerNode extends Control:
	signal tapped_sticker(sdef: Dictionary, gpos: Vector2)
	var sticker_def: Dictionary = {}
	var placed_idx: int = 0
	var canvas_ref: Control
	var _shadow: FeltPuppets.GroundShadow
	var _dragging: bool = false
	var _pressed: bool = false
	var _hovered: bool = false
	var _press_pos := Vector2.ZERO
	var _start_pos := Vector2.ZERO
	var _t: float = 0.0
	var _phase: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_phase = randf() * TAU

		_shadow = FeltPuppets.GroundShadow.new()
		_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_shadow.configure(0.98, 0.90, 0.24)
		_shadow.set_surface_tone("grass")
		add_child(_shadow)

		var card := PanelContainer.new()
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff7e8"), 22, 3, Color("#dec09b"), 6, 12, 10, 6))
		UIFactory.add_stitch_to_panel(card, Color("#f4e2c6"), 22)
		add_child(card)
		card.add_child(UIFactory.make_tex_rect(sticker_def.get("src", ""), Vector2(118, 86)))

		mouse_entered.connect(func():
			_hovered = true
			if not _dragging:
				pivot_offset = size * 0.5
				create_tween().tween_property(self, "scale", Vector2(1.06, 1.06), 0.14).set_trans(Tween.TRANS_BACK)
				_shadow.set_dynamic(0.95, 0.35)
		)
		mouse_exited.connect(func():
			_hovered = false
			if not _dragging:
				pivot_offset = size * 0.5
				create_tween().tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)
				_shadow.set_dynamic(1.0, 0.0)
		)

	func _process(delta: float) -> void:
		_t += delta
		if not _dragging and not _pressed:
			pivot_offset = size * 0.5
			rotation_degrees = sin(_t * 1.6 + _phase) * 1.6

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pressed = true
				_dragging = false
				_press_pos = event.global_position
				_start_pos = position
				z_index = 20
				pivot_offset = size * 0.5
				create_tween().tween_property(self, "scale", Vector2(1.10, 1.10), 0.10).set_trans(Tween.TRANS_BACK)
				_shadow.set_dynamic(0.88, 0.65)
			else:
				if not _pressed:
					return
				_pressed = false
				z_index = 0
				_shadow.set_dynamic(1.0, 0.0)
				if _dragging and is_instance_valid(canvas_ref):
					create_tween().tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
					var csz := canvas_ref.size
					GameState.update_placed_sticker(placed_idx, (position.x + size.x * 0.5) / maxf(1.0, csz.x), (position.y + size.y * 0.5) / maxf(1.0, csz.y))
				else:
					pivot_offset = size * 0.5
					var tw := create_tween()
					tw.tween_property(self, "scale", Vector2(1.18, 0.88), 0.08)
					tw.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
					tapped_sticker.emit(sticker_def, global_position + size * 0.5)
		elif event is InputEventMouseMotion and _pressed:
			if _press_pos.distance_to(event.global_position) > 10.0:
				_dragging = true
			if _dragging:
				position = _start_pos + (event.global_position - _press_pos)


class QuietBookCanvasFrame extends Control:
	# Soft stitched wool-felt corner ribbon patches framing the meadow canvas without harsh flat lines
	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()

	func _draw_corner_patch(pts: PackedVector2Array, fill: Color, lip: Color, stitch_pts: PackedVector2Array, stitch_col: Color) -> void:
		var sh_pts := PackedVector2Array()
		var lip_pts := PackedVector2Array()
		for p in pts:
			sh_pts.append(p + Vector2(0.0, 3.5))
			lip_pts.append(p + Vector2(0.0, 1.8))
		draw_colored_polygon(sh_pts, Color(0.28, 0.19, 0.14, 0.18))
		draw_colored_polygon(lip_pts, lip)
		draw_colored_polygon(pts, fill)
		var hi_pts := PackedVector2Array()
		var center := Vector2.ZERO
		for p in pts:
			center += p
		center /= float(maxi(1, pts.size()))
		for p in pts:
			hi_pts.append(center + (p - center) * 0.62 + Vector2(-1.0, -1.5))
		draw_colored_polygon(hi_pts, Color(fill.lightened(0.20).r, fill.lightened(0.20).g, fill.lightened(0.20).b, 0.45))
		UIFactory.draw_dashed_yarn_loop(self, stitch_pts, stitch_col, 6.0, 4.5, 2.0, false)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 80.0 or h < 80.0:
			return

		# Clean stitched wool-felt corner ribbon tabs at bottom-left and bottom-right (sky & top-right clear)
		var patch_r := 44.0
		var bl := UIFactory.ShapeCanvas.round_polygon(PackedVector2Array([
			Vector2(4.0, h - 4.0), Vector2(4.0, h - patch_r), Vector2(patch_r, h - 4.0)
		]), 10.0, 4)
		_draw_corner_patch(bl, Color("#fbc4d2"), Color("#d68fa1"), PackedVector2Array([Vector2(10.0, h - 32.0), Vector2(32.0, h - 10.0)]), Color("#c26f86"))

		var br := UIFactory.ShapeCanvas.round_polygon(PackedVector2Array([
			Vector2(w - 4.0, h - 4.0), Vector2(w - patch_r, h - 4.0), Vector2(w - 4.0, h - patch_r)
		]), 10.0, 4)
		_draw_corner_patch(br, Color("#bce7c4"), Color("#82ba8d"), PackedVector2Array([Vector2(w - 32.0, h - 10.0), Vector2(w - 10.0, h - 32.0)]), Color("#5e996a"))


class ActiveBuddyRing extends Control:
	# Soft breathing braided/quilted golden wool cushion halo beneath the selected Village Buddy!
	var _t: float = 0.0

	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _ellipse_pts(cx: float, cy: float, rx: float, ry: float, segs: int = 32, rot_off: float = 0.0) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in range(segs):
			var a := rot_off + TAU * float(i) / float(segs)
			pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
		return pts

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.915
		var pulse := 1.0 + sin(_t * 2.8) * 0.036
		var rx := size.x * 0.46 * pulse
		var ry := size.y * 0.145 * pulse

		# Warm feathered meadow shadow beneath golden cushion
		for l in range(3):
			var k := 1.12 - float(l) * 0.045
			draw_colored_polygon(_ellipse_pts(cx, cy + 4.5, rx * k, ry * k, 28), Color(0.28, 0.19, 0.11, 0.08 + float(l) * 0.03))

		# Thick lower golden-ochre cushion lip + puffy buttercup wool halo
		draw_colored_polygon(_ellipse_pts(cx, cy + 3.4, rx, ry, 32), Color(0.84, 0.58, 0.16, 0.72))
		draw_colored_polygon(_ellipse_pts(cx, cy, rx, ry, 32), Color(1.0, 0.87, 0.44, 0.82))
		# Soft top-left pillow dome highlight + warm honey center
		draw_colored_polygon(_ellipse_pts(cx - rx * 0.05, cy - ry * 0.14, rx * 0.84, ry * 0.76, 30), Color(1.0, 0.96, 0.78, 0.54))
		draw_colored_polygon(_ellipse_pts(cx, cy, rx * 0.62, ry * 0.56, 26), Color(1.0, 0.81, 0.34, 0.52))

		# Chunky two-tone embroidery yarn stitches around braided rim
		var outer_st := _ellipse_pts(cx, cy, rx * 0.90, ry * 0.88, 32, _t * 0.16)
		UIFactory.draw_dashed_yarn_loop(self, outer_st, Color("#d48622", 0.90), 6.5, 4.8, 2.5, true)
		var inner_st := _ellipse_pts(cx, cy, rx * 0.67, ry * 0.64, 28, -_t * 0.12)
		UIFactory.draw_dashed_yarn_loop(self, inner_st, Color("#fffaf0", 0.78), 5.0, 4.2, 1.8, true)


class FeltSeatMat extends Control:
	# Textured braided wool-felt rug with plush cushion rim, studio dome shading & concentric yarn stitches!
	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()

	func _ellipse_pts(cx: float, cy: float, rx: float, ry: float, segs: int = 34) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in range(segs):
			var a := TAU * float(i) / float(segs)
			pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
		return pts

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.92
		var rx := size.x * 0.445
		var ry := size.y * 0.135

		# Warm feathered ambient floor shadow beneath braided rug
		for l in range(3):
			var k := 1.12 - float(l) * 0.045
			draw_colored_polygon(_ellipse_pts(cx, cy + 5.0, rx * k, ry * k, 30), Color(0.30, 0.18, 0.10, 0.07 + float(l) * 0.03))

		# 1. Outer cream braided wool ring (lower lip + dome body + top-left studio highlight + yarn stitch)
		draw_colored_polygon(_ellipse_pts(cx, cy + 3.8, rx, ry, 36), Color("#d4b189"))
		draw_colored_polygon(_ellipse_pts(cx, cy, rx, ry, 36), Color("#fbf0dc"))
		draw_colored_polygon(_ellipse_pts(cx - rx * 0.04, cy - ry * 0.12, rx * 0.88, ry * 0.80, 32), Color("#fff9ee", 0.55))
		UIFactory.draw_dashed_yarn_loop(self, _ellipse_pts(cx, cy, rx * 0.91, ry * 0.89, 36), Color("#c99d6e", 0.78), 7.0, 5.0, 2.3, true)

		# 2. Middle pastel peach-rose braided band
		draw_colored_polygon(_ellipse_pts(cx, cy + 2.2, rx * 0.77, ry * 0.77, 34), Color("#dfb49c"))
		draw_colored_polygon(_ellipse_pts(cx, cy, rx * 0.77, ry * 0.77, 34), Color("#f7dcd0"))
		draw_colored_polygon(_ellipse_pts(cx - rx * 0.03, cy - ry * 0.08, rx * 0.67, ry * 0.62, 30), Color("#ffefe8", 0.50))
		UIFactory.draw_dashed_yarn_loop(self, _ellipse_pts(cx, cy, rx * 0.68, ry * 0.67, 32), Color("#fff8ee", 0.82), 5.8, 4.5, 2.0, true)

		# 3. Inner quilted meadow-sage medallion
		draw_colored_polygon(_ellipse_pts(cx, cy + 1.8, rx * 0.52, ry * 0.52, 30), Color("#bfd1aa"))
		draw_colored_polygon(_ellipse_pts(cx, cy, rx * 0.52, ry * 0.52, 30), Color("#e2efd3"))
		draw_colored_polygon(_ellipse_pts(cx - rx * 0.02, cy - ry * 0.06, rx * 0.43, ry * 0.40, 26), Color("#f4fae9", 0.62))
		UIFactory.draw_dashed_yarn_loop(self, _ellipse_pts(cx, cy, rx * 0.42, ry * 0.41, 28), Color("#94ae7d", 0.74), 4.8, 3.8, 1.8, true)

func _build_sticker_flip_album(parent_vb: VBoxContainer) -> void:
	var is_ph_port := _is_phone_port()
	# 3-Book Page Flip Tabs (No endless scroll!)
	var book_bar: Container
	if is_ph_port:
		var flow := HFlowContainer.new()
		flow.alignment = FlowContainer.ALIGNMENT_CENTER
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		book_bar = flow
	else:
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 12)
		book_bar = hb
	parent_vb.add_child(book_bar)

	for i in range(GameData.STICKER_BOOKS.size()):
		var bk: Dictionary = GameData.STICKER_BOOKS[i]
		var is_sel := (i == _sticker_book_idx)
		var bt := UIFactory.make_pill_button(_tp(bk["en"], bk["zh"]), UIFactory.COL_PINK if is_sel else UIFactory.COL_CREAM, "", 15 if is_ph_port else 17, 44 if is_ph_port else 46)
		var ci: int = i
		bt.pressed.connect(func(): AudioMgr.sfx_click(); _sticker_book_idx = ci; show_screen("stickers", false))
		book_bar.add_child(bt)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	parent_vb.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 2 if is_ph_port else 3
	grid.add_theme_constant_override("h_separation", 10 if is_ph_port else 14)
	grid.add_theme_constant_override("v_separation", 10 if is_ph_port else 14)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	var cur_book: Dictionary = GameData.STICKER_BOOKS[clampi(_sticker_book_idx, 0, GameData.STICKER_BOOKS.size() - 1)]
	for st in cur_book["stickers"]:
		var unlocked := GameState.is_sticker_unlocked(st["id"])
		var card := Button.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 152)
		var bg := UIFactory.COL_CREAM if unlocked else Color(0.95, 0.92, 0.86, 0.72)
		UIFactory.style_button(card, bg, 24, UIFactory.COL_ORANGE if unlocked else Color("#cbbba6"), 17, 6 if unlocked else 3, true)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 10
		cv.offset_right = -10
		cv.offset_top = 10
		cv.offset_bottom = -12
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 6)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var ic := CenterContainer.new()
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if unlocked:
			ic.add_child(UIFactory.make_tex_rect(st["src"], Vector2(134, 94)))
		else:
			var lock_img := UIFactory.make_tex_rect("res://assets/ui/lock.svg", Vector2(52, 52), true, 2.5)
			lock_img.modulate = Color(1, 1, 1, 0.65)
			ic.add_child(lock_img)
		cv.add_child(ic)

		var nl := UIFactory.make_label(_tp(st["en"], st["zh"]) if unlocked else "???", 16, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nl)

		if unlocked:
			var cap_st: Dictionary = st
			card.pressed.connect(func(): AudioMgr.sfx_star(); _open_sticker_viewer(cap_st))
		else:
			card.pressed.connect(func(): AudioMgr.sfx_click())
		grid.add_child(card)

func _open_sticker_viewer(st: Dictionary) -> void:
	_clear_modal()
	_modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 32, 4, UIFactory.COL_YELLOW, 10, 28, 24, 6))
	UIFactory.add_stitch_to_panel(card, UIFactory.COL_CREAM, 32)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var vp := get_viewport_rect().size
	var img_w := minf(520.0, maxf(240.0, vp.x - 88.0))
	var img_h := minf(340.0, img_w * 0.654)
	vb.add_child(UIFactory.make_tex_rect(st["src"], Vector2(img_w, img_h)))
	vb.add_child(UIFactory.make_label(_tp(st["en"], st["zh"]), 24 if _is_phone_port() else 28, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true))

	var close_btn := UIFactory.make_pill_button(_t("close"), UIFactory.COL_YELLOW, "", 22, 58)
	close_btn.custom_minimum_size = Vector2(180, 58)
	close_btn.pressed.connect(func(): AudioMgr.sfx_click(); _close_modal())
	var cc := CenterContainer.new()
	cc.add_child(close_btn)
	vb.add_child(cc)

	_stage.burst_stars(get_viewport_rect().size * 0.5, 22, Color("#ffe066"))
	AudioMgr.speak_bilingual(st["en"] + "!", st["zh"] + "！")

# ==============================================================================
# 5. CELEBRATION SCREEN (Tap-to-Open Wool-Felt Gift Box!)
# ==============================================================================
func _build_celebrate_screen() -> void:
	AudioMgr.sfx_celebrate()
	_stage.burst_confetti(get_viewport_rect().size.x)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(vb)

	var b_center := CenterContainer.new()
	vb.add_child(b_center)
	var buddy := FeltPuppets.FeltBuddy.new()
	buddy.custom_minimum_size = Vector2(175, 170)
	buddy.setup(GameState.animal_id, "happy", true, true, "grass")
	b_center.add_child(buddy)
	buddy.play_celebrate_dance("play")

	var is_memory := (GameState.mode == "memory")
	var is_port := _is_portrait()
	var is_ph_port := _is_phone_port()
	var title_txt := _t("memory_win_title") if is_memory else _t("all_done")
	vb.add_child(UIFactory.make_label(title_txt, 30 if is_ph_port else 38, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))

	if is_memory:
		var pairs_n := GameState.memory_pairs
		var moves_n := GameState.memory_moves
		var en_msg := GameData.t("memory_win_msg_fmt", "en", GameState.zh_script) % [pairs_n, moves_n]
		var zh_msg := GameData.t("memory_win_msg_fmt", "zh", GameState.zh_script) % [moves_n, pairs_n]
		var win_msg := en_msg if GameState.lang == "en" else (zh_msg + " / " + en_msg if GameState.lang == "both" else zh_msg)
		vb.add_child(UIFactory.make_label(win_msg, 20 if is_ph_port else 24, Color("#2f8f54"), HORIZONTAL_ALIGNMENT_CENTER, true, true))
	else:
		var rights := 0
		for r in GameState.results:
			if r == "right":
				rights += 1
		vb.add_child(UIFactory.make_label("%d / %d" % [rights, GameState.play_questions], 26 if is_ph_port else 30, Color("#2f8f54"), HORIZONTAL_ALIGNMENT_CENTER, false, true))

	var reward_holder := CenterContainer.new()
	vb.add_child(reward_holder)

	var reward := GameState.last_reward
	if not reward.is_empty():
		var gift_vb := VBoxContainer.new()
		gift_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		gift_vb.add_theme_constant_override("separation", 6)
		reward_holder.add_child(gift_vb)

		gift_vb.add_child(UIFactory.make_label(_t("tap_open_gift"), 22, Color("#d45c2a"), HORIZONTAL_ALIGNMENT_CENTER, false, true))
		var g_center := CenterContainer.new()
		gift_vb.add_child(g_center)
		var gift_box := FeltPuppets.FeltGiftBox.new()
		gift_box.custom_minimum_size = Vector2(180, 175)
		g_center.add_child(gift_box)

		if is_memory:
			AudioMgr.speak_bilingual("Yay! You matched all the cards! Tap the gift box to open!", "太棒了！全部配對成功！點一點打開驚喜禮物盒！")
		else:
			AudioMgr.speak_bilingual("All done! Tap the gift box to open!", "太棒了！點一點打開驚喜禮物盒！")

		gift_box.opened.connect(func():
			AudioMgr.sfx_celebrate()
			AudioMgr.sfx_star()
			_stage.punch_zoom(0.06)
			_stage.burst_confetti(get_viewport_rect().size.x)
			_stage.burst_stars(reward_holder.global_position + reward_holder.size * 0.5, 28, Color("#ffe066"))
			buddy.play_celebrate_dance("play")
			for ch in reward_holder.get_children():
				ch.queue_free()

			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff8db"), 28, 3, UIFactory.COL_ORANGE, 7, 26, 16, 6))
			UIFactory.add_stitch_to_panel(card, Color("#fff8db"), 28)
			reward_holder.add_child(card)

			var rvb := VBoxContainer.new()
			rvb.alignment = BoxContainer.ALIGNMENT_CENTER
			rvb.add_theme_constant_override("separation", 8)
			card.add_child(rvb)

			var it: Dictionary = reward["item"]
			if reward["type"] == "sticker":
				rvb.add_child(UIFactory.make_label(_t("new_sticker"), 22, Color("#cf601d")))
				var rc := CenterContainer.new()
				rc.add_child(UIFactory.make_tex_rect(it["src"], Vector2(165, 120)))
				rvb.add_child(rc)
				rvb.add_child(UIFactory.make_label(_tp(it["en"], it["zh"]), 20, UIFactory.COL_INK))
				AudioMgr.speak_bilingual("Wow! You unlocked a new sticker!", "哇！你獲得了一張新貼紙！")
			else:
				rvb.add_child(UIFactory.make_label(_t("new_song"), 22, Color("#cf601d")))
				var rc := CenterContainer.new()
				rc.add_child(UIFactory.make_tex_rect("res://assets/ui/music.svg", Vector2(86, 86), true, 4.0))
				rvb.add_child(rc)
				rvb.add_child(UIFactory.make_label(_tp(it["en"], it["zh"]), 22, UIFactory.COL_INK))
				AudioMgr.speak_bilingual("Wow! You unlocked a new song!", "哇！你解鎖了一首新歌曲！")

			card.scale = Vector2(0.4, 0.4)
			card.pivot_offset = Vector2(130, 90)
			card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
	else:
		var all_done := GameState.next_locked_sticker().is_empty() and GameState.next_locked_music().is_empty()
		var msg := _t("all_prizes_done") if all_done else (_t("memory_hint") if is_memory else _fmt_num("keep_trying_prize", GameState.unlock_min))
		reward_holder.add_child(UIFactory.make_label(msg, 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
		if is_memory:
			AudioMgr.speak_bilingual("Yay! You matched all the cards!", "太棒了！全部配對成功！")
		else:
			AudioMgr.speak_bilingual("All done! You are a super helper!", "太棒了！你是最棒的小幫手！")

	var acts: Container
	if is_port:
		var acts_center := CenterContainer.new()
		vb.add_child(acts_center)
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 12)
		g.add_theme_constant_override("v_separation", 12)
		acts_center.add_child(g)
		acts = g
	else:
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 14)
		vb.add_child(hb)
		acts = hb

	var btn_h := 56 if is_ph_port else 62
	var b_again := UIFactory.make_pill_button(_t("btn_play_again"), UIFactory.COL_YELLOW, "", 20 if is_ph_port else 22, btn_h)
	b_again.custom_minimum_size = Vector2(180, btn_h)
	b_again.pressed.connect(func():
		AudioMgr.sfx_pick()
		if GameState.mode == "memory":
			show_screen("memory")
		else:
			_begin_session()
	)
	acts.add_child(b_again)

	var b_st := UIFactory.make_pill_button(_t("btn_stickers"), UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", 18 if is_ph_port else 20, btn_h)
	b_st.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("stickers"))
	acts.add_child(b_st)

	var b_so := UIFactory.make_pill_button(_t("btn_songs"), UIFactory.COL_CREAM, "res://assets/ui/music.svg", 18 if is_ph_port else 20, btn_h)
	b_so.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("music"))
	acts.add_child(b_so)

	var b_home := UIFactory.make_pill_button(_t("btn_home"), Color("#f5ebdd"), "res://assets/ui/home.svg", 18 if is_ph_port else 20, btn_h)
	b_home.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("title"))
	acts.add_child(b_home)

# ==============================================================================
# 6. SETTINGS SCREEN + 1-2-3 PARENT GATE
# ==============================================================================
func _build_settings_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 12)
	_screen_host.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)
	var b_back := UIFactory.make_icon_circle_button("", "", UIFactory.COL_CREAM, 58)
	UIFactory.set_button_felt_icon(b_back, "back", 26)
	b_back.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("title"))
	hdr.add_child(b_back)
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(UIFactory.make_label(_t("settings_title"), 24 if _is_phone_port() else 30, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	mid.add_child(UIFactory.make_label(_t("settings_sub"), 14 if _is_phone_port() else 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	hdr.add_child(mid)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(58, 58)
	hdr.add_child(sp)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	vb.add_child(scroll)

	var list_vb := VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 14)
	scroll.add_child(list_vb)

	list_vb.add_child(_make_setting_block(_t("set_lang"), [
		[GameData.fmt_zh("中文", GameState.zh_script), GameState.lang == "zh", func(): GameState.set_lang("zh")],
		["English", GameState.lang == "en", func(): GameState.set_lang("en")],
		[GameData.fmt_zh("中英雙語", GameState.zh_script), GameState.lang == "both", func(): GameState.set_lang("both")],
	]))

	list_vb.add_child(_make_setting_block(_t("set_zh_script"), [
		["繁體中文", GameState.zh_script == "trad", func(): GameState.set_zh_script("trad")],
		["简体中文", GameState.zh_script == "simp", func(): GameState.set_zh_script("simp")],
		[GameData.fmt_zh("國語/普通話", GameState.zh_script), GameState.zh_dialect == "mandarin", func(): GameState.set_zh_dialect("mandarin")],
		[GameData.fmt_zh("廣東話", GameState.zh_script), GameState.zh_dialect == "cantonese", func(): GameState.set_zh_dialect("cantonese")],
	]))

	var len_opts: Array = []
	for q in GameState.VALID_LENGTHS:
		var cq: int = q
		len_opts.append([_fmt_num("questions_fmt", cq), GameState.play_questions == cq, func(): GameState.set_play_questions(cq); show_screen("settings", false)])
	list_vb.add_child(_make_setting_block(_t("set_length"), len_opts))

	var u_opts: Array = []
	var allowed: Array = GameState.UNLOCK_BY_LENGTH.get(GameState.play_questions, [8])
	for u in allowed:
		var cu: int = u
		u_opts.append([_fmt_num("correct_fmt", cu), GameState.unlock_min == cu, func(): GameState.set_unlock_min(cu); show_screen("settings", false)])
	list_vb.add_child(_make_setting_block(_t("set_unlock"), u_opts))

	list_vb.add_child(_make_setting_block(_t("set_labels"), [
		[_t("hide_words"), not GameState.show_choice_labels, func(): GameState.set_show_choice_labels(false); show_screen("settings", false)],
		[_t("show_words"), GameState.show_choice_labels, func(): GameState.set_show_choice_labels(true); show_screen("settings", false)],
	]))

	list_vb.add_child(_make_setting_block(_t("set_speak_style"), [
		[_t("speak_sentence"), GameState.speak_style == "sentence", func(): GameState.set_speak_style("sentence"); show_screen("settings", false)],
		[_t("speak_word"), GameState.speak_style == "word", func(): GameState.set_speak_style("word"); show_screen("settings", false)],
	]))

	list_vb.add_child(_make_setting_block(_t("set_parent_gate"), [
		[_t("gate_on"), GameState.parent_gate, func(): GameState.set_parent_gate(true); show_screen("settings", false)],
		[_t("gate_off"), not GameState.parent_gate, func(): GameState.set_parent_gate(false); show_screen("settings", false)],
	]))

	list_vb.add_child(_make_setting_block(_t("set_reset"), [
		[_t("reset_stickers"), false, func(): _open_parent_gate(func(): GameState.reset_stickers(); show_screen("settings", false))],
		[_t("reset_songs"), false, func(): _open_parent_gate(func(): GameState.reset_music(); show_screen("settings", false))],
	]))

func _make_setting_block(title: String, options: Array) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 22, 2, Color("#dec4a6"), 4, 18, 14, 4))
	UIFactory.add_stitch_to_panel(p, UIFactory.COL_CREAM, 22)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	p.add_child(vb)

	vb.add_child(UIFactory.make_label(title, 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 10)
	vb.add_child(flow)

	for opt in options:
		var is_act: bool = opt[1]
		var cb: Callable = opt[2]
		var btn := UIFactory.make_pill_button(opt[0], UIFactory.COL_YELLOW if is_act else Color("#fffaf2"), "", 18, 48)
		btn.pressed.connect(func(): AudioMgr.sfx_click(); cb.call())
		flow.add_child(btn)
	return p

func _clear_modal() -> void:
	for ch in _modal_layer.get_children():
		ch.queue_free()

func _close_modal() -> void:
	_active_playboard_kind = ""
	_clear_modal()
	_modal_layer.visible = false

func _open_parent_gate(on_pass: Callable) -> void:
	_clear_modal()
	_active_playboard_kind = ""
	_modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.68)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(minf(410.0, maxf(300.0, get_viewport_rect().size.x - 36.0)), 300)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 30, 3, UIFactory.COL_ORANGE, 8, 24, 22, 6))
	UIFactory.add_stitch_to_panel(card, UIFactory.COL_CREAM, 30)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	vb.add_child(UIFactory.make_label(_t("gate_kicker"), 17, UIFactory.COL_INK_SOFT))
	vb.add_child(UIFactory.make_label(_t("gate_title"), 24, UIFactory.COL_INK))

	var seq_row := HBoxContainer.new()
	seq_row.alignment = BoxContainer.ALIGNMENT_CENTER
	seq_row.add_theme_constant_override("separation", 8)
	vb.add_child(seq_row)
	for step_num in [1, 2, 3]:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#eaf4ff"), 14, 2, Color("#a3c4e6"), 3, 12, 3, 3))
		chip.add_child(UIFactory.make_label(str(step_num), 18, UIFactory.COL_INK))
		seq_row.add_child(chip)
		if step_num < 3:
			seq_row.add_child(UIFactory.make_felt_symbol_icon("arrow", 20, UIFactory.COL_INK_SOFT))

	var step_state := {"next": 1}
	var nums := [1, 2, 3]
	nums.shuffle()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	vb.add_child(row)

	for n in nums:
		var num_val: int = n
		var b := UIFactory.make_pill_button(str(num_val), UIFactory.COL_BLUE, "", 28, 72)
		b.custom_minimum_size = Vector2(88, 72)
		b.pressed.connect(func():
			if num_val == step_state["next"]:
				AudioMgr.sfx_pick()
				UIFactory.style_button(b, UIFactory.COL_GREEN, 36, UIFactory.COL_GREEN_DEEP, 28, 4, true)
				step_state["next"] += 1
				if step_state["next"] > 3:
					_close_modal()
					on_pass.call()
			else:
				AudioMgr.sfx_wrong()
				step_state["next"] = 1
				for sib in row.get_children():
					if sib is Button:
						UIFactory.style_button(sib, UIFactory.COL_BLUE, 36, Color(0, 0, 0, 0), 28, 5, true)
		)
		row.add_child(b)

	var cancel := UIFactory.make_pill_button(_t("gate_cancel"), Color("#f5ebdd"), "", 18, 48)
	cancel.pressed.connect(func(): AudioMgr.sfx_click(); _close_modal())
	var cc := CenterContainer.new()
	cc.add_child(cancel)
	vb.add_child(cc)
