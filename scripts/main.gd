extends Control

# Main controller for Chacha's Happy Buddy (Godot 4)
# Responsive, toddler-friendly (ages 3+) iPad & Web multi-screen game.

var _screen_host: Control
var _fx: UIFactory.FXBurst
var _modal_layer: Control

var _current_screen: String = "title"
var _locked: bool = false
var _misses: int = 0
var _question_missed: bool = false
var _recent_round_ids: Array = []
var _find_used_targets: Array = []
var _find_active_props: Array = []
var _current_round: Dictionary = {}

# Live references inside the active play screen
var _play_buddy_btn: Button
var _play_buddy_img: TextureRect
var _play_feeling_badge: TextureRect
var _play_feeling_lbl: Label
var _play_prompt_lbl: Label
var _play_visual_holder: CenterContainer
var _play_choices_grid: GridContainer
var _play_find_props_grid: GridContainer
var _play_score_bar: HBoxContainer
var _play_score_lbl: Label
var _play_practice_lbl: Label
var _play_music_btn: Button
var _buddy_bob_tween: Tween
var _hint_tween: Tween

func _ready() -> void:
	randomize()
	_build_root()
	GameState.lang_changed.connect(_refresh_current_screen)
	AudioMgr.music_state_changed.connect(_on_music_changed)
	show_screen("title")

func _build_root() -> void:
	# Soft pastel mint backdrop
	var bg := ColorRect.new()
	bg.color = UIFactory.COL_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Decorative pastel bubbles in corners
	var deco_top := Panel.new()
	deco_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	deco_top.position = Vector2(-90, -90)
	deco_top.size = Vector2(260, 260)
	deco_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco_top.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 1, 1, 0.22), 130, 0, Color.TRANSPARENT, 0, 0, 0))
	add_child(deco_top)

	var deco_bot := Panel.new()
	deco_bot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	deco_bot.offset_left = -220
	deco_bot.offset_top = -220
	deco_bot.offset_right = 80
	deco_bot.offset_bottom = 80
	deco_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco_bot.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 0.94, 0.72, 0.25), 150, 0, Color.TRANSPARENT, 0, 0, 0))
	add_child(deco_bot)

	# Responsive outer margin
	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 18)
	outer.add_theme_constant_override("margin_right", 18)
	outer.add_theme_constant_override("margin_top", 14)
	outer.add_theme_constant_override("margin_bottom", 14)
	add_child(outer)

	_screen_host = Control.new()
	_screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(_screen_host)

	_fx = UIFactory.FXBurst.new()
	add_child(_fx)

	_modal_layer = Control.new()
	_modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	add_child(_modal_layer)

func _t(key: String) -> String:
	return GameData.t(key, GameState.lang, GameState.zh_script)

func _tp(en_s: String, zh_s: String) -> String:
	return GameData.t_pair(en_s, zh_s, GameState.lang, GameState.zh_script)

func _clear_host() -> void:
	if _buddy_bob_tween and _buddy_bob_tween.is_valid():
		_buddy_bob_tween.kill()
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	for ch in _screen_host.get_children():
		ch.queue_free()

func _refresh_current_screen() -> void:
	if _current_screen != "play":
		show_screen(_current_screen)
	else:
		# Re-localize current prompt & HUD in place
		_update_play_prompt_text()

func _on_music_changed() -> void:
	if _current_screen in ["title", "music"]:
		show_screen(_current_screen)
	elif _current_screen == "play" and is_instance_valid(_play_music_btn):
		var bg := UIFactory.COL_YELLOW if AudioMgr.music_on else Color(1, 1, 1, 0.85)
		UIFactory.style_button(_play_music_btn, bg, 30, Color(0.24, 0.17, 0.16, 0.12), 24, 5)

func show_screen(screen_name: String) -> void:
	_current_screen = screen_name
	_clear_host()
	_close_modal()
	match screen_name:
		"title": _build_title_screen()
		"pick": _build_pick_screen()
		"category": _build_category_screen()
		"scene": _build_scene_screen()
		"level": _build_level_screen()
		"play": _build_play_screen()
		"celebrate": _build_celebrate_screen()
		"stickers": _build_stickers_screen()
		"music": _build_music_screen()
		"settings": _build_settings_screen()

# Helper: Centered max-width container so iPad & Desktop both look gorgeous
func _make_centered_vbox(max_w: int = 960, sep: int = 14) -> VBoxContainer:
	var scroll_or_center := CenterContainer.new()
	scroll_or_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_host.add_child(scroll_or_center)

	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(minf(max_w, get_viewport_rect().size.x - 40.0), 0)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", sep)
	scroll_or_center.add_child(vb)
	return vb

