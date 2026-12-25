extends Control

# Chacha's Happy Buddy v3.0 — True Wool-Felt Toy Game (Zero Webpage DNA!)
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
var _play_tray_row: HBoxContainer
var _play_find_stage: Control
var _play_garland: ToyWidgets.StarGarland
var _play_practice_lbl: Label
var _play_music_btn: Button
var _hint_tween: Tween
var _find_bob_tweens: Array = []

# Music party live refs
var _party_buddies: Array = []
var _party_player: ToyWidgets.FeltRecordPlayer
var _party_note_timer: float = 0.0

# Quiet book state
var _sticker_tab: String = "canvas" # "canvas" | "album"
var _sticker_book_idx: int = 0

const ROOM_SPOTS := {
	"home": [
		Vector2(0.22, 0.44), Vector2(0.41, 0.44), Vector2(0.59, 0.44), Vector2(0.78, 0.44),
		Vector2(0.24, 0.84), Vector2(0.42, 0.86), Vector2(0.58, 0.86), Vector2(0.76, 0.84),
	],
	"kitchen": [
		Vector2(0.57, 0.30), Vector2(0.70, 0.30), Vector2(0.83, 0.30), Vector2(0.29, 0.43),
		Vector2(0.18, 0.78), Vector2(0.39, 0.80), Vector2(0.61, 0.80), Vector2(0.82, 0.78),
	],
	"playground": [
		Vector2(0.22, 0.24), Vector2(0.42, 0.28), Vector2(0.62, 0.26), Vector2(0.82, 0.24),
		Vector2(0.18, 0.76), Vector2(0.40, 0.82), Vector2(0.64, 0.80), Vector2(0.84, 0.74),
	],
	"zoo": [
		Vector2(0.18, 0.34), Vector2(0.40, 0.28), Vector2(0.62, 0.28), Vector2(0.84, 0.34),
		Vector2(0.18, 0.78), Vector2(0.40, 0.82), Vector2(0.62, 0.82), Vector2(0.82, 0.80),
	],
	"closet": [
		Vector2(0.24, 0.36), Vector2(0.42, 0.36), Vector2(0.60, 0.36), Vector2(0.78, 0.36),
		Vector2(0.24, 0.84), Vector2(0.42, 0.86), Vector2(0.58, 0.86), Vector2(0.76, 0.84),
	],
	"street": [
		Vector2(0.22, 0.22), Vector2(0.42, 0.26), Vector2(0.62, 0.22), Vector2(0.82, 0.26),
		Vector2(0.18, 0.78), Vector2(0.40, 0.78), Vector2(0.62, 0.78), Vector2(0.84, 0.78),
	],
	"picnic": [
		Vector2(0.24, 0.62), Vector2(0.42, 0.60), Vector2(0.60, 0.60), Vector2(0.78, 0.62),
		Vector2(0.22, 0.84), Vector2(0.42, 0.86), Vector2(0.60, 0.86), Vector2(0.80, 0.84),
	],
	"weather": [
		Vector2(0.20, 0.24), Vector2(0.40, 0.20), Vector2(0.60, 0.20), Vector2(0.80, 0.24),
		Vector2(0.22, 0.74), Vector2(0.42, 0.80), Vector2(0.60, 0.80), Vector2(0.80, 0.74),
	],
	"classroom": [
		Vector2(0.28, 0.30), Vector2(0.44, 0.30), Vector2(0.60, 0.30), Vector2(0.74, 0.30),
		Vector2(0.20, 0.78), Vector2(0.40, 0.80), Vector2(0.62, 0.80), Vector2(0.82, 0.78),
	],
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
	"hat": "wear", "cap": "wear", "glasses": "wear", "scarf": "wear",
	"coat": "wear", "dress": "wear", "shirt": "wear", "shoes": "wear", "boots": "wear", "socks": "wear",
	"ball": "bounce", "toy": "bounce",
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
	GameState.lang_changed.connect(_refresh_current_screen)
	AudioMgr.music_state_changed.connect(_on_music_changed)
	show_screen("title", false)

func _build_root() -> void:
	_stage = FeltStage.new()
	add_child(_stage)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 16)
	outer.add_theme_constant_override("margin_right", 16)
	outer.add_theme_constant_override("margin_top", 12)
	outer.add_theme_constant_override("margin_bottom", 12)
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer)

	_screen_host = Control.new()
	_screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(_screen_host)

	_modal_layer = Control.new()
	_modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	add_child(_modal_layer)

	_stage.create_overlay_layers(self)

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

func _tp(en_s: String, zh_s: String) -> String:
	return GameData.t_pair(en_s, zh_s, GameState.lang, GameState.zh_script)

func _clear_host() -> void:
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
	if _current_screen != "play":
		show_screen(_current_screen, false)
	else:
		_update_play_prompt_text()

func _on_music_changed() -> void:
	if _current_screen == "title":
		show_screen("title", false)
	elif _current_screen == "music":
		_sync_music_party_visuals()
	elif _current_screen == "play" and is_instance_valid(_play_music_btn):
		var bg := UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM
		UIFactory.style_button(_play_music_btn, bg, 28, Color(0, 0, 0, 0), 22, 5, true)

