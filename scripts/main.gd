extends Control

# Main controller for Chacha's Happy Buddy — Wool-Felt Toy World (Godot 4.8)
# Living 2D wool-felt dioramas, animated plush buddies, parabolic item flight,
# spatial Find-It treasure hunts, tap-to-open felt gift box, and stitched toy UI!

var _stage: FeltStage
var _screen_host: Control
var _modal_layer: Control

var _current_screen: String = "title"
var _locked: bool = false
var _misses: int = 0
var _question_missed: bool = false
var _recent_round_ids: Array = []
var _find_used_targets: Array = []
var _find_active_props: Array = []
var _current_round: Dictionary = {}

# Live Play screen references
var _play_buddy: FeltPuppets.FeltBuddy
var _play_feeling_chip: PanelContainer
var _play_feeling_lbl: Label
var _play_prompt_lbl: Label
var _play_visual_holder: CenterContainer
var _play_choices_grid: GridContainer
var _play_find_stage: Control
var _play_score_bar: HBoxContainer
var _play_score_lbl: Label
var _play_practice_lbl: Label
var _play_music_btn: Button
var _hint_tween: Tween
var _find_bob_tweens: Array = []

# Hand-tuned spatial anchor positions (normalized x, y inside Find stage) matching each room's shelves, rug, counter, sky & meadow!
const ROOM_SPOTS := {
	"home": [
		Vector2(0.22, 0.44), Vector2(0.41, 0.44), Vector2(0.59, 0.44), Vector2(0.78, 0.44), # Sitting snugly on the wooden shelf!
		Vector2(0.24, 0.84), Vector2(0.42, 0.86), Vector2(0.58, 0.86), Vector2(0.76, 0.84), # Sitting snugly on the braided wool rug!
	],
	"kitchen": [
		Vector2(0.57, 0.30), Vector2(0.70, 0.30), Vector2(0.83, 0.30), Vector2(0.29, 0.43), # On the spice shelf & windowsill!
		Vector2(0.18, 0.78), Vector2(0.39, 0.80), Vector2(0.61, 0.80), Vector2(0.82, 0.78), # On the peach gingham kitchen counter!
	],
	"playground": [
		Vector2(0.22, 0.24), Vector2(0.42, 0.28), Vector2(0.62, 0.26), Vector2(0.82, 0.24), # Upper sky & clouds!
		Vector2(0.18, 0.76), Vector2(0.40, 0.82), Vector2(0.64, 0.80), Vector2(0.84, 0.74), # Rolling wool grass hills & felt path!
	],
	"zoo": [
		Vector2(0.18, 0.34), Vector2(0.40, 0.28), Vector2(0.62, 0.28), Vector2(0.84, 0.34), # Treetops & sunlit sky!
		Vector2(0.18, 0.78), Vector2(0.40, 0.82), Vector2(0.62, 0.82), Vector2(0.82, 0.80), # Meadow grass & blue felt pond!
	],
	"closet": [
		Vector2(0.24, 0.36), Vector2(0.42, 0.36), Vector2(0.60, 0.36), Vector2(0.78, 0.36), # Hanging along the rail!
		Vector2(0.24, 0.84), Vector2(0.42, 0.86), Vector2(0.58, 0.86), Vector2(0.76, 0.84), # On the cozy floor rug!
	],
	"street": [
		Vector2(0.22, 0.22), Vector2(0.42, 0.26), Vector2(0.62, 0.22), Vector2(0.82, 0.26), # High in the sky!
		Vector2(0.18, 0.78), Vector2(0.40, 0.78), Vector2(0.62, 0.78), Vector2(0.84, 0.78), # Driving along the felt road!
	],
	"picnic": [
		Vector2(0.24, 0.62), Vector2(0.42, 0.60), Vector2(0.60, 0.60), Vector2(0.78, 0.62), # Upper picnic quilt!
		Vector2(0.22, 0.84), Vector2(0.42, 0.86), Vector2(0.60, 0.86), Vector2(0.80, 0.84), # Lower picnic quilt!
	],
	"weather": [
		Vector2(0.20, 0.24), Vector2(0.40, 0.20), Vector2(0.60, 0.20), Vector2(0.80, 0.24), # Along the rainbow sky!
		Vector2(0.22, 0.74), Vector2(0.42, 0.80), Vector2(0.60, 0.80), Vector2(0.80, 0.74), # Below the rainbow!
	],
	"classroom": [
		Vector2(0.28, 0.30), Vector2(0.44, 0.30), Vector2(0.60, 0.30), Vector2(0.74, 0.30), # Along chalkboard!
		Vector2(0.20, 0.78), Vector2(0.40, 0.80), Vector2(0.62, 0.80), Vector2(0.82, 0.78), # On classroom desk!
	],
}

const ITEM_REACTION := {
	"apple": "eat", "banana": "eat", "carrot": "eat", "cookie": "eat", "fish": "eat",
	"bone": "eat", "bread": "eat", "ice-cream": "eat", "orange": "eat", "watermelon": "eat",
	"grape": "eat", "strawberry": "eat", "pear": "eat", "egg": "eat", "rice": "eat",
	"pizza": "eat", "cake": "eat",
	"milk": "drink", "water": "drink", "juice": "drink", "cup": "drink",
	"hug": "hug", "flower": "hug", "gift": "hug", "feel-love": "hug",
	"bed": "sleep", "moon": "sleep", "feel-sleepy": "sleep",
}

func _ready() -> void:
	randomize()
	_build_root()
	GameState.lang_changed.connect(_refresh_current_screen)
	AudioMgr.music_state_changed.connect(_on_music_changed)
	show_screen("title", false)