func _make_page_header(title_text: String, sub_text: String, on_back: Callable, right_node: Control = null) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var back_btn := UIFactory.make_icon_circle_button("", "←", Color(1, 1, 1, 0.88), 60)
	back_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.stop_speech()
		on_back.call()
	)
	hb.add_child(back_btn)

	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_theme_constant_override("separation", 2)
	var tl := UIFactory.make_label(title_text, 30, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER)
	mid.add_child(tl)
	if sub_text != "":
		var sl := UIFactory.make_label(sub_text, 17, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		mid.add_child(sl)
	hb.add_child(mid)

	if right_node != null:
		hb.add_child(right_node)
	else:
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(60, 60)
		hb.add_child(spacer)
	return hb

# ==============================================================================
# 1. TITLE SCREEN
# ==============================================================================
func _build_title_screen() -> void:
	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vb.add_theme_constant_override("separation", 14)
	_screen_host.add_child(root_vb)

	# Top utility bar (Music, Language Toggle, Settings)
	var top_bar := HBoxContainer.new()
	top_bar.alignment = BoxContainer.ALIGNMENT_END
	top_bar.add_theme_constant_override("separation", 10)
	root_vb.add_child(top_bar)

	var m_text := _t("btn_music_on") if AudioMgr.music_on else _t("btn_music")
	var m_bg := UIFactory.COL_YELLOW if AudioMgr.music_on else Color(1, 1, 1, 0.72)
	var btn_music := UIFactory.make_pill_button(m_text, m_bg, "res://assets/ui/music.svg", 18, 52)
	btn_music.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.toggle_music()
	)
	top_bar.add_child(btn_music)

	var btn_lang := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#fff3c4"), "res://assets/ui/globe.svg", 18, 52)
	btn_lang.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
	)
	top_bar.add_child(btn_lang)

	var btn_settings := UIFactory.make_pill_button(_t("btn_settings"), Color(1, 1, 1, 0.72), "res://assets/ui/gear.svg", 18, 52)
	btn_settings.pressed.connect(func():
		AudioMgr.sfx_click()
		if GameState.parent_gate:
			_open_parent_gate(func(): show_screen("settings"))
		else:
			show_screen("settings")
	)
	top_bar.add_child(btn_settings)

	# Hero header + clickable Buddy preview
	var hero := VBoxContainer.new()
	hero.alignment = BoxContainer.ALIGNMENT_CENTER
	hero.add_theme_constant_override("separation", 6)
	hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_child(hero)

	hero.add_child(UIFactory.make_label(_t("app_kicker"), 18, UIFactory.COL_INK_SOFT))
	hero.add_child(UIFactory.make_label(_t("app_title"), 42, UIFactory.COL_INK))

	var cur_animal := GameData.get_animal(GameState.animal_id)
	var buddy_center := CenterContainer.new()
	hero.add_child(buddy_center)
	var buddy_btn := Button.new()
	buddy_btn.custom_minimum_size = Vector2(150, 150)
	UIFactory.style_button(buddy_btn, Color(1, 1, 1, 0.75), 75, Color(1, 1, 1, 0.95), 20, 6)
	var buddy_img := UIFactory.make_tex_rect(cur_animal["icon"], Vector2(118, 118))
	buddy_img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	buddy_img.offset_left = -59
	buddy_img.offset_right = 59
	buddy_img.offset_top = -59
	buddy_img.offset_bottom = 59
	buddy_btn.add_child(buddy_img)
	buddy_btn.pressed.connect(func():
		AudioMgr.sfx_pick()
		_bounce_node(buddy_btn)
		_fx.trigger_sparkles(buddy_btn.global_position + buddy_btn.size * 0.5, 14)
		var aname_en: String = cur_animal["en"]
		var aname_zh: String = cur_animal["zh"]
		AudioMgr.speak_bilingual("Hi Chacha! I'm %s! Let's play!" % aname_en, "哈囉茶茶！我是%s！我們一起玩吧！" % aname_zh)
	)
	buddy_center.add_child(buddy_btn)
	_start_idle_bob(buddy_img)

	# Daily streak chip
	var streak_pill := PanelContainer.new()
	streak_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	streak_pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 0.96, 0.80, 0.9), 20, 2, UIFactory.COL_ORANGE, 0, 16, 6))
	var streak_hb := HBoxContainer.new()
	streak_hb.add_theme_constant_override("separation", 8)
	var s_icon := "res://assets/ui/fire.svg" if GameState.streak_days > 0 else "res://assets/ui/star.svg"
	streak_hb.add_child(UIFactory.make_tex_rect(s_icon, Vector2(22, 22)))
	var s_txt := (_t("streak_fmt") % GameState.streak_days) if GameState.streak_days > 0 else _t("first_play_today")
	streak_hb.add_child(UIFactory.make_label(s_txt, 17, UIFactory.COL_INK))
	streak_pill.add_child(streak_hb)
	hero.add_child(streak_pill)

	# 3 Core Modes (Daily / Practice / Find)
	var mode_row := HBoxContainer.new()
	mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_row.add_theme_constant_override("separation", 18)
	mode_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(mode_row)

	var modes := [
		["play", _t("mode_daily"), _t("mode_daily_desc") % GameState.play_questions, "res://assets/ui/trophy.svg", Color("#ffe08a"), Color("#f5a623")],
		["practice", _t("mode_practice"), _t("mode_practice_desc"), "res://assets/ui/rainbow.svg", Color("#c6f2d4"), Color("#4db876")],
		["find", _t("mode_find"), _t("mode_find_desc") % GameState.play_questions, "res://assets/ui/magnifier.svg", Color("#c4e4ff"), Color("#4b97e8")],
	]
	for m in modes:
		var card := _make_mode_card(m[1], m[2], m[3], m[4], m[5])
		var mode_id: String = m[0]
		card.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.mode = mode_id
			show_screen("pick")
		)
		mode_row.add_child(card)

	# Collections row: Stickers & Songs
	var col_row := HBoxContainer.new()
	col_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col_row.add_theme_constant_override("separation", 18)
	root_vb.add_child(col_row)

	var btn_stickers := UIFactory.make_pill_button("%s  %s" % [_t("btn_stickers"), GameState.sticker_progress()], UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", 22, 64)
	btn_stickers.custom_minimum_size = Vector2(240, 64)
	btn_stickers.pressed.connect(func():
		AudioMgr.sfx_click()
		show_screen("stickers")
	)
	col_row.add_child(btn_stickers)

	var btn_songs := UIFactory.make_pill_button("%s  %s" % [_t("btn_songs"), GameState.music_progress()], UIFactory.COL_CREAM, "res://assets/ui/music.svg", 22, 64)
	btn_songs.custom_minimum_size = Vector2(240, 64)
	btn_songs.pressed.connect(func():
		AudioMgr.sfx_click()
		show_screen("music")
	)
	col_row.add_child(btn_songs)

func _make_mode_card(title: String, desc: String, icon_path: String, bg: Color, border: Color) -> Button:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(210, 185)
	UIFactory.style_button(btn, bg, 28, border, 22, 8)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 12
	vb.offset_right = -12
	vb.offset_top = 14
	vb.offset_bottom = -14
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var ic := CenterContainer.new()
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_child(UIFactory.make_tex_rect(icon_path, Vector2(68, 68)))
	vb.add_child(ic)

	var tl := UIFactory.make_label(title, 26, UIFactory.COL_INK)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tl)

	var dl := UIFactory.make_label(desc, 15, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true)
	dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(dl)
	return btn