func show_screen(screen_name: String, use_wipe: bool = true, zoom_from: Vector2 = Vector2(-1, -1)) -> void:
	var do_switch := func():
		_current_screen = screen_name
		_clear_host()
		_close_modal()
		_stage.set_night_mood(false)
		match screen_name:
			"title":
				_stage.set_scene("meadow")
				_build_village_hub()
			"play":
				if GameState.mode == "find":
					_stage.set_scene("room_" + GameState.scene_id)
				else:
					_stage.set_scene("playroom")
				_build_play_screen()
			"celebrate":
				_stage.set_scene("meadow")
				_build_celebrate_screen()
			"stickers":
				_stage.set_scene("meadow")
				_build_quiet_book_screen()
			"music":
				_stage.set_scene("playroom")
				_build_music_party_screen()
			"settings":
				_stage.set_scene("meadow")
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
	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.add_theme_constant_override("separation", 6)
	root_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(root_vb)

	# --- MINIMAL CORNER TOY BUTTONS ---
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(top_bar)

	# Cute hanging wooden streak charm on top-left
	var streak_pill := PanelContainer.new()
	streak_pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4d2"), 22, 2, UIFactory.COL_ORANGE, 4, 14, 6, 4))
	UIFactory.add_stitch_to_panel(streak_pill, Color("#fff4d2"), 22)
	var shb := HBoxContainer.new()
	shb.add_theme_constant_override("separation", 6)
	var s_ic := "res://assets/ui/fire.svg" if GameState.streak_days > 0 else "res://assets/ui/star.svg"
	shb.add_child(UIFactory.make_tex_rect(s_ic, Vector2(22, 22), true, 1.8))
	var s_txt := (_t("streak_fmt") % GameState.streak_days) if GameState.streak_days > 0 else _t("first_play_today")
	shb.add_child(UIFactory.make_label(s_txt, 16, UIFactory.COL_INK))
	streak_pill.add_child(shb)
	top_bar.add_child(streak_pill)

	# Center storybook title floating cleanly in the felt sky!
	var title_mid := CenterContainer.new()
	title_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_mid.add_child(UIFactory.make_label(_t("app_title"), 38, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	top_bar.add_child(title_mid)

	# Compact round utility buttons on top-right
	var btn_music := UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, 54)
	btn_music.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	top_bar.add_child(btn_music)

	var btn_lang := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 16, 54)
	btn_lang.custom_minimum_size = Vector2(78, 54)
	btn_lang.pressed.connect(func(): AudioMgr.sfx_click(); GameState.cycle_lang())
	top_bar.add_child(btn_lang)

	var btn_set := UIFactory.make_icon_circle_button("res://assets/ui/gear.svg", "G", UIFactory.COL_CREAM, 54)
	btn_set.pressed.connect(func():
		AudioMgr.sfx_click()
		if GameState.parent_gate:
			_open_parent_gate(func(): show_screen("settings"))
		else:
			show_screen("settings")
	)
	top_bar.add_child(btn_set)

	# --- 5 HANDCRAFTED WOOL-FELT VILLAGE LANDMARKS! ---
	var village_stage := Control.new()
	village_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	village_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	village_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(village_stage)

	var lm_row := HBoxContainer.new()
	lm_row.set_anchors_preset(Control.PRESET_TOP_WIDE)
	lm_row.offset_top = 8
	lm_row.offset_bottom = 268
	lm_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lm_row.add_theme_constant_override("separation", 18)
	lm_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(lm_row)

	# 1. Quiet Book (Stickers)
	var lm_stickers := ToyWidgets.VillageLandmark.new()
	lm_stickers.kind = "quietbook"
	lm_stickers.label_text = _t("btn_stickers")
	lm_stickers.badge_text = GameState.sticker_progress()
	lm_stickers.custom_minimum_size = Vector2(158, 198)
	lm_stickers.size_flags_vertical = Control.SIZE_SHRINK_END
	lm_stickers.activated.connect(func(pt: Vector2):
		AudioMgr.sfx_pick()
		show_screen("stickers", true, pt)
	)
	lm_row.add_child(lm_stickers)

	# 2. Daily Play Cottage
	var lm_daily := ToyWidgets.VillageLandmark.new()
	lm_daily.kind = "cottage"
	lm_daily.label_text = _t("mode_daily")
	lm_daily.custom_minimum_size = Vector2(196, 232)
	lm_daily.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lm_daily.activated.connect(func(pt: Vector2):
		AudioMgr.sfx_pick()
		GameState.mode = "play"
		_open_toy_playboard("topic", pt)
	)
	lm_row.add_child(lm_daily)

	# 3. Practice Rainbow Balloon (floats slightly higher!)
	var lm_prac := ToyWidgets.VillageLandmark.new()
	lm_prac.kind = "balloon"
	lm_prac.label_text = _t("mode_practice")
	lm_prac.custom_minimum_size = Vector2(186, 232)
	lm_prac.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	lm_prac.activated.connect(func(pt: Vector2):
		AudioMgr.sfx_pick()
		GameState.mode = "practice"
		_open_toy_playboard("topic", pt)
	)
	lm_row.add_child(lm_prac)

	# 4. Find-It Adventure Treehouse
	var lm_find := ToyWidgets.VillageLandmark.new()
	lm_find.kind = "treehouse"
	lm_find.label_text = _t("mode_find")
	lm_find.custom_minimum_size = Vector2(196, 232)
	lm_find.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lm_find.activated.connect(func(pt: Vector2):
		AudioMgr.sfx_pick()
		GameState.mode = "find"
		_open_toy_playboard("room", pt)
	)
	lm_row.add_child(lm_find)

	# 5. Music Party Spinning Record Player
	var lm_songs := ToyWidgets.VillageLandmark.new()
	lm_songs.kind = "jukebox"
	lm_songs.label_text = _t("btn_songs")
	lm_songs.badge_text = GameState.music_progress()
	lm_songs.custom_minimum_size = Vector2(158, 198)
	lm_songs.size_flags_vertical = Control.SIZE_SHRINK_END
	lm_songs.activated.connect(func(pt: Vector2):
		AudioMgr.sfx_pick()
		show_screen("music", true, pt)
	)
	lm_row.add_child(lm_songs)

	# --- ALL 7 LIVING WOOL-FELT BUDDIES SITTING RIGHT IN THE MEADOW GRASS! ---
	var hint_lbl := UIFactory.make_label(_t("village_hint"), 18, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	hint_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_lbl.offset_top = -224
	hint_lbl.offset_bottom = -194
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(hint_lbl)

	var buddy_row := HBoxContainer.new()
	buddy_row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	buddy_row.offset_top = -192
	buddy_row.offset_bottom = -2
	buddy_row.alignment = BoxContainer.ALIGNMENT_CENTER
	buddy_row.add_theme_constant_override("separation", 6)
	buddy_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(buddy_row)

	for a in GameData.ANIMALS:
		var is_active: bool = (a["id"] == GameState.animal_id)
		var slot := VBoxContainer.new()
		slot.alignment = BoxContainer.ALIGNMENT_END
		slot.add_theme_constant_override("separation", 0)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		buddy_row.add_child(slot)

		var sz := 162 if is_active else 124
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(sz, sz)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(holder)

		if is_active:
			var halo := Panel.new()
			halo.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
			halo.offset_left = -64
			halo.offset_right = 64
			halo.offset_top = -34
			halo.offset_bottom = 2
			halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			halo.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.88, 0.42, 0.55), 24, 2, Color("#f2b830"), 0, 0, 0, 0))
			holder.add_child(halo)

		var pup := FeltPuppets.FeltBuddy.new()
		pup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pup.setup(a["id"], "happy", true, true)
		var cap_a: Dictionary = a
		pup.tapped.connect(func():
			AudioMgr.sfx_pick()
			_stage.burst_stars(pup.global_position + pup.size * 0.5, 16, Color("#ffe066"))
			AudioMgr.speak_bilingual("Hi Chacha! I'm %s!" % cap_a["en"], "哈囉茶茶！我是%s！" % cap_a["zh"])
			if GameState.animal_id != cap_a["id"]:
				GameState.animal_id = cap_a["id"]
				GameState.save_all()
				show_screen("title", false)
		)
		holder.add_child(pup)

		var nl := UIFactory.make_label(_tp(a["en"], a["zh"]), 16 if is_active else 14, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(nl)

# ==============================================================================
# QUICK FLOATING VISUAL TOY PLAYBOARD (Replaces 3 separate webpage menus!)
# ==============================================================================
func _open_toy_playboard(kind: String, launch_origin: Vector2) -> void:
	_clear_modal()
	_modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.54)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var board := PanelContainer.new()
	board.custom_minimum_size = Vector2(minf(880.0, get_viewport_rect().size.x - 40.0), minf(620.0, get_viewport_rect().size.y - 50.0))
	board.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fcf4e6"), 34, 4, Color("#cf9e6e"), 10, 22, 18, 8))
	UIFactory.add_stitch_to_panel(board, Color("#fcf4e6"), 34)
	center.add_child(board)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	board.add_child(vb)

	# Header: Close + Title + ★/★★/★★★ Difficulty Selector right on the SAME board!
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)

	var close_b := UIFactory.make_icon_circle_button("", "×", Color("#f5e8d6"), 52)
	close_b.pressed.connect(func(): AudioMgr.sfx_click(); _close_modal())
	hdr.add_child(close_b)

	var h_title := _t("where_look") if kind == "room" else _t("pick_topic")
	var tl := UIFactory.make_label(h_title, 26, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tl)

	# 3 Chunky Star Difficulty Pills (★ / ★★ / ★★★)
	var lvl_box := HBoxContainer.new()
	lvl_box.add_theme_constant_override("separation", 8)
	hdr.add_child(lvl_box)

	var lvl_defs := [
		[1, "★ " + _t("lvl1_name"), Color("#bdf0c6")],
		[2, "★★ " + _t("lvl2_name"), Color("#fce18f")],
		[3, "★★★ " + _t("lvl3_name"), Color("#fcc4d5")],
	]
	for ld in lvl_defs:
		var lv_num: int = ld[0]
		var is_sel: bool = (GameState.level == lv_num)
		var lb := UIFactory.make_pill_button(ld[1], ld[2] if is_sel else Color("#f2e8da"), "", 16, 48)
		if is_sel:
			UIFactory.style_button(lb, ld[2], 24, UIFactory.COL_ORANGE, 16, 5, true)
		lb.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.level = lv_num
			_open_toy_playboard(kind, launch_origin)
		)
		lvl_box.add_child(lb)

	# Scrollable visual felt patch grid (15 Topics OR 9 Rooms)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var gcenter := CenterContainer.new()
	gcenter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(gcenter)

	var grid := GridContainer.new()
	grid.columns = 3 if kind == "room" else 5
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	gcenter.add_child(grid)

	if kind == "room":
		for s in GameData.FIND_SCENES:
			var card := _make_playboard_tile(s["icon"], _tp(s["en"], s["zh"]), s["color"], Vector2(236, 134))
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
			var card := _make_playboard_tile(c["icon"], _tp(c["en"], c["zh"]), c["color"], Vector2(150, 126))
			var cid: String = c["id"]
			card.pressed.connect(func():
				AudioMgr.sfx_pick()
				GameState.category_id = cid
				_close_modal()
				_begin_session(launch_origin)
			)
			grid.add_child(card)

	# Pop-in bounce
	board.scale = Vector2(0.86, 0.86)
	board.pivot_offset = board.custom_minimum_size * 0.5
	create_tween().tween_property(board, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _make_playboard_tile(icon_path: String, text_str: String, bg: Color, sz: Vector2) -> Button:
	var b := Button.new()
	b.custom_minimum_size = sz
	UIFactory.style_button(b, bg, 24, Color(0, 0, 0, 0), 17, 6, true)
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
	ic.add_child(UIFactory.make_tex_rect(icon_path, Vector2(58, 58), true, 3.4))
	cv.add_child(ic)
	var nl := UIFactory.make_label(text_str, 16, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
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
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(vb)

	# --- MINIMAL TOP BAR + HANGING STAR GARLAND ---
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 10)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hud)

	var btn_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 56)
	btn_home.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.stop_speech()
		show_screen("title")
	)
	hud.add_child(btn_home)

	if GameState.mode in ["play", "find"]:
		_play_garland = ToyWidgets.StarGarland.new()
		_play_garland.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_garland.custom_minimum_size = Vector2(0, 56)
		_play_garland.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(_play_garland)
		_play_garland.set_results(GameState.results)
	else:
		# Practice mode: cute Star Jar counter + compact toy switchers!
		var prac_hb := HBoxContainer.new()
		prac_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prac_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		prac_hb.add_theme_constant_override("separation", 10)
		hud.add_child(prac_hb)

		var star_jar := PanelContainer.new()
		star_jar.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4cf"), 20, 2, UIFactory.COL_ORANGE, 3, 14, 5, 3))
		var sj_hb := HBoxContainer.new()
		sj_hb.add_theme_constant_override("separation", 6)
		sj_hb.add_child(UIFactory.make_tex_rect("res://assets/ui/star.svg", Vector2(22, 22), true, 1.8))
		_play_practice_lbl = UIFactory.make_label("0", 19, UIFactory.COL_INK)
		sj_hb.add_child(_play_practice_lbl)
		star_jar.add_child(sj_hb)
		prac_hb.add_child(star_jar)

		var b_top := UIFactory.make_pill_button(_t("prac_topic") + " / ★", UIFactory.COL_CREAM, "", 16, 44)
		b_top.pressed.connect(func():
			AudioMgr.sfx_click()
			AudioMgr.stop_speech()
			_open_toy_playboard("topic", Vector2(-1, -1))
		)
		prac_hb.add_child(b_top)

	var btn_lang_sm := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 15, 52)
	btn_lang_sm.custom_minimum_size = Vector2(72, 52)
	btn_lang_sm.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
		btn_lang_sm.text = GameState.lang_badge_text()
	)
	hud.add_child(btn_lang_sm)

	_play_music_btn = UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, 56)
	_play_music_btn.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	hud.add_child(_play_music_btn)

	# --- LIVE DIORAMA STAGE ---
	if GameState.mode == "find":
		_play_find_stage = Control.new()
		_play_find_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_play_find_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_find_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(_play_find_stage)

		_play_buddy = FeltPuppets.FeltBuddy.new()
		_play_buddy.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_play_buddy.offset_left = 4
		_play_buddy.offset_top = 4
		_play_buddy.offset_right = 118
		_play_buddy.offset_bottom = 118
		_play_buddy.setup(GameState.animal_id, "happy", true, true)
		_play_buddy.tapped.connect(_on_tap_play_buddy)
		_play_find_stage.add_child(_play_buddy)

		var bub_center := CenterContainer.new()
		bub_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(bub_center)
		_play_bubble = ToyWidgets.FeltSpeechBubble.new()
		_play_bubble.speaker_tapped.connect(_speak_current_prompt)
		bub_center.add_child(_play_bubble)

		call_deferred("_build_find_round")
	else:
		# PLAY / PRACTICE: Big Plush Buddy + Cloud Speech Bubble right beside Buddy + Carved Wooden Toy Tray below!
		var mid_stage := HBoxContainer.new()
		mid_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		mid_stage.alignment = BoxContainer.ALIGNMENT_CENTER
		mid_stage.add_theme_constant_override("separation", 22)
		mid_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(mid_stage)

		var buddy_holder := CenterContainer.new()
		buddy_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid_stage.add_child(buddy_holder)

		_play_buddy = FeltPuppets.FeltBuddy.new()
		_play_buddy.custom_minimum_size = Vector2(246, 240)
		_play_buddy.setup(GameState.animal_id, "happy", true, true)
		_play_buddy.tapped.connect(_on_tap_play_buddy)
		buddy_holder.add_child(_play_buddy)

		# Right side of Buddy: Floating Cloud Speech Bubble + Optional Math/Clock/Pattern Easel!
		var right_col := VBoxContainer.new()
		right_col.alignment = BoxContainer.ALIGNMENT_CENTER
		right_col.add_theme_constant_override("separation", 12)
		right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid_stage.add_child(right_col)

		_play_bubble = ToyWidgets.FeltSpeechBubble.new()
		_play_bubble.show_left_tail = true
		_play_bubble.speaker_tapped.connect(_speak_current_prompt)
		right_col.add_child(_play_bubble)

		_play_visual_holder = CenterContainer.new()
		_play_visual_holder.visible = false
		_play_visual_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		right_col.add_child(_play_visual_holder)

		# Bottom: Carved Honey-Wood Tabletop Play Tray holding free-standing Draggable Felt Toys!
		var tray_wrap := Control.new()
		tray_wrap.custom_minimum_size = Vector2(0, 215)
		tray_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tray_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tray_wrap)

		var wood_tray := ToyWidgets.WoodenToyTray.new()
		wood_tray.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		wood_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tray_wrap.add_child(wood_tray)

		_play_tray_row = HBoxContainer.new()
		_play_tray_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_play_tray_row.offset_left = 48
		_play_tray_row.offset_right = -48
		_play_tray_row.offset_top = 4
		_play_tray_row.offset_bottom = -16
		_play_tray_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_play_tray_row.add_theme_constant_override("separation", 36)
		_play_tray_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tray_wrap.add_child(_play_tray_row)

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
	var art_sz := 142 if n_opts == 2 else (126 if n_opts == 3 else 112)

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
		toy.custom_minimum_size = Vector2(toy_w, 178)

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
		var ptw := create_tween()
		ptw.tween_interval(float(idx) * 0.08)
		ptw.tween_property(toy, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var cap_toy: Control = toy
		ptw.tween_callback(func():
			if is_instance_valid(cap_toy):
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
		return ("%dx COMBO! ★" % combo) if is_en else ("%d 連勝！★" % combo)
	var zh_list := ["好棒！★", "答對了！★", "太厲害了！★", "真聰明！★"]
	var en_list := ["YAY! ★", "GREAT! ★", "AWESOME! ★", "SUPER! ★"]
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
				create_tween().tween_property(ctrl, "modulate:a", 0.30, 0.22)

	var item := GameData.get_item(correct_id)
	var reaction: String = ITEM_REACTION.get(correct_id, "play")
	var buddy_pos := (_play_buddy.global_position + _play_buddy.size * 0.5) if is_instance_valid(_play_buddy) else (get_viewport_rect().size * 0.5)

	# Instant golden shockwave + sparkle burst right at the tapped answer!
	_stage.burst_shockwave(origin_pos, Color("#ffd84d"), 125.0, 5.5)
	_stage.burst_stars(origin_pos, 16, Color("#ffe066"))
	AudioMgr.sfx_pick()
	AudioMgr.sfx_sparkle()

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
			elif _combo_streak >= 2 and not (reaction in ["sleep", "hug"]):
				_play_buddy.play_combo_hop()
			else:
				_play_buddy.play_celebrate_dance(reaction)
		if GameState.mode != "find":
			_set_buddy_feeling("sleepy" if reaction == "sleep" else ("love" if reaction == "hug" else "happy"))

		_stage.burst_reaction(buddy_pos, reaction, maxi(1, _combo_streak))
		var sticker_fill := Color("#ffd6ec") if _combo_streak >= 2 else Color("#ffe675")
		var sticker_rim := Color("#e86399") if _combo_streak >= 2 else Color("#e08b28")
		_stage.show_floating_badge(buddy_pos + Vector2(0, -108.0), _pick_praise_sticker(_combo_streak), sticker_fill, sticker_rim, true)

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
					var jtw := create_tween()
					jtw.tween_property(jar_panel, "scale", Vector2(1.24, 1.24), 0.12).set_trans(Tween.TRANS_BACK)
					jtw.tween_property(jar_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_ELASTIC)

		var t := get_tree().create_timer(1.55)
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

	if was_dragged and origin_pos.distance_to(buddy_pos) < 160.0:
		on_land.call()
	else:
		_stage.fly_item_to_target(item, origin_pos, buddy_pos, on_land)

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
			create_tween().tween_property(node, "modulate", Color(0.88, 0.85, 0.82, 0.72), 0.24)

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
			_hint_tween = create_tween().set_loops()
			_hint_tween.tween_property(right_node, "scale", Vector2(1.13, 1.13), 0.38).set_trans(Tween.TRANS_SINE)
			_hint_tween.tween_property(right_node, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_SINE)

func _play_prop_reaction(node: Control, item_id: String) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size * 0.5
	var tw := create_tween()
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

	var spots: Array = ROOM_SPOTS.get(GameState.scene_id, ROOM_SPOTS["home"])
	var stage_sz := _play_find_stage.size
	if stage_sz.x < 100.0:
		stage_sz = Vector2(get_viewport_rect().size.x - 32.0, get_viewport_rect().size.y - 190.0)

	var n_props := _find_active_props.size()
	var prop_px := 134 if n_props <= 4 else (118 if n_props <= 6 else 104)
	var chosen_indices := [0, 3, 5, 6] if n_props == 4 else ([0, 1, 3, 4, 6, 7] if n_props == 6 else [0, 1, 2, 3, 4, 5, 6, 7])

	for i in range(n_props):
		var pid: String = _find_active_props[i]
		var pit := GameData.get_item(pid)
		var norm_pt: Vector2 = spots[chosen_indices[i % chosen_indices.size()]]
		var pos := Vector2(norm_pt.x * stage_sz.x - prop_px * 0.5, norm_pt.y * stage_sz.y - prop_px * 0.5)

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
		btn.mouse_entered.connect(func():
			if _locked:
				return
			cap_spot.highlight = true
			AudioMgr.sfx_hover()
			var cpos := cap_btn.global_position + cap_btn.size * 0.5
			if is_instance_valid(_play_buddy):
				_play_buddy.look_toward(cpos)
			_stage.emit_drag_sparkle(cpos + Vector2(0, -14.0), Color("#ffe066"))
			var htw := create_tween()
			htw.tween_property(cap_btn, "scale", Vector2(1.14, 1.14), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
		btn.mouse_exited.connect(func():
			if not cap_spot.hint_mode:
				cap_spot.highlight = false
			if not _locked:
				create_tween().tween_property(cap_btn, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_SINE)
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
		var pop := create_tween()
		pop.tween_interval(float(i) * 0.06)
		pop.tween_property(btn, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		var base_y := btn.position.y
		var bob := create_tween().set_loops()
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
		_stage.burst_stars(_play_buddy.global_position + _play_buddy.size * 0.5, 14, Color("#ffe066"))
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
# 3. 7-BUDDY DANCE PARTY & SPINNING WOOL-FELT RECORD PLAYER (Replaces Song List!)
# ==============================================================================
func _build_music_party_screen() -> void:
	_party_buddies.clear()
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(vb)

	# Minimal top header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)
	var b_back := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 58)
	b_back.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("title"))
	hdr.add_child(b_back)

	var mid_h := VBoxContainer.new()
	mid_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_h.add_child(UIFactory.make_label(_t("dance_party_title"), 30, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	mid_h.add_child(UIFactory.make_label(_t("dance_party_hint"), 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	hdr.add_child(mid_h)

	var prog := PanelContainer.new()
	prog.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_YELLOW, 20, 2, UIFactory.COL_ORANGE, 3, 14, 6, 3))
	prog.add_child(UIFactory.make_label(GameState.music_progress(), 18, UIFactory.COL_INK))
	hdr.add_child(prog)

	# --- 7 WOOL-FELT BUDDIES DANCING TOGETHER ON THE PLAYROOM STAGE! ---
	var stage_hb := HBoxContainer.new()
	stage_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	stage_hb.add_theme_constant_override("separation", 4)
	stage_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(stage_hb)

	for a in GameData.ANIMALS:
		var pup := FeltPuppets.FeltBuddy.new()
		pup.custom_minimum_size = Vector2(130, 148)
		pup.size_flags_vertical = Control.SIZE_SHRINK_END
		pup.setup(a["id"], "happy", true, true)
		pup.set_dance_mode(AudioMgr.music_on)
		pup.tapped.connect(func():
			AudioMgr.sfx_star()
			_stage.burst_stars(pup.global_position + pup.size * 0.5, 14, Color("#ffe066"))
		)
		stage_hb.add_child(pup)
		_party_buddies.append(pup)

	# --- CENTER SPINNING RECORD PLAYER ---
	var rec_center := CenterContainer.new()
	vb.add_child(rec_center)

	_party_player = ToyWidgets.FeltRecordPlayer.new()
	_party_player.custom_minimum_size = Vector2(360, 210)
	_party_player.toggle_play_pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.toggle_music()
	)
	rec_center.add_child(_party_player)

	# --- BOTTOM HORIZONTAL CRATE OF COLORFUL YARN VINYL DISCS! ---
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 166)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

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
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 10)
	_screen_host.add_child(vb)

	# Top bar: Home + Mode Tabs (Free-Stick Canvas | 3-Book Flip Album) + Progress
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)

	var b_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 58)
	b_home.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("title"))
	hdr.add_child(b_home)

	var tabs := HBoxContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 12)
	hdr.add_child(tabs)

	var t_canvas := UIFactory.make_pill_button(_t("quiet_book_play"), UIFactory.COL_YELLOW if _sticker_tab == "canvas" else UIFactory.COL_CREAM, "res://assets/ui/sparkles.svg", 19, 52)
	t_canvas.pressed.connect(func(): AudioMgr.sfx_click(); _sticker_tab = "canvas"; show_screen("stickers", false))
	tabs.add_child(t_canvas)

	var t_album := UIFactory.make_pill_button(_t("quiet_book_album"), UIFactory.COL_YELLOW if _sticker_tab == "album" else UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", 19, 52)
	t_album.pressed.connect(func(): AudioMgr.sfx_click(); _sticker_tab = "album"; show_screen("stickers", false))
	tabs.add_child(t_album)

	var prog := PanelContainer.new()
	prog.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_YELLOW, 20, 2, UIFactory.COL_ORANGE, 3, 14, 6, 3))
	prog.add_child(UIFactory.make_label(GameState.sticker_progress(), 18, UIFactory.COL_INK))
	hdr.add_child(prog)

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

	# Soft framed stitched quiet-book border around canvas
	var frame := Panel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 1, 1, 0.08), 28, 4, Color("#fff3dd"), 0, 0, 0, 0))
	canvas.add_child(frame)

	if GameState.placed_stickers.is_empty():
		var tip := UIFactory.make_label(_t("canvas_empty"), 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
		tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		tip.offset_left = -300
		tip.offset_right = 300
		tip.offset_top = -30
		tip.offset_bottom = 30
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
	tray.custom_minimum_size = Vector2(0, 128)
	tray.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.97, 0.91, 0.92), 26, 3, Color("#d8b690"), 5, 14, 10, 5))
	UIFactory.add_stitch_to_panel(tray, Color("#fcf4e6"), 26)
	parent_vb.add_child(tray)

	var scroll := ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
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
		var empty_lbl := UIFactory.make_label(_t("sticker_hint"), 19, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_lbl.custom_minimum_size = Vector2(880, 88)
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
		csz = Vector2(960.0, 500.0)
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
		ps.size = Vector2(146, 114)
		ps.position = Vector2(float(entry["x"]) * csz.x - 73.0, float(entry["y"]) * csz.y - 57.0)
		ps.tapped_sticker.connect(func(sdef: Dictionary, gpos: Vector2):
			AudioMgr.sfx_star()
			_stage.burst_stars(gpos, 14, Color("#ffe066"))
			AudioMgr.speak_bilingual(sdef["en"] + "!", sdef["zh"] + "！")
		)
		canvas.add_child(ps)

class PlacedStickerNode extends Control:
	signal tapped_sticker(sdef: Dictionary, gpos: Vector2)
	var sticker_def: Dictionary = {}
	var placed_idx: int = 0
	var canvas_ref: Control
	var _dragging: bool = false
	var _pressed: bool = false
	var _press_pos := Vector2.ZERO
	var _start_pos := Vector2.ZERO

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var card := PanelContainer.new()
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fffaf2"), 18, 3, Color("#fff0d4"), 5, 6, 6, 4))
		add_child(card)
		card.add_child(UIFactory.make_tex_rect(sticker_def.get("src", ""), Vector2(126, 94)))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pressed = true
				_dragging = false
				_press_pos = event.global_position
				_start_pos = position
				z_index = 20
			else:
				if not _pressed:
					return
				_pressed = false
				z_index = 0
				if _dragging and is_instance_valid(canvas_ref):
					var csz := canvas_ref.size
					GameState.update_placed_sticker(placed_idx, (position.x + size.x * 0.5) / maxf(1.0, csz.x), (position.y + size.y * 0.5) / maxf(1.0, csz.y))
				else:
					pivot_offset = size * 0.5
					var tw := create_tween()
					tw.tween_property(self, "scale", Vector2(1.16, 0.90), 0.08)
					tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC)
					tapped_sticker.emit(sticker_def, global_position + size * 0.5)
		elif event is InputEventMouseMotion and _pressed:
			if _press_pos.distance_to(event.global_position) > 10.0:
				_dragging = true
			if _dragging:
				position = _start_pos + (event.global_position - _press_pos)