func _build_root() -> void:
	# 1. Living 2D Wool-Felt Diorama Stage behind all screens
	_stage = FeltStage.new()
	add_child(_stage)

	# 2. Responsive UI Margin Container
	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 18)
	outer.add_theme_constant_override("margin_right", 18)
	outer.add_theme_constant_override("margin_top", 14)
	outer.add_theme_constant_override("margin_bottom", 14)
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer)

	_screen_host = Control.new()
	_screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(_screen_host)

	# 3. Modal overlay (Sticker Viewer, Parent Gate)
	_modal_layer = Control.new()
	_modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	add_child(_modal_layer)

	# 4. Topmost FX layer (Parabolic flyers, tap ripples, star bursts, felt wipe transition!)
	_stage.create_overlay_layers(self)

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
	for ch in _screen_host.get_children():
		ch.queue_free()

func _refresh_current_screen() -> void:
	if _current_screen != "play":
		show_screen(_current_screen, false)
	else:
		_update_play_prompt_text()

func _on_music_changed() -> void:
	if _current_screen in ["title", "music"]:
		show_screen(_current_screen, false)
	elif _current_screen == "play" and is_instance_valid(_play_music_btn):
		var bg := UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM
		UIFactory.style_button(_play_music_btn, bg, 30, Color(0, 0, 0, 0), 24, 5, true)

func show_screen(screen_name: String, use_wipe: bool = true) -> void:
	var do_switch := func():
		_current_screen = screen_name
		_clear_host()
		_close_modal()
		_stage.set_night_mood(false)
		match screen_name:
			"title":
				_stage.set_scene("meadow")
				_build_title_screen()
			"pick":
				_stage.set_scene("meadow")
				_build_pick_screen()
			"category":
				_stage.set_scene("meadow")
				_build_category_screen()
			"scene":
				_stage.set_scene("meadow")
				_build_scene_screen()
			"level":
				_stage.set_scene("meadow")
				_build_level_screen()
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
				_build_stickers_screen()
			"music":
				_stage.set_scene("meadow")
				_build_music_screen()
			"settings":
				_stage.set_scene("meadow")
				_build_settings_screen()

	if use_wipe and is_inside_tree():
		_stage.play_wipe_transition(do_switch)
	else:
		do_switch.call()