# ==============================================================================
# 2. CHOOSE BUDDY SCREEN
# ==============================================================================
func _build_pick_screen() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 16)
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
		card.custom_minimum_size = Vector2(200, 195)
		var is_sel: bool = a["id"] == GameState.animal_id
		var border := UIFactory.COL_ORANGE if is_sel else Color(0.24, 0.17, 0.16, 0.10)
		UIFactory.style_button(card, a["color"], 28, border, 20, 7)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 10
		cv.offset_right = -10
		cv.offset_top = 12
		cv.offset_bottom = -12
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 8)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var frame := PanelContainer.new()
		frame.clip_children = Control.CLIP_CHILDREN_AND_DRAW
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 1, 1, 0.85), 54, 0, Color.TRANSPARENT, 0, 8, 8))
		frame.add_child(UIFactory.make_tex_rect(a["icon"], Vector2(96, 96)))
		cc.add_child(frame)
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
# 3. CHOOSE TOPIC SCREEN (Daily / Practice)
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
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	center.add_child(grid)

	for c in GameData.CATEGORIES:
		var card := Button.new()
		card.custom_minimum_size = Vector2(195, 138)
		UIFactory.style_button(card, c["color"], 24, Color(0.24, 0.17, 0.16, 0.10), 18, 6)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 8
		cv.offset_right = -8
		cv.offset_top = 10
		cv.offset_bottom = -10
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 6)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(UIFactory.make_tex_rect(c["icon"], Vector2(62, 62)))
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
# 4. CHOOSE FIND ROOM SCREEN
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
		card.custom_minimum_size = Vector2(240, 155)
		UIFactory.style_button(card, s["color"], 26, Color(0.24, 0.17, 0.16, 0.10), 20, 6)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 10
		cv.offset_right = -10
		cv.offset_top = 12
		cv.offset_bottom = -12
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 8)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(UIFactory.make_tex_rect(s["icon"], Vector2(72, 72)))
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
# 5. CHOOSE LEVEL SCREEN (3 Difficulties)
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
	row.add_theme_constant_override("separation", 20)
	center.add_child(row)

	var is_find := GameState.mode == "find"
	var levels := [
		[1, _t("lvl1_name"), _t("lvl1_find_desc") if is_find else _t("lvl1_desc"), Color("#c7f5cf"), Color("#4ec76d"), 2],
		[2, _t("lvl2_name"), _t("lvl2_find_desc") if is_find else _t("lvl2_desc"), Color("#ffe699"), Color("#f5a623"), 3],
		[3, _t("lvl3_name"), _t("lvl3_find_desc") if is_find else _t("lvl3_desc"), Color("#ffd0e1"), Color("#e86c9a"), 4],
	]
	for lv in levels:
		var card := Button.new()
		card.custom_minimum_size = Vector2(250, 260)
		UIFactory.style_button(card, lv[3], 30, lv[4], 24, 8)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 14
		cv.offset_right = -14
		cv.offset_top = 18
		cv.offset_bottom = -18
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 12)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var badge := PanelContainer.new()
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 1, 1, 0.85), 34, 0, Color.TRANSPARENT, 0, 22, 8))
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
			dp.custom_minimum_size = Vector2(18, 18)
			dp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dp.add_theme_stylebox_override("panel", UIFactory.make_box(lv[4], 9, 0, Color.TRANSPARENT, 0, 0, 0))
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
# 6. PLAY / PRACTICE / FIND SCREEN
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
	_screen_host.add_child(vb)

	# --- TOP HUD ---
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 12)
	vb.add_child(hud)

	var btn_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", Color(1, 1, 1, 0.85), 58)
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

	# Meta chips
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

	# Score bar (Daily & Find) OR Practice Counter
	if GameState.mode in ["play", "find"]:
		var srow := HBoxContainer.new()
		srow.alignment = BoxContainer.ALIGNMENT_CENTER
		srow.add_theme_constant_override("separation", 10)
		hud_mid.add_child(srow)
		_play_score_bar = HBoxContainer.new()
		_play_score_bar.alignment = BoxContainer.ALIGNMENT_CENTER
		_play_score_bar.add_theme_constant_override("separation", 5)
		srow.add_child(_play_score_bar)
		_play_score_lbl = UIFactory.make_label("0 / %d" % GameState.play_questions, 17, UIFactory.COL_INK)
		srow.add_child(_play_score_lbl)
		_render_score_bar()
	else:
		_play_practice_lbl = UIFactory.make_label("%s: 0   ✓ 0" % _t("practice_done"), 18, UIFactory.COL_INK)
		hud_mid.add_child(_play_practice_lbl)

	# Quick language + music buttons on right
	var btn_lang_sm := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#fff3c4"), "", 16, 52)
	btn_lang_sm.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
		btn_lang_sm.text = GameState.lang_badge_text()
	)
	hud.add_child(btn_lang_sm)

	_play_music_btn = UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else Color(1, 1, 1, 0.85), 58)
	_play_music_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.toggle_music()
	)
	hud.add_child(_play_music_btn)

	# Practice quick switch toolbar
	if GameState.mode == "practice":
		var ptools := HBoxContainer.new()
		ptools.alignment = BoxContainer.ALIGNMENT_CENTER
		ptools.add_theme_constant_override("separation", 10)
		vb.add_child(ptools)

		var b_friend := UIFactory.make_pill_button(_t("prac_friend"), UIFactory.COL_CREAM, "", 16, 42)
		b_friend.pressed.connect(func():
			AudioMgr.sfx_click()
			AudioMgr.stop_speech()
			show_screen("pick")
		)
		ptools.add_child(b_friend)

		var b_topic := UIFactory.make_pill_button(_t("prac_topic"), UIFactory.COL_CREAM, "", 16, 42)
		b_topic.pressed.connect(func():
			AudioMgr.sfx_click()
			AudioMgr.stop_speech()
			show_screen("category")
		)
		ptools.add_child(b_topic)

		var b_lvl := UIFactory.make_pill_button(_t("prac_level"), UIFactory.COL_CREAM, "", 16, 42)
		b_lvl.pressed.connect(func():
			AudioMgr.sfx_click()
			AudioMgr.stop_speech()
			show_screen("level")
		)
		ptools.add_child(b_lvl)

	# --- COZY ROOM STAGE ---
	var room_panel := PanelContainer.new()
	room_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	room_panel.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_ROOM, 30, 3, Color(0.24, 0.17, 0.16, 0.10), 6, 16, 14))
	vb.add_child(room_panel)

	var room_vb := VBoxContainer.new()
	room_vb.add_theme_constant_override("separation", 10)
	room_panel.add_child(room_vb)

	if GameState.mode == "find":
		# FIND ROOM CANVAS + TAPPABLE PROPS
		var find_stage := Control.new()
		find_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		find_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		find_stage.custom_minimum_size = Vector2(0, 320)
		room_vb.add_child(find_stage)

		var sc := GameData.get_find_scene(GameState.scene_id)
		var bg_rect := TextureRect.new()
		bg_rect.texture = UIFactory.load_tex(sc["bg"])
		bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		find_stage.add_child(bg_rect)

		# Small cheering buddy corner overlay
		var cur_ani := GameData.get_animal(GameState.animal_id)
		var mini_buddy := Button.new()
		mini_buddy.custom_minimum_size = Vector2(84, 84)
		mini_buddy.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		mini_buddy.offset_left = 10
		mini_buddy.offset_top = 10
		UIFactory.style_button(mini_buddy, Color(1, 1, 1, 0.82), 42, UIFactory.COL_ORANGE, 14, 4)
		_play_buddy_img = UIFactory.make_tex_rect(cur_ani["icon"], Vector2(64, 64))
		_play_buddy_img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_play_buddy_img.offset_left = -32
		_play_buddy_img.offset_right = 32
		_play_buddy_img.offset_top = -32
		_play_buddy_img.offset_bottom = 32
		mini_buddy.add_child(_play_buddy_img)
		_play_buddy_btn = mini_buddy
		mini_buddy.pressed.connect(_on_tap_play_buddy)
		find_stage.add_child(mini_buddy)
		_start_idle_bob(_play_buddy_img)

		# Props grid centered cleanly over room
		var prop_center := CenterContainer.new()
		prop_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		prop_center.offset_left = 16
		prop_center.offset_right = -16
		prop_center.offset_top = 48
		prop_center.offset_bottom = -10
		find_stage.add_child(prop_center)

		_play_find_props_grid = GridContainer.new()
		_play_find_props_grid.columns = 2 if _find_active_props.size() <= 4 else (3 if _find_active_props.size() <= 6 else 4)
		_play_find_props_grid.add_theme_constant_override("h_separation", 20)
		_play_find_props_grid.add_theme_constant_override("v_separation", 18)
		prop_center.add_child(_play_find_props_grid)
	else:
		# PLAY / PRACTICE STAGE: Buddy + Feeling + Question Visual
		var stage_hb := HBoxContainer.new()
		stage_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stage_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		stage_hb.add_theme_constant_override("separation", 24)
		room_vb.add_child(stage_hb)

		var buddy_col := VBoxContainer.new()
		buddy_col.alignment = BoxContainer.ALIGNMENT_CENTER
		buddy_col.add_theme_constant_override("separation", 6)
		stage_hb.add_child(buddy_col)

		var cur_ani := GameData.get_animal(GameState.animal_id)
		var buddy_wrap := Control.new()
		buddy_wrap.custom_minimum_size = Vector2(180, 175)
		buddy_col.add_child(buddy_wrap)

		_play_buddy_btn = Button.new()
		_play_buddy_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		UIFactory.style_button(_play_buddy_btn, Color(1, 1, 1, 0.65), 88, Color(1, 1, 1, 0.9), 18, 5)
		_play_buddy_btn.pressed.connect(_on_tap_play_buddy)
		buddy_wrap.add_child(_play_buddy_btn)

		_play_buddy_img = UIFactory.make_tex_rect(cur_ani["icon"], Vector2(138, 138))
		_play_buddy_img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_play_buddy_img.offset_left = -69
		_play_buddy_img.offset_right = 69
		_play_buddy_img.offset_top = -69
		_play_buddy_img.offset_bottom = 69
		_play_buddy_btn.add_child(_play_buddy_img)
		_start_idle_bob(_play_buddy_img)

		_play_feeling_badge = UIFactory.make_tex_rect("res://assets/items/happy.svg", Vector2(46, 46))
		_play_feeling_badge.position = Vector2(130, 6)
		buddy_wrap.add_child(_play_feeling_badge)

		_play_feeling_lbl = UIFactory.make_label("", 17, UIFactory.COL_INK_SOFT)
		buddy_col.add_child(_play_feeling_lbl)

		_play_visual_holder = CenterContainer.new()
		_play_visual_holder.visible = false
		stage_hb.add_child(_play_visual_holder)

	# --- PROMPT BAR (Speaker Button + Clear Prompt Text) ---
	var prompt_panel := PanelContainer.new()
	prompt_panel.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 1, 1, 0.92), 26, 2, Color(0.24, 0.17, 0.16, 0.08), 3, 14, 10))
	room_vb.add_child(prompt_panel)

	var prompt_hb := HBoxContainer.new()
	prompt_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_hb.add_theme_constant_override("separation", 14)
	prompt_panel.add_child(prompt_hb)

	var say_btn := UIFactory.make_icon_circle_button("res://assets/ui/speaker.svg", "S", UIFactory.COL_YELLOW, 64)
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
		vb.add_child(c_center)

		_play_choices_grid = GridContainer.new()
		_play_choices_grid.add_theme_constant_override("h_separation", 18)
		_play_choices_grid.add_theme_constant_override("v_separation", 14)
		c_center.add_child(_play_choices_grid)

	# Kick off first round
	if GameState.mode == "find":
		_build_find_round()
	else:
		_build_choice_round()