func _build_sticker_flip_album(parent_vb: VBoxContainer) -> void:
	# 3-Book Page Flip Tabs (No endless scroll!)
	var book_bar := HBoxContainer.new()
	book_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	book_bar.add_theme_constant_override("separation", 12)
	parent_vb.add_child(book_bar)

	for i in range(GameData.STICKER_BOOKS.size()):
		var bk: Dictionary = GameData.STICKER_BOOKS[i]
		var is_sel := (i == _sticker_book_idx)
		var bt := UIFactory.make_pill_button(_tp(bk["en"], bk["zh"]), UIFactory.COL_PINK if is_sel else UIFactory.COL_CREAM, "", 17, 46)
		var ci: int = i
		bt.pressed.connect(func(): AudioMgr.sfx_click(); _sticker_book_idx = ci; show_screen("stickers", false))
		book_bar.add_child(bt)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent_vb.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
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

	vb.add_child(UIFactory.make_tex_rect(st["src"], Vector2(520, 340)))
	vb.add_child(UIFactory.make_label(_tp(st["en"], st["zh"]), 28, UIFactory.COL_INK))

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
	buddy.setup(GameState.animal_id, "happy", true, true)
	b_center.add_child(buddy)
	buddy.play_celebrate_dance("play")

	vb.add_child(UIFactory.make_label(_t("all_done"), 38, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))

	var rights := 0
	for r in GameState.results:
		if r == "right":
			rights += 1
	vb.add_child(UIFactory.make_label("%d / %d" % [rights, GameState.play_questions], 30, Color("#2f8f54"), HORIZONTAL_ALIGNMENT_CENTER, false, true))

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
			create_tween().tween_property(card, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
	else:
		var msg := _t("all_prizes_done") if (GameState.next_locked_sticker().is_empty() and GameState.next_locked_music().is_empty()) else (_t("keep_trying_prize") % GameState.unlock_min)
		reward_holder.add_child(UIFactory.make_label(msg, 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
		AudioMgr.speak_bilingual("All done! You are a super helper!", "太棒了！你是最棒的小幫手！")

	var acts := HBoxContainer.new()
	acts.alignment = BoxContainer.ALIGNMENT_CENTER
	acts.add_theme_constant_override("separation", 14)
	vb.add_child(acts)

	var b_again := UIFactory.make_pill_button(_t("btn_play_again"), UIFactory.COL_YELLOW, "", 22, 62)
	b_again.custom_minimum_size = Vector2(180, 62)
	b_again.pressed.connect(func(): AudioMgr.sfx_pick(); _begin_session())
	acts.add_child(b_again)

	var b_st := UIFactory.make_pill_button(_t("btn_stickers"), UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", 20, 62)
	b_st.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("stickers"))
	acts.add_child(b_st)

	var b_so := UIFactory.make_pill_button(_t("btn_songs"), UIFactory.COL_CREAM, "res://assets/ui/music.svg", 20, 62)
	b_so.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("music"))
	acts.add_child(b_so)

	var b_home := UIFactory.make_pill_button(_t("btn_home"), Color("#f5ebdd"), "res://assets/ui/home.svg", 20, 62)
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
	var b_back := UIFactory.make_icon_circle_button("", "←", UIFactory.COL_CREAM, 58)
	b_back.pressed.connect(func(): AudioMgr.sfx_click(); show_screen("title"))
	hdr.add_child(b_back)
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(UIFactory.make_label(_t("settings_title"), 30, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	mid.add_child(UIFactory.make_label(_t("settings_sub"), 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	hdr.add_child(mid)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(58, 58)
	hdr.add_child(sp)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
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
		len_opts.append([_t("questions_fmt") % cq, GameState.play_questions == cq, func(): GameState.set_play_questions(cq); show_screen("settings", false)])
	list_vb.add_child(_make_setting_block(_t("set_length"), len_opts))

	var u_opts: Array = []
	var allowed: Array = GameState.UNLOCK_BY_LENGTH.get(GameState.play_questions, [8])
	for u in allowed:
		var cu: int = u
		u_opts.append([_t("correct_fmt") % cu, GameState.unlock_min == cu, func(): GameState.set_unlock_min(cu); show_screen("settings", false)])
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
	_clear_modal()
	_modal_layer.visible = false

func _open_parent_gate(on_pass: Callable) -> void:
	_clear_modal()
	_modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.68)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(410, 300)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 30, 3, UIFactory.COL_ORANGE, 8, 24, 22, 6))
	UIFactory.add_stitch_to_panel(card, UIFactory.COL_CREAM, 30)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	vb.add_child(UIFactory.make_label(_t("gate_kicker"), 17, UIFactory.COL_INK_SOFT))
	vb.add_child(UIFactory.make_label(_t("gate_title"), 24, UIFactory.COL_INK))
	vb.add_child(UIFactory.make_label("1  ->  2  ->  3", 20, UIFactory.COL_INK_SOFT))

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