func _make_page_header(title_text: String, sub_text: String, on_back: Callable, right_node: Control = null) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var back_btn := UIFactory.make_icon_circle_button("", "←", UIFactory.COL_CREAM, 62)
	back_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.stop_speech()
		on_back.call()
	)
	hb.add_child(back_btn)

	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_theme_constant_override("separation", 2)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.add_child(UIFactory.make_label(title_text, 32, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	if sub_text != "":
		mid.add_child(UIFactory.make_label(sub_text, 17, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	hb.add_child(mid)

	if right_node != null:
		hb.add_child(right_node)
	else:
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(62, 62)
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(spacer)
	return hb

# ==============================================================================
# 1. TITLE SCREEN — Living Wool-Felt Meadow + Standing Plush Buddy!
# ==============================================================================
func _build_title_screen() -> void:
	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vb.add_theme_constant_override("separation", 12)
	root_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(root_vb)

	# Top utility pills
	var top_bar := HBoxContainer.new()
	top_bar.alignment = BoxContainer.ALIGNMENT_END
	top_bar.add_theme_constant_override("separation", 10)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(top_bar)

	var m_text := _t("btn_music_on") if AudioMgr.music_on else _t("btn_music")
	var m_bg := UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM
	var btn_music := UIFactory.make_pill_button(m_text, m_bg, "res://assets/ui/music.svg", 18, 52)
	btn_music.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.toggle_music()
	)
	top_bar.add_child(btn_music)

	var btn_lang := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "res://assets/ui/globe.svg", 18, 52)
	btn_lang.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
	)
	top_bar.add_child(btn_lang)

	var btn_settings := UIFactory.make_pill_button(_t("btn_settings"), UIFactory.COL_CREAM, "res://assets/ui/gear.svg", 18, 52)
	btn_settings.pressed.connect(func():
		AudioMgr.sfx_click()
		if GameState.parent_gate:
			_open_parent_gate(func(): show_screen("settings"))
		else:
			show_screen("settings")
	)
	top_bar.add_child(btn_settings)

	# Hero: Storybook Title + Standing Wool-Felt Buddy right on the meadow!
	var hero := VBoxContainer.new()
	hero.alignment = BoxContainer.ALIGNMENT_CENTER
	hero.add_theme_constant_override("separation", 4)
	hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(hero)

	hero.add_child(UIFactory.make_label(_t("app_kicker"), 18, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, false, true))
	hero.add_child(UIFactory.make_label(_t("app_title"), 46, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))

	var cur_animal := GameData.get_animal(GameState.animal_id)
	var buddy_center := CenterContainer.new()
	buddy_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_child(buddy_center)

	var buddy := FeltPuppets.FeltBuddy.new()
	buddy.custom_minimum_size = Vector2(215, 210)
	buddy.setup(GameState.animal_id, "happy", true, true)
	buddy.tapped.connect(func():
		AudioMgr.sfx_pick()
		_stage.burst_stars(buddy.global_position + buddy.size * 0.5, 16, Color("#ffe066"))
		AudioMgr.speak_bilingual("Hi Chacha! I'm %s! Let's play!" % cur_animal["en"], "哈囉茶茶！我是%s！我們一起玩吧！" % cur_animal["zh"])
	)
	buddy_center.add_child(buddy)

	# Stitched streak badge
	var streak_pill := PanelContainer.new()
	streak_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	streak_pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff5d4"), 22, 2, UIFactory.COL_ORANGE, 4, 18, 7, 4))
	UIFactory.add_stitch_to_panel(streak_pill, Color("#fff5d4"), 22)
	var streak_hb := HBoxContainer.new()
	streak_hb.add_theme_constant_override("separation", 8)
	var s_icon := "res://assets/ui/fire.svg" if GameState.streak_days > 0 else "res://assets/ui/star.svg"
	streak_hb.add_child(UIFactory.make_tex_rect(s_icon, Vector2(22, 22), true, 1.8))
	var s_txt := (_t("streak_fmt") % GameState.streak_days) if GameState.streak_days > 0 else _t("first_play_today")
	streak_hb.add_child(UIFactory.make_label(s_txt, 17, UIFactory.COL_INK))
	streak_pill.add_child(streak_hb)
	hero.add_child(streak_pill)

	# 3 Tactile Stitched Wool-Felt Mode Cards
	var mode_row := HBoxContainer.new()
	mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_row.add_theme_constant_override("separation", 18)
	mode_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(mode_row)

	var modes := [
		["play", _t("mode_daily"), _t("mode_daily_desc") % GameState.play_questions, "res://assets/ui/trophy.svg", Color("#ffe094"), Color("#d6913a")],
		["practice", _t("mode_practice"), _t("mode_practice_desc"), "res://assets/ui/rainbow.svg", Color("#bcebc8"), Color("#5ea373")],
		["find", _t("mode_find"), _t("mode_find_desc") % GameState.play_questions, "res://assets/ui/magnifier.svg", Color("#bfe0fa"), Color("#5691c8")],
	]
	for m in modes:
		var card := _make_mode_card(m[1], m[2], m[3], m[4], m[5])
		var mode_id: String = m[0]
		card.pressed.connect(func():
			AudioMgr.sfx_pick()
			_bounce_node(card)
			GameState.mode = mode_id
			show_screen("pick")
		)
		mode_row.add_child(card)

	# Collections row: Stickers & Songs
	var col_row := HBoxContainer.new()
	col_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col_row.add_theme_constant_override("separation", 18)
	col_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(col_row)

	var btn_stickers := UIFactory.make_pill_button("%s  %s" % [_t("btn_stickers"), GameState.sticker_progress()], UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", 21, 60)
	btn_stickers.custom_minimum_size = Vector2(246, 60)
	btn_stickers.pressed.connect(func():
		AudioMgr.sfx_click()
		show_screen("stickers")
	)
	col_row.add_child(btn_stickers)

	var btn_songs := UIFactory.make_pill_button("%s  %s" % [_t("btn_songs"), GameState.music_progress()], UIFactory.COL_CREAM, "res://assets/ui/music.svg", 21, 60)
	btn_songs.custom_minimum_size = Vector2(246, 60)
	btn_songs.pressed.connect(func():
		AudioMgr.sfx_click()
		show_screen("music")
	)
	col_row.add_child(btn_songs)

func _make_mode_card(title: String, desc: String, icon_path: String, bg: Color, border: Color) -> Button:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(215, 178)
	UIFactory.style_button(btn, bg, 30, border, 22, 8, true)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 14
	vb.offset_right = -14
	vb.offset_top = 14
	vb.offset_bottom = -16
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var ic := CenterContainer.new()
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(UIFactory.make_tex_rect(icon_path, Vector2(68, 68), true, 3.6))
	vb.add_child(ic)

	var tl := UIFactory.make_label(title, 26, UIFactory.COL_INK)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tl)

	var dl := UIFactory.make_label(desc, 15, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true)
	dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(dl)
	return btn

# ==============================================================================
# 2. CHOOSE BUDDY SCREEN — 7 Live Breathing Wool-Felt Plush Buddies!
# ==============================================================================
func _build_pick_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 14)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(vb)

	vb.add_child(_make_page_header(_t("who_buddy"), _t("tap_friend"), func(): show_screen("title")))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var grid := GridContainer.new()
	grid.columns = 4 if get_viewport_rect().size.x >= 780 else 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	center.add_child(grid)

	for a in GameData.ANIMALS:
		var card := Button.new()
		card.custom_minimum_size = Vector2(208, 212)
		var is_sel: bool = a["id"] == GameState.animal_id
		var border := UIFactory.COL_ORANGE if is_sel else Color(0, 0, 0, 0)
		UIFactory.style_button(card, a["color"], 30, border, 20, 8, true)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 10
		cv.offset_right = -10
		cv.offset_top = 10
		cv.offset_bottom = -14
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pup := FeltPuppets.FeltBuddy.new()
		pup.custom_minimum_size = Vector2(138, 134)
		pup.setup(a["id"], "happy", true, false)
		cc.add_child(pup)
		cv.add_child(cc)

		var nl := UIFactory.make_label(_tp(a["en"], a["zh"]), 22, UIFactory.COL_INK)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nl)

		var aid: String = a["id"]
		card.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.animal_id = aid
			GameState.save_all()
			if GameState.mode == "find":
				show_screen("scene")
			else:
				show_screen("category")
		)
		grid.add_child(card)

# ==============================================================================
# 3. CHOOSE TOPIC SCREEN (15 Wool-Felt Appliqué Topic Patches)
# ==============================================================================
func _build_category_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 14)
	_screen_host.add_child(vb)

	vb.add_child(_make_page_header(_t("pick_topic"), _t("what_learn"), func(): show_screen("pick")))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var grid := GridContainer.new()
	grid.columns = 4 if get_viewport_rect().size.x >= 800 else 3
	grid.add_theme_constant_override("h_separation", 15)
	grid.add_theme_constant_override("v_separation", 15)
	center.add_child(grid)

	for c in GameData.CATEGORIES:
		var card := Button.new()
		card.custom_minimum_size = Vector2(200, 144)
		UIFactory.style_button(card, c["color"], 26, Color(0, 0, 0, 0), 18, 7, true)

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

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(UIFactory.make_tex_rect(c["icon"], Vector2(64, 64), true, 3.6))
		cv.add_child(cc)

		var nl := UIFactory.make_label(_tp(c["en"], c["zh"]), 19, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nl)

		var cid: String = c["id"]
		card.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.category_id = cid
			show_screen("level")
		)
		grid.add_child(card)