func _make_chip(text: String, bg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIFactory.make_box(bg, 16, 0, Color.TRANSPARENT, 0, 12, 4))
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
		slot.custom_minimum_size = Vector2(22, 16)
		var col := Color(0.24, 0.17, 0.16, 0.12)
		if res == "right":
			col = UIFactory.COL_GREEN_DEEP
			done_count += 1
		elif res == "wrong":
			col = UIFactory.COL_ORANGE
			done_count += 1
		slot.add_theme_stylebox_override("panel", UIFactory.make_box(col, 8, 0, Color.TRANSPARENT, 0, 0, 0))
		_play_score_bar.add_child(slot)
	if is_instance_valid(_play_score_lbl):
		_play_score_lbl.text = "%d / %d" % [done_count, GameState.play_questions]

func _set_buddy_feeling(feeling: String) -> void:
	var info: Dictionary = GameData.FEELING_INFO.get(feeling, GameData.FEELING_INFO["happy"])
	var cur_ani := GameData.get_animal(GameState.animal_id)
	if is_instance_valid(_play_buddy_img):
		var art_path: String = cur_ani.get("icon_happy", cur_ani["icon"]) if feeling == "happy" and cur_ani.has("icon_happy") else cur_ani["icon"]
		_play_buddy_img.texture = UIFactory.load_tex(art_path)
	if is_instance_valid(_play_feeling_badge):
		_play_feeling_badge.texture = UIFactory.load_tex(info["icon"])
	if is_instance_valid(_play_feeling_lbl):
		_play_feeling_lbl.text = _tp(info["en"], info["zh"])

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
	var need_wrong := GameState.choice_count() - 1
	var wrong_pool: Array = tmpl["wrong"].duplicate()
	wrong_pool.shuffle()
	var options: Array = [correct_id]
	for wid in wrong_pool:
		if options.size() >= GameState.choice_count():
			break
		if wid != correct_id and not (wid in options) and GameData.ITEMS.has(wid):
			options.append(wid)
	# Ensure we always have enough choices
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

	# Question Visual
	if is_instance_valid(_play_visual_holder):
		for ch in _play_visual_holder.get_children():
			ch.queue_free()
		var vis: Dictionary = _current_round["visual"]
		if not vis.is_empty():
			_play_visual_holder.visible = true
			_play_visual_holder.add_child(UIFactory.make_question_visual(vis))
		else:
			_play_visual_holder.visible = false

	# Render huge juicy Choice Cards
	for ch in _play_choices_grid.get_children():
		ch.queue_free()
	var n_opts := options.size()
	var vp_w := get_viewport_rect().size.x
	_play_choices_grid.columns = 2 if (n_opts == 2 or (n_opts == 4 and vp_w < 860)) else n_opts

	var card_w := 300 if n_opts == 2 else (245 if n_opts == 3 else (220 if _play_choices_grid.columns == 4 else 270))
	var card_h := 200 if _play_choices_grid.columns <= 3 else 180
	var art_sz := 120 if n_opts == 2 else (106 if n_opts == 3 else 94)

	for oid in options:
		var item := GameData.get_item(oid)
		var btn := Button.new()
		btn.name = "Choice_" + oid
		btn.custom_minimum_size = Vector2(card_w, card_h)
		UIFactory.style_button(btn, UIFactory.COL_CREAM, 28, Color(0.24, 0.17, 0.16, 0.12), 20, 8)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 10
		cv.offset_right = -10
		cv.offset_top = 10
		cv.offset_bottom = -10
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 6)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(UIFactory.make_item_visual(item, art_sz))
		cv.add_child(cc)

		var is_text_card: bool = item.get("type", "") in ["letter", "word"]
		if GameState.show_choice_labels and not is_text_card:
			var lbl := UIFactory.make_label(_tp(item["en"], item["zh"]), 19, UIFactory.COL_INK)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(lbl)

		var captured_id: String = oid
		btn.pressed.connect(func(): _on_choice_pressed(captured_id, btn))
		_play_choices_grid.add_child(btn)

	_speak_current_prompt()

