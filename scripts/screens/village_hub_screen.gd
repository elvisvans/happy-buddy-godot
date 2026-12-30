class_name VillageHubScreen
extends RefCounted

# Living Wool-Felt Village Meadow Hub + Floating Visual Toy Playboard
# Guarantees:
# - Bottom 7 buddies lifted cleanly into safe area with uniform baseline-aligned name labels
# - Zero overlap between top bar streak charm & Music/Lang/Settings buttons across all viewports
# - Instant (<50ms) non-overlapping word/greeting feedback when tapping any buddy
# - Live sync of Stickers & Songs landmark counters whenever GameState changes

var _app: Control
var landmarks_by_kind: Dictionary = {}
var top_bar_controls: Array[Control] = []
var buddy_rows: Array = [] # Array of Array[Control] (one per row)
var buddy_labels_by_row: Array = [] # Array of Array[Label] (one per row)
var buddy_slots: Array[Control] = []
var meadow_layer: GrowingMeadow.MeadowDecorLayer
var _pending_greet_id: String = ""

func _init(app: Control) -> void:
	_app = app

func clear_refs() -> void:
	landmarks_by_kind.clear()
	top_bar_controls.clear()
	buddy_rows.clear()
	buddy_labels_by_row.clear()
	buddy_slots.clear()
	meadow_layer = null

func refresh_progress_badges() -> void:
	var jukebox := landmarks_by_kind.get("jukebox", null) as ToyWidgets.VillageLandmark
	if is_instance_valid(jukebox):
		jukebox.set_badge_text(GameState.music_progress())
	var quietbook := landmarks_by_kind.get("quietbook", null) as ToyWidgets.VillageLandmark
	if is_instance_valid(quietbook):
		quietbook.set_badge_text(GameState.sticker_progress())