# ==============================================================================
# 4. CHOOSE FIND ROOM SCREEN (9 Wool-Felt Rooms!)
# ==============================================================================
func _build_scene_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 14)
	_screen_host.add_child(vb)

	vb.add_child(_make_page_header(_t("where_look"), _t("tap_room"), func(): show_screen("pick")))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	center.add_child(grid)

	for s in GameData.FIND_SCENES:
		var card := Button.new()
		card.custom_minimum_size = Vector2(246, 158)
		UIFactory.style_button(card, s["color"], 28, Color(0, 0, 0, 0), 20, 7, true)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 10
		cv.offset_right = -10
		cv.offset_top = 12
		cv.offset_bottom = -14
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 8)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(UIFactory.make_tex_rect(s["icon"], Vector2(72, 72), true, 3.8))
		cv.add_child(cc)

		var nl := UIFactory.make_label(_tp(s["en"], s["zh"]), 22, UIFactory.COL_INK)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nl)

		var sid: String = s["id"]
		card.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.scene_id = sid
			show_screen("level")
		)
		grid.add_child(card)

# ==============================================================================
# 5. CHOOSE LEVEL SCREEN (3 Stitched Cushion Difficulty Cards)
# ==============================================================================
func _build_level_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 18)
	_screen_host.add_child(vb)

	var sub_key := "how_many_items" if GameState.mode == "find" else "how_many_choices"
	vb.add_child(_make_page_header(_t("pick_level"), _t(sub_key), func():
		if GameState.mode == "find":
			show_screen("scene")
		else:
			show_screen("category")
	))

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(center)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	center.add_child(row)

	var is_find := GameState.mode == "find"
	var levels := [
		[1, _t("lvl1_name"), _t("lvl1_find_desc") if is_find else _t("lvl1_desc"), Color("#c2f0c8"), Color("#56a868"), 2],
		[2, _t("lvl2_name"), _t("lvl2_find_desc") if is_find else _t("lvl2_desc"), Color("#fce397"), Color("#d69635"), 3],
		[3, _t("lvl3_name"), _t("lvl3_find_desc") if is_find else _t("lvl3_desc"), Color("#fccbd9"), Color("#d16a8d"), 4],
	]
	for lv in levels:
		var card := Button.new()
		card.custom_minimum_size = Vector2(252, 266)
		UIFactory.style_button(card, lv[3], 32, lv[4], 24, 9, true)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 14
		cv.offset_right = -14
		cv.offset_top = 18
		cv.offset_bottom = -20
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 12)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var badge := PanelContainer.new()
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fffbf2"), 34, 2, lv[4], 3, 24, 8, 3))
		badge.add_child(UIFactory.make_label(str(lv[0]), 40, UIFactory.COL_INK))
		cv.add_child(badge)

		cv.add_child(UIFactory.make_label(lv[1], 28, UIFactory.COL_INK))
		cv.add_child(UIFactory.make_label(lv[2], 17, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true))

		var dots_hb := HBoxContainer.new()
		dots_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		dots_hb.add_theme_constant_override("separation", 8)
		dots_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for _i in range(lv[5]):
			var dp := Panel.new()
			dp.custom_minimum_size = Vector2(20, 20)
			dp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dp.add_theme_stylebox_override("panel", UIFactory.make_box(lv[4], 10, 0, Color.TRANSPARENT, 2, 0, 0, 0))
			dots_hb.add_child(dp)
		cv.add_child(dots_hb)

		var lv_num: int = lv[0]
		card.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.level = lv_num
			_begin_session()
		)
		row.add_child(card)

# ==============================================================================
# 6. PLAY / PRACTICE / FIND SCREEN — Full-Bleed Felt Diorama Stage!
# ==============================================================================
func _begin_session() -> void:
	_locked = false
	_misses = 0
	_question_missed = false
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

	show_screen("play")