func _build_find_round() -> void:
	_locked = false
	_misses = 0
	_question_missed = false
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()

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

	# Rebuild tappable room prop buttons cleanly
	for ch in _play_find_props_grid.get_children():
		ch.queue_free()

	var n_props := _find_active_props.size()
	var prop_sz := 142 if n_props <= 4 else (126 if n_props <= 6 else 112)
	var icon_sz := int(prop_sz * 0.68)

	for pid in _find_active_props:
		var pit := GameData.get_item(pid)
		var btn := Button.new()
		btn.name = "Prop_" + pid
		btn.custom_minimum_size = Vector2(prop_sz, prop_sz)
		UIFactory.style_button(btn, Color(1, 1, 1, 0.88), 26, Color(0.24, 0.17, 0.16, 0.15), 18, 6)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 6
		cv.offset_right = -6
		cv.offset_top = 6
		cv.offset_bottom = -6
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 2)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(cv)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(UIFactory.make_item_visual(pit, icon_sz))
		cv.add_child(cc)

		if GameState.show_choice_labels:
			var plbl := UIFactory.make_label(_tp(pit["en"], pit["zh"]), 14, UIFactory.COL_INK)
			plbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(plbl)

		var captured_id: String = pid
		btn.pressed.connect(func(): _on_find_prop_pressed(captured_id, btn))
		_play_find_props_grid.add_child(btn)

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
	_bounce_node(_play_buddy_btn)
	_fx.trigger_sparkles(_play_buddy_btn.global_position + _play_buddy_btn.size * 0.5, 12)
	var ani := GameData.get_animal(GameState.animal_id)
	AudioMgr.speak_bilingual("Yay! %s loves you!" % ani["en"], "%s最喜歡你了！" % ani["zh"])

func _on_choice_pressed(chosen_id: String, btn: Button) -> void:
	if _locked or _current_round.is_empty():
		return
	if chosen_id == _current_round["correct_id"]:
		_handle_correct(btn)
	else:
		_handle_wrong(btn, chosen_id, false)

func _on_find_prop_pressed(chosen_id: String, btn: Button) -> void:
	if _locked or _current_round.is_empty():
		return
	if chosen_id == _current_round["correct_id"]:
		_handle_correct(btn)
	else:
		_handle_wrong(btn, chosen_id, true)

func _handle_correct(btn: Button) -> void:
	_locked = true
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	UIFactory.style_button(btn, Color("#b8f5c4"), 28, UIFactory.COL_GREEN_DEEP, 20, 6)
	_bounce_node(btn)
	_dance_buddy()
	if GameState.mode != "find":
		_set_buddy_feeling("happy")
	_fx.trigger_sparkles(btn.global_position + btn.size * 0.5, 22)
	AudioMgr.sfx_success()
	AudioMgr.speak_bilingual(_current_round["praise_en"], _current_round["praise_zh"])
	if is_instance_valid(_play_prompt_lbl):
		_play_prompt_lbl.text = _tp(_current_round["praise_en"], _current_round["praise_zh"])

	if GameState.mode in ["play", "find"]:
		if GameState.question_index < GameState.results.size():
			GameState.results[GameState.question_index] = "wrong" if _question_missed else "right"
			_render_score_bar()
	else:
		GameState.practice_total += 1
		if not _question_missed:
			GameState.practice_correct += 1
		if is_instance_valid(_play_practice_lbl):
			_play_practice_lbl.text = "%s: %d   ✓ %d" % [_t("practice_done"), GameState.practice_total, GameState.practice_correct]

	var t := get_tree().create_timer(1.45)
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