func build_hub(host: Control) -> void:
	clear_refs()
	var prof: String = _app._layout_profile
	var is_port: bool = _app._is_portrait()
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (prof == "phone_land")
	var is_ipad_land: bool = (prof == "ipad_land")

	var hub_root := Control.new()
	hub_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hub_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(hub_root)

	# Feature #4: Living Growing Wool-Felt Meadow Decorations behind Hub UI (open hillside margins, zero landmark occlusion!)
	meadow_layer = GrowingMeadow.MeadowDecorLayer.new()
	meadow_layer.configure(_app, GameState.meadow_stage())
	hub_root.add_child(meadow_layer)

	var root_vb := VBoxContainer.new()
	root_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vb.add_theme_constant_override("separation", 3 if is_ph_land else 5)
	root_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hub_root.add_child(root_vb)

	# --- TOP BAR: STREAK CHARM + STORYBOOK TITLE + WARDROBE & UTILITY BUTTONS (ZERO OVERLAP!) ---
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 5 if is_ph_port else (7 if is_ph_land else 10))
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(top_bar)

	var streak_pill := PanelContainer.new()
	streak_pill.name = "StreakPill"
	streak_pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var streak_pad_x := 9 if is_ph_port else 13
	var streak_pad_y := 4 if (is_ph_port or is_ph_land) else 6
	streak_pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4d2"), 22, 2, UIFactory.COL_ORANGE, 4, streak_pad_x, streak_pad_y, 4))
	UIFactory.add_stitch_to_panel(streak_pill, Color("#fff4d2"), 22)
	var shb := HBoxContainer.new()
	shb.add_theme_constant_override("separation", 4 if is_ph_port else 6)
	var s_ic := "res://assets/ui/star.svg"
	var s_ic_sz := 16 if is_ph_port else 21
	shb.add_child(UIFactory.make_tex_rect(s_ic, Vector2(s_ic_sz, s_ic_sz), true, 1.8))

	# Warm cumulative "days played together" copy (never resets or scolds; welcomes back warmly after a break!)
	var days_n: int = GameState.total_play_days
	var returning: bool = GameState.is_returning_after_break()
	var s_txt: String
	if is_ph_port and GameState.lang == "both":
		if days_n <= 0:
			s_txt = GameData.fmt_zh("一起玩吧", GameState.zh_script)
		elif returning:
			s_txt = GameData.fmt_zh("歡迎回來·%d天" % days_n, GameState.zh_script)
		else:
			s_txt = GameData.fmt_zh("已玩 %d 天" % days_n, GameState.zh_script)
	else:
		if days_n <= 0:
			s_txt = _app._t("first_play_today")
		elif returning:
			s_txt = _app._fmt_num("welcome_back_fmt", days_n)
		elif days_n == 1:
			s_txt = _app._t("played_day_one")
		else:
			s_txt = _app._fmt_num("streak_fmt", days_n)
	var s_fsz := 13 if is_ph_port else (14 if is_ph_land else 15)
	if GameState.lang == "both" and not is_ph_port and prof != "desktop":
		s_fsz = 12 if returning else 13
	var streak_lbl := UIFactory.make_label(s_txt, s_fsz, UIFactory.COL_INK)
	streak_lbl.name = "PlayDaysLabel"
	shb.add_child(streak_lbl)
	streak_pill.add_child(shb)
	top_bar.add_child(streak_pill)
	top_bar_controls.append(streak_pill)

	var title_txt: String = _app._t("app_title")
	if is_port:
		var top_spacer := Control.new()
		top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_bar.add_child(top_spacer)
	else:
		var title_mid := CenterContainer.new()
		title_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t_sz := 24 if is_ph_land else (30 if is_ipad_land else 36)
		if GameState.lang == "both":
			t_sz = 18 if is_ph_land else (22 if is_ipad_land else 28)
		title_mid.add_child(UIFactory.make_label(title_txt, t_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
		top_bar.add_child(title_mid)

	var util_sz := 40 if is_ph_port else (44 if is_ph_land else (48 if is_ipad_land else 52))
	var lang_w := 58 if is_ph_port else (64 if is_ph_land else (70 if is_ipad_land else 76))

	var btn_wardrobe := UIFactory.make_icon_circle_button("res://assets/felt/items/hat.png", "W", Color("#fbd6e8"), util_sz)
	btn_wardrobe.name = "BtnWardrobe"
	btn_wardrobe.pressed.connect(func():
		AudioMgr.sfx_pick()
		WardrobeGacha.open_wardrobe_modal(_app, func(): _app.show_screen("title", false))
	)
	top_bar.add_child(btn_wardrobe)
	top_bar_controls.append(btn_wardrobe)

	var btn_music := UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, util_sz)
	btn_music.name = "BtnMusic"
	btn_music.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	top_bar.add_child(btn_music)
	top_bar_controls.append(btn_music)

	var btn_lang := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 13 if is_ph_port else 15, util_sz)
	btn_lang.name = "BtnLang"
	btn_lang.custom_minimum_size = Vector2(lang_w, util_sz)
	btn_lang.pressed.connect(func(): AudioMgr.sfx_click(); GameState.cycle_lang())
	top_bar.add_child(btn_lang)
	top_bar_controls.append(btn_lang)

	var btn_set := UIFactory.make_icon_circle_button("res://assets/ui/gear.svg", "G", UIFactory.COL_CREAM, util_sz)
	btn_set.name = "BtnSettings"
	btn_set.pressed.connect(func():
		AudioMgr.sfx_click()
		if GameState.parent_gate:
			_app._open_parent_gate(func(): _app.show_screen("settings"))
		else:
			_app.show_screen("settings")
	)
	top_bar.add_child(btn_set)
	top_bar_controls.append(btn_set)

	if is_port:
		var port_title_sz := 30 if is_ph_port else 36
		if GameState.lang == "both":
			port_title_sz = 21 if is_ph_port else 26
		var title_lbl := UIFactory.make_label(title_txt, port_title_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root_vb.add_child(title_lbl)

	# --- 6 HANDCRAFTED 3D WOOL-FELT VILLAGE LANDMARKS IN 2 ROWS x 3 COLUMNS ---
	var village_stage := VBoxContainer.new()
	village_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	village_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	village_stage.add_theme_constant_override("separation", 3 if is_ph_land else 4)
	village_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vb.add_child(village_stage)

	# Prominent Hero Entry: Today's Little Adventure (今日小冒險 — 3 visual footprints, 1-tap start/resume!)
	village_stage.add_child(TodayAdventure.build_hub_hero_banner(_app))

	var lm_center := CenterContainer.new()
	lm_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lm_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lm_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(lm_center)

	var lm_grid := GridContainer.new()
	lm_grid.columns = 3
	var lm_sz := Vector2(206, 174)
	var lm_hsep := 24
	var lm_vsep := 8
	var lm_lbl_sz := 18
	var lm_badge_sz := 15
	match prof:
		"phone_port":
			lm_sz = Vector2(146, 146)
			lm_hsep = 10
			lm_vsep = 8
			lm_lbl_sz = 11 if GameState.lang == "both" else 14
			lm_badge_sz = 10 if GameState.lang == "both" else 12
		"ipad_port":
			lm_sz = Vector2(198, 172)
			lm_hsep = 14
			lm_vsep = 10
			lm_lbl_sz = 15 if GameState.lang == "both" else 17
			lm_badge_sz = 13 if GameState.lang == "both" else 14
		"ipad_land":
			lm_sz = Vector2(202, 148)
			lm_hsep = 20
			lm_vsep = 6
			lm_lbl_sz = 16
			lm_badge_sz = 13
		"phone_land":
			lm_sz = Vector2(166, 110)
			lm_hsep = 16
			lm_vsep = 4
			lm_lbl_sz = 14
			lm_badge_sz = 11
	lm_grid.add_theme_constant_override("h_separation", lm_hsep)
	lm_grid.add_theme_constant_override("v_separation", lm_vsep)
	lm_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lm_center.add_child(lm_grid)

	var lm_specs := [
		{
			"kind": "cottage",
			"label": _app._t("mode_daily"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.leave_adventure()
				GameState.mode = "play"
				open_playboard("topic", pt),
		},
		{
			"kind": "balloon",
			"label": _app._t("mode_practice"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.leave_adventure()
				GameState.mode = "practice"
				open_playboard("topic", pt),
		},
		{
			"kind": "treehouse",
			"label": _app._t("mode_find"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.leave_adventure()
				GameState.mode = "peekaboo" if GameState.mode == "peekaboo" else "find"
				open_playboard("room", pt),
		},
		{
			"kind": "memory",
			"label": _app._t("mode_memory"),
			"badge": "",
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.leave_adventure()
				GameState.mode = "memory"
				_app.show_screen("memory", true, pt),
		},
		{
			"kind": "jukebox",
			"label": _app._t("btn_songs"),
			"badge": GameState.music_progress(),
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.leave_adventure()
				_app.show_screen("music", true, pt),
		},
		{
			"kind": "quietbook",
			"label": _app._t("btn_stickers"),
			"badge": GameState.sticker_progress(),
			"cb": func(pt: Vector2):
				AudioMgr.sfx_pick()
				GameState.leave_adventure()
				_app.show_screen("stickers", true, pt),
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
		landmarks_by_kind[spec["kind"]] = lm

	# --- ALL 7 LIVING WOOL-FELT BUDDIES IN SAFE-LIFTED MEADOW ROW(S) ---
	var hint_sz := 15 if (is_ph_port or is_ph_land) else 17
	var hint_lbl := UIFactory.make_label(_app._t("village_hint"), hint_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(hint_lbl)

	# Extra dedicated bottom breathing space inside hub so even active buddy cushion + label stay far above iPad Safari bar
	var buddy_safe_wrap := MarginContainer.new()
	buddy_safe_wrap.add_theme_constant_override("margin_bottom", 8 if not is_ph_land else 4)
	buddy_safe_wrap.add_theme_constant_override("margin_top", 2)
	buddy_safe_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	village_stage.add_child(buddy_safe_wrap)

	var make_buddy_slot := func(a: Dictionary, active_sz: int, other_sz: int, lbl_font: int, lbl_min_h: int, row_slots: Array, row_lbls: Array) -> VBoxContainer:
		var is_active: bool = (a["id"] == GameState.animal_id)
		var slot := VBoxContainer.new()
		slot.name = "BuddySlot_" + str(a["id"])
		slot.alignment = BoxContainer.ALIGNMENT_END
		slot.add_theme_constant_override("separation", 3)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var sz := active_sz if is_active else other_sz
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(sz, sz)
		holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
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
			pup.play_hop()
			var bpos := pup.global_position + pup.size * 0.5
			_app._stage.burst_hearts(bpos, 8)
			_app._stage.burst_stars(bpos, 12, Color("#ffe066"))
			var switched: bool = (GameState.animal_id != str(cap_a["id"]))
			if switched:
				GameState.animal_id = cap_a["id"]
				GameState.save_all()
			AudioMgr.speak_bilingual("Hi! I'm %s!" % cap_a["en"], "哈囉！我是%s！" % cap_a["zh"])
			if switched:
				_pending_greet_id = cap_a["id"]
				_app.show_screen("title", false)
			else:
				_show_buddy_greet_badge(pup, cap_a)
		)
		holder.add_child(pup)

		# Uniform fixed-height label across ALL 7 buddies -> exact pixel baseline alignment!
		var name_col := Color("#9d4a0c") if is_active else UIFactory.COL_INK
		var nl := UIFactory.make_label(_app._tp(a["en"], a["zh"]), lbl_font, name_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		nl.name = "BuddyLabel_" + str(a["id"])
		nl.custom_minimum_size = Vector2(0, lbl_min_h)
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(nl)

		row_slots.append(slot)
		row_lbls.append(nl)
		buddy_slots.append(slot)

		if _pending_greet_id != "" and _pending_greet_id == str(a["id"]):
			_pending_greet_id = ""
			var cap_pup: FeltPuppets.FeltBuddy = pup
			var cap_ani: Dictionary = a
			_app.call_deferred("_hub_finish_deferred_greet", cap_pup, cap_ani)
		return slot

	if is_port:
		var buddies_vb := VBoxContainer.new()
		buddies_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		buddies_vb.add_theme_constant_override("separation", 3 if is_ph_port else 5)
		buddies_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		buddy_safe_wrap.add_child(buddies_vb)

		var b_act := 96 if is_ph_port else 118
		var b_oth := 84 if is_ph_port else 104
		var f_lbl := 13 if is_ph_port else 15
		if GameState.lang == "both":
			f_lbl = 11 if is_ph_port else 13
		var lbl_h := 22 if is_ph_port else 24
		var row_sep := 8 if is_ph_port else 14

		for slice_range in [[0, 4], [4, GameData.ANIMALS.size()]]:
			var brow := HBoxContainer.new()
			brow.alignment = BoxContainer.ALIGNMENT_CENTER
			brow.add_theme_constant_override("separation", row_sep)
			brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			buddies_vb.add_child(brow)
			var r_slots: Array = []
			var r_lbls: Array = []
			for idx in range(slice_range[0], mini(slice_range[1], GameData.ANIMALS.size())):
				brow.add_child(make_buddy_slot.call(GameData.ANIMALS[idx], b_act, b_oth, f_lbl, lbl_h, r_slots, r_lbls))
			buddy_rows.append(r_slots)
			buddy_labels_by_row.append(r_lbls)
	else:
		var buddy_row := HBoxContainer.new()
		buddy_row.alignment = BoxContainer.ALIGNMENT_CENTER
		buddy_row.add_theme_constant_override("separation", 6 if not is_ph_land else 4)
		buddy_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		buddy_safe_wrap.add_child(buddy_row)

		var b_act := 86 if is_ph_land else (114 if is_ipad_land else 138)
		var b_oth := 72 if is_ph_land else (94 if is_ipad_land else 110)
		var f_lbl := 12 if is_ph_land else (14 if is_ipad_land else 15)
		if GameState.lang == "both":
			f_lbl = 11 if is_ph_land else (12 if is_ipad_land else 13)
		var lbl_h := 22 if is_ph_land else 24
		var r_slots: Array = []
		var r_lbls: Array = []
		for a in GameData.ANIMALS:
			buddy_row.add_child(make_buddy_slot.call(a, b_act, b_oth, f_lbl, lbl_h, r_slots, r_lbls))
		buddy_rows.append(r_slots)
		buddy_labels_by_row.append(r_lbls)

func show_deferred_greet(pup: FeltPuppets.FeltBuddy, ani: Dictionary) -> void:
	if not is_instance_valid(pup):
		return
	pup.play_hop()
	_show_buddy_greet_badge(pup, ani)

func _show_buddy_greet_badge(pup: FeltPuppets.FeltBuddy, ani: Dictionary) -> void:
	if not is_instance_valid(pup):
		return
	var brect := pup.get_global_rect()
	var avoid: Array = [brect.grow(20.0)]
	var badge_origin := Vector2(brect.get_center().x, brect.position.y - 38.0)
	_app._stage.show_floating_badge(badge_origin, _app._tp(ani["en"], ani["zh"]), Color("#fff4c4"), UIFactory.COL_ORANGE, false, true, avoid)

# ==============================================================================
# FLOATING VISUAL TOY PLAYBOARD (Difficulty Banner + Topic / Room Picker)
# ==============================================================================
func open_playboard(kind: String, launch_origin: Vector2, animate_open: bool = true) -> void:
	_app._clear_modal()
	_app._active_playboard_kind = kind
	_app._active_playboard_origin = launch_origin
	_app._modal_layer.visible = true

	var prof: String = _app._layout_profile
	var is_port: bool = _app._is_portrait()
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (prof == "phone_land")
	var vp: Vector2 = _app.get_viewport_rect().size

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.54)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(center)

	var board_w := minf(896.0, vp.x - (18.0 if is_ph_port else 36.0))
	var max_port_h := (780.0 if kind == "topic" else 764.0) if is_ph_port else 824.0
	var max_land_h := 610.0 if prof == "desktop" else 576.0
	var board_h := minf(max_port_h, vp.y - (44.0 if is_ph_port else 56.0)) if is_port else minf(max_land_h, vp.y - (32.0 if is_ph_land else 44.0))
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

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var close_sz := 44 if (is_ph_port or is_ph_land) else 48
	var close_b := UIFactory.make_icon_circle_button("", "", Color("#f5e8d6"), close_sz)
	UIFactory.set_button_felt_icon(close_b, "close", 20 if is_ph_port else 22)
	close_b.pressed.connect(func(): AudioMgr.sfx_click(); _app._close_modal())
	hdr.add_child(close_b)

	var h_title: String = _app._t("where_look") if kind == "room" else _app._t("pick_topic")
	var tl := UIFactory.make_label(h_title, 21 if (is_ph_port or is_ph_land) else 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tl)

	var sym_sp := Control.new()
	sym_sp.custom_minimum_size = Vector2(close_sz, close_sz)
	hdr.add_child(sym_sp)

	# --- PROMINENT STITCHED DIFFICULTY BANNER (Easy / Medium / Advanced) ---
	var lvl_banner := PanelContainer.new()
	lvl_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ban_pad_x := 10 if is_ph_port else 14
	var ban_pad_y := 8 if (is_ph_port or is_ph_land) else 10
	lvl_banner.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff1cc"), 24, 3, Color("#e3a84f"), 5, ban_pad_x, ban_pad_y, 5))
	UIFactory.add_stitch_to_panel(lvl_banner, Color("#f7dfaa"), 24)
	vb.add_child(lvl_banner)

	var lvl_box := HBoxContainer.new()
	lvl_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvl_box.alignment = BoxContainer.ALIGNMENT_CENTER
	lvl_box.add_theme_constant_override("separation", 8 if is_ph_port else 12)
	lvl_banner.add_child(lvl_box)

	var is_room := (kind == "room")
	var lvl_defs := [
		[1, _app._t("lvl1_name"), Color("#8ae6a6"), Color("#dcf7e4")],
		[2, _app._t("lvl2_name"), Color("#ffd55a"), Color("#fff3c9")],
		[3, _app._t("lvl3_name"), Color("#ff9dc4"), Color("#ffe0ed")],
	]
	var base_lv_font := 16 if (is_ph_port or is_ph_land) else 19
	var lv_star_sz := 16 if (is_ph_port or is_ph_land) else 20
	var lv_h := 56.0 if is_ph_port else (50.0 if is_ph_land else 62.0)
	var est_btn_inner_w := maxf(84.0, (board_w - float(b_pad_x * 2) - float(ban_pad_x * 2) - (16.0 if is_ph_port else 24.0)) / 3.0 - 24.0)

	for ld in lvl_defs:
		var lv_num: int = ld[0]
		var lv_name: String = ld[1]
		var is_sel: bool = (GameState.level == lv_num)
		var bg_col: Color = ld[2] if is_sel else ld[3]
		var rim_col: Color = Color("#d96b18") if is_sel else Color("#d8c2a6")
		var lb := Button.new()
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.custom_minimum_size = Vector2(0.0, lv_h)
		UIFactory.style_button(lb, bg_col, 24, rim_col, base_lv_font, 6 if is_sel else 3, true)

		var use_fsz := base_lv_font
		var f := lb.get_theme_font("font")
		if f:
			while use_fsz > 11 and f.get_string_size(lv_name, HORIZONTAL_ALIGNMENT_LEFT, -1, use_fsz).x > est_btn_inner_w:
				use_fsz -= 1

		var lvb := VBoxContainer.new()
		lvb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lvb.offset_left = 6
		lvb.offset_right = -6
		lvb.offset_top = 4
		lvb.offset_bottom = -6
		lvb.alignment = BoxContainer.ALIGNMENT_CENTER
		lvb.add_theme_constant_override("separation", 1)
		lvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lb.add_child(lvb)

		var star_cc := CenterContainer.new()
		star_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var stars := UIFactory.make_star_cluster(lv_num, lv_star_sz)
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		star_cc.add_child(stars)
		lvb.add_child(star_cc)

		var llbl := UIFactory.make_label(lv_name, use_fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false)
		llbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lvb.add_child(llbl)

		lb.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.level = lv_num
			open_playboard(kind, launch_origin, false)
		)
		lvl_box.add_child(lb)

		if is_sel and not animate_open:
			lb.pivot_offset = Vector2(80, lv_h * 0.5)
			lb.scale = Vector2(1.07, 1.07)
			lb.create_tween().tween_property(lb, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	if is_room:
		var sub_banner := PanelContainer.new()
		sub_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sub_banner.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#edf7fc"), 22, 3, Color("#9bc6df"), 4, ban_pad_x, 6 if (is_ph_port or is_ph_land) else 8, 4))
		UIFactory.add_stitch_to_panel(sub_banner, Color("#d7ecf7"), 22)
		vb.add_child(sub_banner)

		var sub_box := HBoxContainer.new()
		sub_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sub_box.alignment = BoxContainer.ALIGNMENT_CENTER
		sub_box.add_theme_constant_override("separation", 6 if is_ph_port else 10)
		sub_banner.add_child(sub_box)

		var sub_defs := [
			["SubMode_day", _app._t("find_sub_day"), "res://assets/felt/ui/magnifier.png", (GameState.mode == "find" and not GameState.find_flashlight), "find", false],
			["SubMode_flashlight", _app._t("find_sub_flashlight"), "res://assets/felt/covers/flashlight.png", (GameState.mode == "find" and GameState.find_flashlight), "find", true],
			["SubMode_peekaboo", _app._t("find_sub_peekaboo"), "res://assets/felt/covers/curtain.png", (GameState.mode == "peekaboo"), "peekaboo", false],
		]
		var sub_h := 48.0 if is_ph_port else (44.0 if is_ph_land else 54.0)
		var sub_ic := 22 if is_ph_port else (24 if is_ph_land else 28)
		var base_sub_font := 14 if (is_ph_port or is_ph_land) else 16
		var est_sub_txt_w := maxf(68.0, (board_w - float(b_pad_x * 2) - float(ban_pad_x * 2) - (12.0 if is_ph_port else 20.0)) / 3.0 - float(sub_ic) - 22.0)

		for sd in sub_defs:
			var s_name: String = sd[0]
			var s_txt: String = sd[1]
			var s_icon: String = sd[2]
			var is_sel_sub: bool = bool(sd[3])
			var target_mode: String = sd[4]
			var target_fl: bool = bool(sd[5])
			var sb := Button.new()
			sb.name = s_name
			sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sb.custom_minimum_size = Vector2(0.0, sub_h)
			var s_bg := UIFactory.COL_YELLOW if is_sel_sub else Color("#fffaf0")
			var s_rim := Color("#d96b18") if is_sel_sub else Color("#d8c2a6")
			UIFactory.style_button(sb, s_bg, 22, s_rim, base_sub_font, 6 if is_sel_sub else 3, true)

			var use_sfsz := base_sub_font
			var sf := sb.get_theme_font("font")
			if sf:
				while use_sfsz > 10 and sf.get_string_size(s_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, use_sfsz).x > est_sub_txt_w:
					use_sfsz -= 1

			var shb := HBoxContainer.new()
			shb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			shb.offset_left = 6
			shb.offset_right = -6
			shb.offset_top = 2
			shb.offset_bottom = -4
			shb.alignment = BoxContainer.ALIGNMENT_CENTER
			shb.add_theme_constant_override("separation", 4 if is_ph_port else 6)
			shb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sb.add_child(shb)

			var sic := UIFactory.make_tex_rect(s_icon, Vector2(sub_ic, sub_ic))
			sic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shb.add_child(sic)

			var slbl := UIFactory.make_label(s_txt, use_sfsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false)
			if sf and sf.get_string_size(s_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, use_sfsz).x > est_sub_txt_w:
				slbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				slbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shb.add_child(slbl)

			sb.pressed.connect(func():
				AudioMgr.sfx_pick()
				GameState.mode = target_mode
				GameState.find_flashlight = target_fl
				open_playboard(kind, launch_origin, false)
			)
			sub_box.add_child(sb)

			if is_sel_sub and not animate_open:
				sb.pivot_offset = Vector2(est_sub_txt_w * 0.5 + 20.0, sub_h * 0.5)
				sb.scale = Vector2(1.06, 1.06)
				sb.create_tween().tween_property(sb, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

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
	match prof:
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
			var card := _make_playboard_tile(s["icon"], _app._tp(s["en"], s["zh"]), s["color"], tile_sz, tile_ic, tile_font)
			var sid: String = s["id"]
			card.pressed.connect(func():
				AudioMgr.sfx_pick()
				GameState.scene_id = sid
				_app._close_modal()
				_app._begin_session(launch_origin)
			)
			grid.add_child(card)
	else:
		for c in GameData.CATEGORIES:
			var card := _make_playboard_tile(c["icon"], _app._tp(c["en"], c["zh"]), c["color"], tile_sz, tile_ic, tile_font)
			var cid: String = c["id"]
			card.pressed.connect(func():
				AudioMgr.sfx_pick()
				GameState.category_id = cid
				_app._close_modal()
				_app._begin_session(launch_origin)
			)
			grid.add_child(card)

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


class ActiveBuddyRing extends Control:
	# Soft breathing wool-plush active cushion seated cleanly ABOVE the buddy's name label!
	var _tex: TextureRect

	func _ready() -> void:
		_tex = TextureRect.new()
		_tex.name = "ActiveCushionTex"
		_tex.texture = UIFactory.load_tex("res://assets/felt/ui/active_cushion.png")
		_tex.material = UIFactory.make_plush_item_mat()
		_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tex.anchor_left = 0.02
		_tex.anchor_right = 0.98
		_tex.anchor_top = 0.70
		_tex.anchor_bottom = 0.99
		_tex.offset_left = 0
		_tex.offset_right = 0
		_tex.offset_top = 0
		_tex.offset_bottom = 0
		add_child(_tex)
		_tex.resized.connect(_sync_pivot)
		call_deferred("_sync_pivot")
		var tw := _tex.create_tween().set_loops()
		tw.tween_property(_tex, "scale", Vector2(1.045, 1.045), 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(_tex, "scale", Vector2(0.975, 0.975), 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	func _sync_pivot() -> void:
		if is_instance_valid(_tex):
			_tex.pivot_offset = _tex.size * 0.5