func _build_play_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_host.add_child(vb)

	# --- TOP FLOATING HUD ---
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 12)
	vb.add_child(hud)

	var btn_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 58)
	btn_home.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.stop_speech()
		show_screen("title")
	)
	hud.add_child(btn_home)

	var hud_mid := VBoxContainer.new()
	hud_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_mid.alignment = BoxContainer.ALIGNMENT_CENTER
	hud_mid.add_theme_constant_override("separation", 6)
	hud.add_child(hud_mid)

	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 8)
	hud_mid.add_child(chips)

	var mode_key := "mode_daily" if GameState.mode == "play" else ("mode_find" if GameState.mode == "find" else "mode_practice")
	chips.add_child(_make_chip(_t(mode_key), UIFactory.COL_YELLOW))
	var lvl_key := "lvl%d_name" % GameState.level
	chips.add_child(_make_chip(_t(lvl_key), UIFactory.COL_PINK))
	if GameState.mode == "find":
		var sc := GameData.get_find_scene(GameState.scene_id)
		chips.add_child(_make_chip(_tp(sc["en"], sc["zh"]), UIFactory.COL_BLUE))
	else:
		var cat := GameData.get_category(GameState.category_id)
		chips.add_child(_make_chip(_tp(cat["en"], cat["zh"]), UIFactory.COL_GREEN))

	if GameState.mode in ["play", "find"]:
		var score_pill := PanelContainer.new()
		score_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		score_pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.98, 0.93, 0.88), 18, 2, Color("#e0c2a0"), 3, 14, 5, 2))
		hud_mid.add_child(score_pill)
		var srow := HBoxContainer.new()
		srow.alignment = BoxContainer.ALIGNMENT_CENTER
		srow.add_theme_constant_override("separation", 10)
		score_pill.add_child(srow)
		_play_score_bar = HBoxContainer.new()
		_play_score_bar.alignment = BoxContainer.ALIGNMENT_CENTER
		_play_score_bar.add_theme_constant_override("separation", 6)
		srow.add_child(_play_score_bar)
		_play_score_lbl = UIFactory.make_label("0 / %d" % GameState.play_questions, 16, UIFactory.COL_INK)
		srow.add_child(_play_score_lbl)
		_render_score_bar()
	else:
		var ppill := PanelContainer.new()
		ppill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ppill.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.98, 0.93, 0.88), 18, 2, Color("#e0c2a0"), 3, 16, 5, 2))
		_play_practice_lbl = UIFactory.make_label("%s: 0   ✓ 0" % _t("practice_done"), 17, UIFactory.COL_INK)
		ppill.add_child(_play_practice_lbl)
		hud_mid.add_child(ppill)

	var btn_lang_sm := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 16, 52)
	btn_lang_sm.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
		btn_lang_sm.text = GameState.lang_badge_text()
	)
	hud.add_child(btn_lang_sm)

	_play_music_btn = UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, 58)
	_play_music_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.toggle_music()
	)
	hud.add_child(_play_music_btn)

	# Practice quick-switch bar
	if GameState.mode == "practice":
		var ptools := HBoxContainer.new()
		ptools.alignment = BoxContainer.ALIGNMENT_CENTER
		ptools.add_theme_constant_override("separation", 10)
		vb.add_child(ptools)

		var b_friend := UIFactory.make_pill_button(_t("prac_friend"), UIFactory.COL_CREAM, "", 16, 42)
		b_friend.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.stop_speech(); show_screen("pick"))
		ptools.add_child(b_friend)

		var b_topic := UIFactory.make_pill_button(_t("prac_topic"), UIFactory.COL_CREAM, "", 16, 42)
		b_topic.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.stop_speech(); show_screen("category"))
		ptools.add_child(b_topic)

		var b_lvl := UIFactory.make_pill_button(_t("prac_level"), UIFactory.COL_CREAM, "", 16, 42)
		b_lvl.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.stop_speech(); show_screen("level"))
		ptools.add_child(b_lvl)

	# --- OPEN LIVE WOOL-FELT STAGE (No heavy box covering the room!) ---
	if GameState.mode == "find":
		_play_find_stage = Control.new()
		_play_find_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_play_find_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_find_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(_play_find_stage)

		# Cheering plush Buddy peeking from bottom-left / top-left corner of the room!
		_play_buddy = FeltPuppets.FeltBuddy.new()
		_play_buddy.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_play_buddy.offset_left = 4
		_play_buddy.offset_top = 4
		_play_buddy.offset_right = 114
		_play_buddy.offset_bottom = 114
		_play_buddy.setup(GameState.animal_id, "happy", true, true)
		_play_buddy.tapped.connect(_on_tap_play_buddy)
		_play_find_stage.add_child(_play_buddy)
	else:
		var stage_hb := HBoxContainer.new()
		stage_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stage_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		stage_hb.add_theme_constant_override("separation", 28)
		stage_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(stage_hb)

		var buddy_col := VBoxContainer.new()
		buddy_col.alignment = BoxContainer.ALIGNMENT_END
		buddy_col.add_theme_constant_override("separation", 4)
		buddy_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_hb.add_child(buddy_col)

		# Plush Buddy stands directly on the braided wool rug!
		_play_buddy = FeltPuppets.FeltBuddy.new()
		_play_buddy.custom_minimum_size = Vector2(230, 224)
		_play_buddy.setup(GameState.animal_id, "happy", true, true)
		_play_buddy.tapped.connect(_on_tap_play_buddy)
		buddy_col.add_child(_play_buddy)

		# Cozy stitched feeling tag beneath buddy
		_play_feeling_chip = PanelContainer.new()
		_play_feeling_chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_play_feeling_chip.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.97, 0.91, 0.92), 18, 2, Color("#dfc09d"), 3, 14, 4, 2))
		_play_feeling_lbl = UIFactory.make_label("", 16, UIFactory.COL_INK)
		_play_feeling_chip.add_child(_play_feeling_lbl)
		buddy_col.add_child(_play_feeling_chip)

		_play_visual_holder = CenterContainer.new()
		_play_visual_holder.visible = false
		_play_visual_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_hb.add_child(_play_visual_holder)

	# --- STITCHED STORYBOOK PROMPT BANNER ---
	var prompt_panel := PanelContainer.new()
	prompt_panel.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.98, 0.93, 0.95), 28, 3, Color("#e2c19c"), 6, 16, 10, 5))
	UIFactory.add_stitch_to_panel(prompt_panel, Color("#fcf4e6"), 28)
	vb.add_child(prompt_panel)

	var prompt_hb := HBoxContainer.new()
	prompt_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_hb.add_theme_constant_override("separation", 14)
	prompt_panel.add_child(prompt_hb)

	var say_btn := UIFactory.make_icon_circle_button("res://assets/ui/speaker.svg", "S", UIFactory.COL_YELLOW, 62)
	say_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		_bounce_node(say_btn)
		_speak_current_prompt()
	)
	prompt_hb.add_child(say_btn)

	_play_prompt_lbl = UIFactory.make_label("...", 26, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	_play_prompt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_hb.add_child(_play_prompt_lbl)

	# --- CHOICES AREA (Daily & Practice) ---
	if GameState.mode != "find":
		var c_center := CenterContainer.new()
		c_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(c_center)

		_play_choices_grid = GridContainer.new()
		_play_choices_grid.add_theme_constant_override("h_separation", 20)
		_play_choices_grid.add_theme_constant_override("v_separation", 14)
		c_center.add_child(_play_choices_grid)

	if GameState.mode == "find":
		call_deferred("_build_find_round")
	else:
		_build_choice_round()

func _make_chip(text: String, bg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIFactory.make_box(bg, 16, 2, bg.darkened(0.22), 3, 12, 4, 3))
	p.add_child(UIFactory.make_label(text, 15, UIFactory.COL_INK))
	return p

func _render_score_bar() -> void:
	if not is_instance_valid(_play_score_bar):
		return
	for ch in _play_score_bar.get_children():
		ch.queue_free()
	var done_count := 0
	for res in GameState.results:
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(20, 20)
		var col := Color(0.45, 0.34, 0.28, 0.16)
		if res == "right":
			col = UIFactory.COL_GREEN_DEEP
			done_count += 1
		elif res == "wrong":
			col = UIFactory.COL_ORANGE
			done_count += 1
		slot.add_theme_stylebox_override("panel", UIFactory.make_box(col, 10, 0, Color.TRANSPARENT, 0, 0, 0, 0))
		_play_score_bar.add_child(slot)
	if is_instance_valid(_play_score_lbl):
		_play_score_lbl.text = "%d / %d" % [done_count, GameState.play_questions]

func _set_buddy_feeling(feeling: String) -> void:
	var info: Dictionary = GameData.FEELING_INFO.get(feeling, GameData.FEELING_INFO["happy"])
	if is_instance_valid(_play_buddy):
		_play_buddy.set_feeling(feeling)
	if is_instance_valid(_play_feeling_lbl):
		_play_feeling_lbl.text = _tp(info["en"], info["zh"])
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

	for ch in _play_choices_grid.get_children():
		ch.queue_free()
	var n_opts := options.size()
	var vp_w := get_viewport_rect().size.x
	_play_choices_grid.columns = 2 if (n_opts == 2 or (n_opts == 4 and vp_w < 860)) else n_opts

	var card_w := 315 if n_opts == 2 else (252 if n_opts == 3 else (222 if _play_choices_grid.columns == 4 else 274))
	var card_h := 195 if _play_choices_grid.columns <= 3 else 176
	var art_sz := 124 if n_opts == 2 else (110 if n_opts == 3 else 98)

	var patch_tints := [Color("#fcf4e6"), Color("#fef2e4"), Color("#f4f7ea"), Color("#f9eff6")]
	for idx in range(options.size()):
		var oid: String = options[idx]
		var item := GameData.get_item(oid)
		var btn := Button.new()
		btn.name = "Choice_" + oid
		btn.custom_minimum_size = Vector2(card_w, card_h)
		UIFactory.style_button(btn, patch_tints[idx % patch_tints.size()], 30, Color("#dec09e"), 20, 8, true)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 10
		cv.offset_right = -10
		cv.offset_top = 10
		cv.offset_bottom = -14
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var vis_node := UIFactory.make_item_visual(item, art_sz)
		vis_node.name = "_ItemArt"
		cc.add_child(vis_node)
		cv.add_child(cc)

		var is_text_card: bool = item.get("type", "") in ["letter", "word"]
		if GameState.show_choice_labels and not is_text_card:
			var lbl := UIFactory.make_label(_tp(item["en"], item["zh"]), 18, UIFactory.COL_INK)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(lbl)

		var captured_id: String = oid
		btn.pressed.connect(func(): _on_choice_pressed(captured_id, btn))
		_play_choices_grid.add_child(btn)

		# Pop-in entrance animation!
		btn.scale = Vector2(0.85, 0.85)
		btn.modulate.a = 0.0
		var ptw := create_tween()
		ptw.tween_interval(float(idx) * 0.06)
		ptw.tween_property(btn, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ptw.parallel().tween_property(btn, "modulate:a", 1.0, 0.18)

	_speak_current_prompt()

# ==============================================================================
# SPATIAL "FIND IT" TREASURE HUNT — Zero White Grid Boxes!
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

	# Clear old spatial props (keep _play_buddy!)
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
		stage_sz = Vector2(get_viewport_rect().size.x - 36.0, get_viewport_rect().size.y - 210.0)

	var n_props := _find_active_props.size()
	var prop_px := 134 if n_props <= 4 else (118 if n_props <= 6 else 104)

	# Spread spots cleanly when fewer than 8 props (Easy=4, Med=6)
	var chosen_indices: Array = []
	if n_props == 4:
		chosen_indices = [0, 3, 5, 6]
	elif n_props == 6:
		chosen_indices = [0, 1, 3, 4, 6, 7]
	else:
		chosen_indices = [0, 1, 2, 3, 4, 5, 6, 7]

	for i in range(n_props):
		var pid: String = _find_active_props[i]
		var pit := GameData.get_item(pid)
		var norm_pt: Vector2 = spots[chosen_indices[i % chosen_indices.size()]]
		var pos := Vector2(norm_pt.x * stage_sz.x - prop_px * 0.5, norm_pt.y * stage_sz.y - prop_px * 0.5)

		# Free-floating die-cut wool-felt sticker button (NO ugly white box!)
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

		# Soft elliptical floor/shelf contact shadow beneath the felt sticker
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

		if GameState.show_choice_labels:
			var tag := PanelContainer.new()
			tag.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
			tag.offset_left = -48
			tag.offset_right = 48
			tag.offset_top = -14
			tag.offset_bottom = 14
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tag.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 0.98, 0.93, 0.92), 12, 1, Color("#d8b896"), 2, 8, 2, 1))
			tag.add_child(UIFactory.make_label(_tp(pit["en"], pit["zh"]), 13, UIFactory.COL_INK))
			btn.add_child(tag)

		var captured_id: String = pid
		btn.pressed.connect(func(): _on_find_prop_pressed(captured_id, btn))
		_play_find_stage.add_child(btn)

		# Staggered gentle floating felt bob so the room breathes!
		var base_y := btn.position.y
		var bob := create_tween().set_loops()
		bob.tween_interval(float(i % 4) * 0.18)
		bob.tween_property(btn, "position:y", base_y - 5.0, 1.15).set_trans(Tween.TRANS_SINE)
		bob.tween_property(btn, "position:y", base_y + 3.0, 1.15).set_trans(Tween.TRANS_SINE)
		_find_bob_tweens.append(bob)

	_speak_current_prompt()