func _handle_wrong(btn: Button, tapped_id: String, is_find: bool) -> void:
	_misses += 1
	_question_missed = true
	AudioMgr.sfx_wrong()
	UIFactory.style_button(btn, Color("#ffd9dc"), 26, UIFactory.COL_RED_SOFT, 20, 4)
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

	# Gentle hint glow on the right answer so a 3yo always succeeds!
	var container := _play_find_props_grid if is_find else _play_choices_grid
	var target_name: String = ("Prop_" if is_find else "Choice_") + str(_current_round["correct_id"])
	if is_instance_valid(container):
		var right_btn := container.get_node_or_null(target_name) as Button
		if right_btn:
			UIFactory.style_button(right_btn, Color("#fff5b8"), 28, UIFactory.COL_ORANGE, 20, 8)
			if _hint_tween and _hint_tween.is_valid():
				_hint_tween.kill()
			right_btn.pivot_offset = right_btn.size * 0.5
			_hint_tween = create_tween().set_loops()
			_hint_tween.tween_property(right_btn, "scale", Vector2(1.06, 1.06), 0.42).set_trans(Tween.TRANS_SINE)
			_hint_tween.tween_property(right_btn, "scale", Vector2(1.0, 1.0), 0.42).set_trans(Tween.TRANS_SINE)

func _finish_session() -> void:
	var rights := 0
	for r in GameState.results:
		if r == "right":
			rights += 1
	GameState.bump_streak()
	GameState.try_unlock_reward(rights)
	show_screen("celebrate")

# ==============================================================================
# 7. CELEBRATE SCREEN
# ==============================================================================
func _build_celebrate_screen() -> void:
	AudioMgr.sfx_celebrate()
	_fx.trigger_confetti(get_viewport_rect().size.x, 65)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	_screen_host.add_child(vb)

	var ani := GameData.get_animal(GameState.animal_id)
	var b_center := CenterContainer.new()
	vb.add_child(b_center)
	var buddy_art := UIFactory.make_tex_rect(ani.get("icon_happy", ani["icon"]), Vector2(140, 140))
	b_center.add_child(buddy_art)
	_start_idle_bob(buddy_art)

	vb.add_child(UIFactory.make_label(_t("all_done"), 36, UIFactory.COL_INK))

	var rights := 0
	for r in GameState.results:
		if r == "right":
			rights += 1
	vb.add_child(UIFactory.make_label("%d / %d" % [rights, GameState.play_questions], 30, Color("#2f8f54")))

	# Reward unlock banner
	var reward := GameState.last_reward
	if not reward.is_empty():
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff9d9"), 28, 3, UIFactory.COL_ORANGE, 6, 24, 16))
		vb.add_child(card)
		var rvb := VBoxContainer.new()
		rvb.alignment = BoxContainer.ALIGNMENT_CENTER
		rvb.add_theme_constant_override("separation", 8)
		card.add_child(rvb)

		var it: Dictionary = reward["item"]
		if reward["type"] == "sticker":
			rvb.add_child(UIFactory.make_label(_t("new_sticker"), 22, Color("#d46a1e")))
			var rc := CenterContainer.new()
			rc.add_child(UIFactory.make_tex_rect(it["src"], Vector2(150, 115)))
			rvb.add_child(rc)
			rvb.add_child(UIFactory.make_label(_tp(it["en"], it["zh"]), 20, UIFactory.COL_INK))
			AudioMgr.speak_bilingual("All done! You unlocked a new sticker!", "太棒了！你解鎖了一張新貼紙！")
		else:
			rvb.add_child(UIFactory.make_label(_t("new_song"), 22, Color("#d46a1e")))
			var rc := CenterContainer.new()
			rc.add_child(UIFactory.make_tex_rect("res://assets/ui/music.svg", Vector2(84, 84)))
			rvb.add_child(rc)
			rvb.add_child(UIFactory.make_label(_tp(it["en"], it["zh"]), 22, UIFactory.COL_INK))
			AudioMgr.speak_bilingual("All done! You unlocked a new song!", "太棒了！你解鎖了一首新歌曲！")
	else:
		var msg := _t("all_prizes_done") if (GameState.next_locked_sticker().is_empty() and GameState.next_locked_music().is_empty()) else (_t("keep_trying_prize") % GameState.unlock_min)
		vb.add_child(UIFactory.make_label(msg, 20, UIFactory.COL_INK_SOFT))
		AudioMgr.speak_bilingual("All done! You are a super helper!", "太棒了！你是最棒的小幫手！")

	# Action buttons
	var acts := HBoxContainer.new()
	acts.alignment = BoxContainer.ALIGNMENT_CENTER
	acts.add_theme_constant_override("separation", 14)
	vb.add_child(acts)

	var b_again := UIFactory.make_pill_button(_t("btn_play_again"), UIFactory.COL_YELLOW, "", 22, 64)
	b_again.custom_minimum_size = Vector2(180, 64)
	b_again.pressed.connect(func():
		AudioMgr.sfx_pick()
		_begin_session()
	)
	acts.add_child(b_again)

	var b_st := UIFactory.make_pill_button(_t("btn_stickers"), UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", 20, 64)
	b_st.pressed.connect(func():
		AudioMgr.sfx_click()
		show_screen("stickers")
	)
	acts.add_child(b_st)

	var b_so := UIFactory.make_pill_button(_t("btn_songs"), UIFactory.COL_CREAM, "res://assets/ui/music.svg", 20, 64)
	b_so.pressed.connect(func():
		AudioMgr.sfx_click()
		show_screen("music")
	)
	acts.add_child(b_so)

	var b_home := UIFactory.make_pill_button(_t("btn_home"), Color(1, 1, 1, 0.72), "res://assets/ui/home.svg", 20, 64)
	b_home.pressed.connect(func():
		AudioMgr.sfx_click()
		show_screen("title")
	)
	acts.add_child(b_home)

# ==============================================================================
# 8. STICKER BOOK SCREEN (3 Books · 29 Stickers + Full Viewer)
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
		var b_lbl := UIFactory.make_label(_tp(book["en"], book["zh"]), 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT)
		list_vb.add_child(b_lbl)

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
			card.custom_minimum_size = Vector2(0, 155)
			var bg := UIFactory.COL_CREAM if unlocked else Color(1, 1, 1, 0.45)
			UIFactory.style_button(card, bg, 22, UIFactory.COL_ORANGE if unlocked else Color(0.24, 0.17, 0.16, 0.10), 17, 5 if unlocked else 2)

			var cv := VBoxContainer.new()
			cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			cv.offset_left = 10
			cv.offset_right = -10
			cv.offset_top = 10
			cv.offset_bottom = -10
			cv.alignment = BoxContainer.ALIGNMENT_CENTER
			cv.add_theme_constant_override("separation", 6)
			cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(cv)

			var ic := CenterContainer.new()
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if unlocked:
				ic.add_child(UIFactory.make_tex_rect(st["src"], Vector2(130, 95)))
			else:
				var lock_img := UIFactory.make_tex_rect("res://assets/ui/lock.svg", Vector2(54, 54))
				lock_img.modulate = Color(1, 1, 1, 0.55)
				ic.add_child(lock_img)
			cv.add_child(ic)

			var nl := UIFactory.make_label(_tp(st["en"], st["zh"]) if unlocked else "???", 16, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT)
			nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(nl)

			if unlocked:
				var cap_st: Dictionary = st
				card.pressed.connect(func():
					AudioMgr.sfx_star()
					_open_sticker_viewer(cap_st)
				)
			else:
				card.pressed.connect(func(): AudioMgr.sfx_click())
			grid.add_child(card)

func _open_sticker_viewer(st: Dictionary) -> void:
	_clear_modal()
	_modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.18, 0.13, 0.12, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 32, 4, UIFactory.COL_YELLOW, 10, 28, 24))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	vb.add_child(UIFactory.make_tex_rect(st["src"], Vector2(520, 340)))
	vb.add_child(UIFactory.make_label(_tp(st["en"], st["zh"]), 28, UIFactory.COL_INK))

	var close_btn := UIFactory.make_pill_button(_t("close"), UIFactory.COL_YELLOW, "", 22, 58)
	close_btn.custom_minimum_size = Vector2(180, 58)
	close_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		_close_modal()
	)
	var cc := CenterContainer.new()
	cc.add_child(close_btn)
	vb.add_child(cc)

	_fx.trigger_sparkles(get_viewport_rect().size * 0.5, 22)
	AudioMgr.speak_bilingual(st["en"] + "!", st["zh"] + "！")