func _update_play_prompt_text() -> void:
	if not is_instance_valid(_play_prompt_lbl) or _current_round.is_empty():
		return
	_play_prompt_lbl.text = _tp(_current_round["prompt_en"], _current_round["prompt_zh"])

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

func _on_choice_pressed(chosen_id: String, btn: Button) -> void:
	if _locked or _current_round.is_empty():
		return
	if is_instance_valid(_play_buddy):
		_play_buddy.look_toward(btn.global_position + btn.size * 0.5)
	if chosen_id == _current_round["correct_id"]:
		_handle_correct(btn, chosen_id, false)
	else:
		_handle_wrong(btn, chosen_id, false)

func _on_find_prop_pressed(chosen_id: String, btn: Button) -> void:
	if _locked or _current_round.is_empty():
		return
	if is_instance_valid(_play_buddy):
		_play_buddy.look_toward(btn.global_position + btn.size * 0.5)
	if chosen_id == _current_round["correct_id"]:
		_handle_correct(btn, chosen_id, true)
	else:
		_handle_wrong(btn, chosen_id, true)

func _handle_correct(btn: Button, correct_id: String, is_find: bool) -> void:
	_locked = true
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()

	var item := GameData.get_item(correct_id)
	var reaction: String = ITEM_REACTION.get(correct_id, "play")
	var start_pos := btn.global_position + btn.size * 0.5
	var buddy_pos := (_play_buddy.global_position + _play_buddy.size * 0.5) if is_instance_valid(_play_buddy) else (get_viewport_rect().size * 0.5)

	if not is_find:
		UIFactory.style_button(btn, Color("#bdf2c7"), 30, UIFactory.COL_GREEN_DEEP, 20, 6, true)
	_bounce_node(btn)
	AudioMgr.sfx_pick()

	# Parabolic Item-Fly-to-Buddy Animation -> Catch & Reaction Burst -> Flying Score Star!
	_stage.fly_item_to_target(item, start_pos, buddy_pos, func():
		if _current_screen != "play":
			return
		AudioMgr.sfx_success()
		AudioMgr.sfx_star()
		if is_instance_valid(_play_buddy):
			_play_buddy.play_celebrate_dance(reaction)
		if not is_find:
			_set_buddy_feeling("happy")
		_stage.burst_reaction(buddy_pos, reaction)
		AudioMgr.speak_bilingual(_current_round["praise_en"], _current_round["praise_zh"])
		if is_instance_valid(_play_prompt_lbl):
			_play_prompt_lbl.text = _tp(_current_round["praise_en"], _current_round["praise_zh"])

		if GameState.mode in ["play", "find"]:
			if is_instance_valid(_play_score_bar):
				var hud_target := _play_score_bar.global_position + _play_score_bar.size * 0.5
				_stage.fly_star_to_hud(buddy_pos, hud_target)
			if GameState.question_index < GameState.results.size():
				GameState.results[GameState.question_index] = "wrong" if _question_missed else "right"
				_render_score_bar()
		else:
			GameState.practice_total += 1
			if not _question_missed:
				GameState.practice_correct += 1
			if is_instance_valid(_play_practice_lbl):
				_play_practice_lbl.text = "%s: %d   ✓ %d" % [_t("practice_done"), GameState.practice_total, GameState.practice_correct]

		var t := get_tree().create_timer(1.35)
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
	)

func _handle_wrong(btn: Button, tapped_id: String, is_find: bool) -> void:
	_misses += 1
	_question_missed = true
	AudioMgr.sfx_wrong()
	if not is_find:
		UIFactory.style_button(btn, Color("#fad2d6"), 30, UIFactory.COL_RED_SOFT, 20, 4, true)
	_wiggle_node(btn)

	if is_find:
		var tapped := GameData.get_item(tapped_id)
		var want := GameData.get_item(_current_round["correct_id"])
		AudioMgr.speak_bilingual(
			"That's the %s. Find the %s!" % [tapped["en"], want["en"]],
			"那是%s，找%s喔！" % [tapped["zh"], want["zh"]]
		)
	else:
		AudioMgr.speak_bilingual("Try again!", "再試一次喔！")

	# Activate our pulsing Golden Felt Aura Shader on the right target!
	var container: Node = _play_find_stage if is_find else _play_choices_grid
	var target_name: String = ("Prop_" if is_find else "Choice_") + str(_current_round["correct_id"])
	if is_instance_valid(container):
		var right_btn := container.get_node_or_null(target_name) as Button
		if right_btn:
			if not is_find:
				UIFactory.style_button(right_btn, Color("#fff3ba"), 30, UIFactory.COL_ORANGE, 20, 8, true)
			var art := right_btn.find_child("_ItemArt", true, false)
			if art and art.material is ShaderMaterial:
				(art.material as ShaderMaterial).set_shader_parameter("hint_glow", 1.0)
			if _hint_tween and _hint_tween.is_valid():
				_hint_tween.kill()
			right_btn.pivot_offset = right_btn.size * 0.5
			_hint_tween = create_tween().set_loops()
			_hint_tween.tween_property(right_btn, "scale", Vector2(1.09, 1.09), 0.40).set_trans(Tween.TRANS_SINE)
			_hint_tween.tween_property(right_btn, "scale", Vector2(1.0, 1.0), 0.40).set_trans(Tween.TRANS_SINE)

func _finish_session() -> void:
	var rights := 0
	for r in GameState.results:
		if r == "right":
			rights += 1
	GameState.bump_streak()
	GameState.try_unlock_reward(rights)
	show_screen("celebrate")