# ==============================================================================
# 9. SONG BOOK SCREEN (6 Free BGM + 8 Unlockable Songs)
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

	list_vb.add_child(UIFactory.make_label(_t("bg_music_section"), 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT))
	for tr in GameData.BASE_MUSIC:
		list_vb.add_child(_make_song_row(tr, true))

	list_vb.add_child(UIFactory.make_label(_t("unlock_music_section"), 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT))
	for tr in GameData.UNLOCK_MUSIC:
		list_vb.add_child(_make_song_row(tr, GameState.is_music_unlocked(tr["id"])))

func _make_song_row(track: Dictionary, unlocked: bool) -> PanelContainer:
	var playing: bool = AudioMgr.music_on and AudioMgr.current_track_id == track["id"]
	var p := PanelContainer.new()
	var bg := Color("#fff3b0") if playing else (UIFactory.COL_CREAM if unlocked else Color(1, 1, 1, 0.45))
	p.add_theme_stylebox_override("panel", UIFactory.make_box(bg, 22, 2, UIFactory.COL_ORANGE if playing else Color(0.24, 0.17, 0.16, 0.10), 4, 16, 12))

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	p.add_child(hb)

	var ic_path := "res://assets/ui/music.svg" if unlocked else "res://assets/ui/lock.svg"
	hb.add_child(UIFactory.make_tex_rect(ic_path, Vector2(40, 40)))

	var name_lbl := UIFactory.make_label(_tp(track["en"], track["zh"]) if unlocked else _t("locked"), 21, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(name_lbl)

	if unlocked:
		var btn_txt := _t("tap_to_stop") if playing else _t("tap_to_play")
		var btn_bg := UIFactory.COL_PINK if playing else UIFactory.COL_GREEN
		var btn := UIFactory.make_pill_button(btn_txt, btn_bg, "", 18, 48)
		btn.custom_minimum_size = Vector2(120, 48)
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
# 10. SETTINGS SCREEN (Grown-Ups) + PARENT GATE MODAL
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

	# Language
	list_vb.add_child(_make_setting_block(_t("set_lang"), [
		[GameData.fmt_zh("中文", GameState.zh_script), GameState.lang == "zh", func(): GameState.set_lang("zh")],
		["English", GameState.lang == "en", func(): GameState.set_lang("en")],
		[GameData.fmt_zh("中英雙語", GameState.zh_script), GameState.lang == "both", func(): GameState.set_lang("both")],
	]))

	# Chinese Script & Dialect
	list_vb.add_child(_make_setting_block(_t("set_zh_script"), [
		["繁體中文", GameState.zh_script == "trad", func(): GameState.set_zh_script("trad")],
		["简体中文", GameState.zh_script == "simp", func(): GameState.set_zh_script("simp")],
		[GameData.fmt_zh("國語/普通話", GameState.zh_script), GameState.zh_dialect == "mandarin", func(): GameState.set_zh_dialect("mandarin")],
		[GameData.fmt_zh("廣東話", GameState.zh_script), GameState.zh_dialect == "cantonese", func(): GameState.set_zh_dialect("cantonese")],
	]))

	# Play Length
	var len_opts: Array = []
	for q in GameState.VALID_LENGTHS:
		var cq: int = q
		len_opts.append([_t("questions_fmt") % cq, GameState.play_questions == cq, func(): GameState.set_play_questions(cq); show_screen("settings")])
	list_vb.add_child(_make_setting_block(_t("set_length"), len_opts))

	# Unlock threshold
	var u_opts: Array = []
	var allowed: Array = GameState.UNLOCK_BY_LENGTH.get(GameState.play_questions, [8])
	for u in allowed:
		var cu: int = u
		u_opts.append([_t("correct_fmt") % cu, GameState.unlock_min == cu, func(): GameState.set_unlock_min(cu); show_screen("settings")])
	list_vb.add_child(_make_setting_block(_t("set_unlock"), u_opts))

	# Show / Hide Answer Labels
	list_vb.add_child(_make_setting_block(_t("set_labels"), [
		[_t("hide_words"), not GameState.show_choice_labels, func(): GameState.set_show_choice_labels(false); show_screen("settings")],
		[_t("show_words"), GameState.show_choice_labels, func(): GameState.set_show_choice_labels(true); show_screen("settings")],
	]))

	# Speak style
	list_vb.add_child(_make_setting_block(_t("set_speak_style"), [
		[_t("speak_sentence"), GameState.speak_style == "sentence", func(): GameState.set_speak_style("sentence"); show_screen("settings")],
		[_t("speak_word"), GameState.speak_style == "word", func(): GameState.set_speak_style("word"); show_screen("settings")],
	]))

	# Parent Gate toggle
	list_vb.add_child(_make_setting_block(_t("set_parent_gate"), [
		[_t("gate_on"), GameState.parent_gate, func(): GameState.set_parent_gate(true); show_screen("settings")],
		[_t("gate_off"), not GameState.parent_gate, func(): GameState.set_parent_gate(false); show_screen("settings")],
	]))

	# Reset buttons (always parent-gated!)
	list_vb.add_child(_make_setting_block(_t("set_reset"), [
		[_t("reset_stickers"), false, func(): _open_parent_gate(func(): GameState.reset_stickers(); show_screen("settings"))],
		[_t("reset_songs"), false, func(): _open_parent_gate(func(): GameState.reset_music(); show_screen("settings"))],
	]))

func _make_setting_block(title: String, options: Array) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 22, 2, Color(0.24, 0.17, 0.16, 0.08), 3, 18, 14))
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
		var btn := UIFactory.make_pill_button(opt[0], UIFactory.COL_YELLOW if is_act else Color(1, 1, 1, 0.85), "", 18, 48)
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
	dim.color = Color(0.18, 0.13, 0.12, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(400, 290)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 30, 3, UIFactory.COL_ORANGE, 8, 24, 22))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	vb.add_child(UIFactory.make_label(_t("gate_kicker"), 17, UIFactory.COL_INK_SOFT))
	vb.add_child(UIFactory.make_label(_t("gate_title"), 24, UIFactory.COL_INK))

	var step_state := {"next": 1}
	var status_lbl := UIFactory.make_label("1  ->  2  ->  3", 20, UIFactory.COL_INK_SOFT)
	vb.add_child(status_lbl)

	var nums := [1, 2, 3]
	nums.shuffle()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	vb.add_child(row)

	for n in nums:
		var num_val: int = n
		var b := UIFactory.make_pill_button(str(num_val), UIFactory.COL_BLUE, "", 28, 72)
		b.custom_minimum_size = Vector2(86, 72)
		b.pressed.connect(func():
			if num_val == step_state["next"]:
				AudioMgr.sfx_pick()
				UIFactory.style_button(b, UIFactory.COL_GREEN, 36, UIFactory.COL_GREEN_DEEP, 28, 4)
				step_state["next"] += 1
				if step_state["next"] > 3:
					_close_modal()
					on_pass.call()
			else:
				AudioMgr.sfx_wrong()
				step_state["next"] = 1
				for sib in row.get_children():
					if sib is Button:
						UIFactory.style_button(sib, UIFactory.COL_BLUE, 36, Color(0.24, 0.17, 0.16, 0.10), 28, 5)
		)
		row.add_child(b)

	var cancel := UIFactory.make_pill_button(_t("gate_cancel"), Color(1, 1, 1, 0.78), "", 18, 48)
	cancel.pressed.connect(func():
		AudioMgr.sfx_click()
		_close_modal()
	)
	var cc := CenterContainer.new()
	cc.add_child(cancel)
	vb.add_child(cc)