# ==============================================================================
# 7. CELEBRATE SCREEN — Interactive Tap-to-Open Wool-Felt Gift Box!!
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

	# Interactive Tap-to-Open Wool-Felt Gift Box!
	var reward_holder := CenterContainer.new()
	vb.add_child(reward_holder)

	var reward := GameState.last_reward
	if not reward.is_empty():
		var gift_vb := VBoxContainer.new()
		gift_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		gift_vb.add_theme_constant_override("separation", 6)
		reward_holder.add_child(gift_vb)

		var tap_lbl := UIFactory.make_label(_t("tap_open_gift"), 22, Color("#d45c2a"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		gift_vb.add_child(tap_lbl)

		var g_center := CenterContainer.new()
		gift_vb.add_child(g_center)
		var gift_box := FeltPuppets.FeltGiftBox.new()
		gift_box.custom_minimum_size = Vector2(180, 175)
		g_center.add_child(gift_box)

		AudioMgr.speak_bilingual("All done! Tap the gift box to open!", "太棒了！點一點打開驚喜禮物盒！")

		gift_box.opened.connect(func():
			AudioMgr.sfx_celebrate()
			AudioMgr.sfx_star()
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

	# Action buttons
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
# 8. STICKER BOOK SCREEN (3 Felt Scrapbooks · 29 Stickers + Full Viewer)
# ==============================================================================
func _build_stickers_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 12)
	_screen_host.add_child(vb)

	var prog := _make_chip(GameState.sticker_progress(), UIFactory.COL_YELLOW)
	vb.add_child(_make_page_header(_t("sticker_book_title"), _t("sticker_hint"), func(): show_screen("title"), prog))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var list_vb := VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 18)
	scroll.add_child(list_vb)

	for book in GameData.STICKER_BOOKS:
		list_vb.add_child(UIFactory.make_label(_tp(book["en"], book["zh"]), 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, false, true))
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 14)
		grid.add_theme_constant_override("v_separation", 14)
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list_vb.add_child(grid)

		for st in book["stickers"]:
			var unlocked := GameState.is_sticker_unlocked(st["id"])
			var card := Button.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.custom_minimum_size = Vector2(0, 158)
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
				ic.add_child(UIFactory.make_tex_rect(st["src"], Vector2(134, 96)))
			else:
				var lock_img := UIFactory.make_tex_rect("res://assets/ui/lock.svg", Vector2(54, 54), true, 2.5)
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
# 9. SONG BOOK SCREEN
# ==============================================================================
func _build_music_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 12)
	_screen_host.add_child(vb)

	var prog := _make_chip(GameState.music_progress(), UIFactory.COL_YELLOW)
	vb.add_child(_make_page_header(_t("song_book_title"), _t("song_hint"), func(): show_screen("title"), prog))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	var list_vb := VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 12)
	scroll.add_child(list_vb)

	list_vb.add_child(UIFactory.make_label(_t("bg_music_section"), 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, false, true))
	for tr in GameData.BASE_MUSIC:
		list_vb.add_child(_make_song_row(tr, true))

	list_vb.add_child(UIFactory.make_label(_t("unlock_music_section"), 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, false, true))
	for tr in GameData.UNLOCK_MUSIC:
		list_vb.add_child(_make_song_row(tr, GameState.is_music_unlocked(tr["id"])))

func _make_song_row(track: Dictionary, unlocked: bool) -> PanelContainer:
	var playing: bool = AudioMgr.music_on and AudioMgr.current_track_id == track["id"]
	var p := PanelContainer.new()
	var bg := Color("#fff2b8") if playing else (UIFactory.COL_CREAM if unlocked else Color(0.95, 0.92, 0.86, 0.72))
	p.add_theme_stylebox_override("panel", UIFactory.make_box(bg, 22, 3, UIFactory.COL_ORANGE if playing else Color("#dec4a6"), 5, 16, 12, 4))
	UIFactory.add_stitch_to_panel(p, bg, 22)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	p.add_child(hb)

	var ic_path := "res://assets/ui/music.svg" if unlocked else "res://assets/ui/lock.svg"
	hb.add_child(UIFactory.make_tex_rect(ic_path, Vector2(40, 40), true, 2.2))

	var name_lbl := UIFactory.make_label(_tp(track["en"], track["zh"]) if unlocked else _t("locked"), 21, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(name_lbl)

	if unlocked:
		var btn_txt := _t("tap_to_stop") if playing else _t("tap_to_play")
		var btn_bg := UIFactory.COL_PINK if playing else UIFactory.COL_GREEN
		var btn := UIFactory.make_pill_button(btn_txt, btn_bg, "", 18, 48)
		btn.custom_minimum_size = Vector2(124, 48)
		btn.pressed.connect(func():
			AudioMgr.sfx_click()
			if playing:
				AudioMgr.stop_music()
			else:
				AudioMgr.play_track(track)
		)
		hb.add_child(btn)
	return p

# ==============================================================================
# 10. SETTINGS SCREEN + PARENT GATE
# ==============================================================================
func _build_settings_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 12)
	_screen_host.add_child(vb)

	vb.add_child(_make_page_header(_t("settings_title"), _t("settings_sub"), func(): show_screen("title")))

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
		btn.pressed.connect(func():
			AudioMgr.sfx_click()
			cb.call()
		)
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

# ==============================================================================
# TACTILE SPRING MICRO-ANIMATIONS
# ==============================================================================
func _bounce_node(node: Control) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size * 0.5
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector2(1.12, 0.90), 0.08).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(node, "scale", Vector2(0.95, 1.08), 0.10).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(node, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC)

func _wiggle_node(node: Control) -> void:
	if not is_instance_valid(node):
		return
	var ox := node.position.x
	var tw := create_tween()
	tw.tween_property(node, "position:x", ox - 9.0, 0.06)
	tw.tween_property(node, "position:x", ox + 9.0, 0.06)
	tw.tween_property(node, "position:x", ox - 5.0, 0.06)
	tw.tween_property(node, "position:x", ox, 0.06)