# ==============================================================================
# JUICY ANIMATIONS
# ==============================================================================
func _start_idle_bob(node: Control) -> void:
	if not is_instance_valid(node):
		return
	if _buddy_bob_tween and _buddy_bob_tween.is_valid():
		_buddy_bob_tween.kill()
	call_deferred("_apply_idle_bob", node)

func _apply_idle_bob(node: Control) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size * 0.5
	if _buddy_bob_tween and _buddy_bob_tween.is_valid():
		_buddy_bob_tween.kill()
	_buddy_bob_tween = create_tween().set_loops()
	_buddy_bob_tween.tween_property(node, "scale", Vector2(1.045, 0.965), 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_buddy_bob_tween.tween_property(node, "scale", Vector2(0.975, 1.035), 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _bounce_node(node: Control) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size * 0.5
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector2(1.10, 0.92), 0.08).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(node, "scale", Vector2(0.96, 1.08), 0.10).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(node, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_BOUNCE)

func _wiggle_node(node: Control) -> void:
	if not is_instance_valid(node):
		return
	var ox := node.position.x
	var tw := create_tween()
	tw.tween_property(node, "position:x", ox - 8.0, 0.06)
	tw.tween_property(node, "position:x", ox + 8.0, 0.06)
	tw.tween_property(node, "position:x", ox - 5.0, 0.06)
	tw.tween_property(node, "position:x", ox, 0.06)

func _dance_buddy() -> void:
	if not is_instance_valid(_play_buddy_btn):
		return
	_play_buddy_btn.pivot_offset = _play_buddy_btn.size * 0.5
	var tw := create_tween()
	tw.tween_property(_play_buddy_btn, "scale", Vector2(1.16, 0.88), 0.10)
	tw.tween_property(_play_buddy_btn, "scale", Vector2(0.95, 1.15), 0.14)
	tw.parallel().tween_property(_play_buddy_btn, "rotation_degrees", 8.0, 0.14)
	tw.tween_property(_play_buddy_btn, "rotation_degrees", -8.0, 0.14)
	tw.tween_property(_play_buddy_btn, "rotation_degrees", 0.0, 0.12)
	tw.parallel().tween_property(_play_buddy_btn, "scale", Vector2(1.0, 1.0), 0.12)
