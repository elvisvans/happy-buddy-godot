class_name RewardsAndSettingsScreen
extends RefCounted

# Music Dance Party, Quiet-Book Sticker Canvas & Flip Album, Celebration Gift Box, Settings & 1-2-3 Parent Gate

const DISC_COLORS := [
	Color("#ff8fa3"), Color("#ffd166"), Color("#72d6c9"), Color("#7ec4f8"),
	Color("#b99cf8"), Color("#ffa566"), Color("#9ee088"), Color("#f794c4"),
	Color("#75b8e8"), Color("#f2c263"), Color("#8ed9a4"), Color("#d69af2"),
	Color("#ff9b82"), Color("#80d4e6"),
]

var _app: Control
var party_buddies: Array = []
var party_player: ToyWidgets.FeltRecordPlayer
var party_note_timer: float = 0.0
var sticker_tab: String = "canvas"
var sticker_book_idx: int = 0
var settings_tab: String = "settings" # "settings" | "progress"
var vocab_tab: String = "zh" # "zh" | "en"

func _init(app: Control) -> void:
	_app = app

func clear_refs() -> void:
	party_buddies.clear()
	party_player = null

func tick_music_notes(delta: float) -> void:
	if _app._current_screen == "music" and AudioMgr.music_on and is_instance_valid(party_player):
		party_note_timer += delta
		if party_note_timer >= 0.42:
			party_note_timer = 0.0
			var spk_origin := party_player.global_position + Vector2(party_player.size.x * 0.80, party_player.size.y * 0.36)
			_app._stage.emit_music_note(spk_origin)

# ==============================================================================
# 1. 7-BUDDY DANCE PARTY & SPINNING WOOL-FELT RECORD PLAYER
# ==============================================================================
func build_music_party_screen(host: Control) -> void:
	party_buddies.clear()
	var prof: String = _app._layout_profile
	var is_port: bool = _app._is_portrait()
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (prof == "phone_land")
	var is_ipad_land: bool = (prof == "ipad_land")

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 6 if is_ph_land else 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8 if is_ph_port else 12)
	vb.add_child(hdr)
	var b_back := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 48 if (is_ph_port or is_ph_land) else 58)
	b_back.pressed.connect(func(): AudioMgr.sfx_click(); _app.show_screen("title"))
	hdr.add_child(b_back)

	var mid_h := VBoxContainer.new()
	mid_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_h.add_child(UIFactory.make_label(_app._t("dance_party_title"), 22 if is_ph_port else (24 if is_ph_land else 30), UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	mid_h.add_child(UIFactory.make_label(_app._t("dance_party_hint"), 14 if (is_ph_port or is_ph_land) else 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	hdr.add_child(mid_h)

	var prog := PanelContainer.new()
	prog.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_YELLOW, 20, 2, UIFactory.COL_ORANGE, 3, 12 if is_ph_port else 14, 6, 3))
	prog.add_child(UIFactory.make_label(GameState.music_progress(), 16 if is_ph_port else 18, UIFactory.COL_INK))
	hdr.add_child(prog)

	var make_party_pup := func(a: Dictionary, psz: Vector2) -> FeltPuppets.FeltBuddy:
		var pup := FeltPuppets.FeltBuddy.new()
		pup.custom_minimum_size = psz
		pup.size_flags_vertical = Control.SIZE_SHRINK_END
		pup.setup(a["id"], "happy", true, true, "wood")
		pup.set_dance_mode(AudioMgr.music_on)
		var cap_a: Dictionary = a
		pup.tapped.connect(func():
			AudioMgr.sfx_star()
			pup.play_hop()
			var brect := pup.get_global_rect()
			var bpos := brect.get_center()
			_app._stage.burst_hearts(bpos, 8)
			_app._stage.burst_stars(bpos, 12, Color("#ffe066"))
			_app._stage.show_floating_badge(Vector2(bpos.x, brect.position.y - 36.0), _app._tp(cap_a["en"], cap_a["zh"]), Color("#fff4c4"), UIFactory.COL_ORANGE, false, true, [brect.grow(18.0)])
		)
		party_buddies.append(pup)
		return pup

	if is_port:
		var stage_vb := VBoxContainer.new()
		stage_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		stage_vb.add_theme_constant_override("separation", 4)
		stage_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stage_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(stage_vb)

		var psz := Vector2(102, 110) if is_ph_port else Vector2(134, 142)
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

		var psz := Vector2(94, 100) if is_ph_land else (Vector2(112, 124) if is_ipad_land else Vector2(128, 144))
		for a in GameData.ANIMALS:
			stage_hb.add_child(make_party_pup.call(a, psz))

	var rec_center := CenterContainer.new()
	vb.add_child(rec_center)

	var rec_sz := Vector2(360, 206)
	match prof:
		"phone_port":
			rec_sz = Vector2(350, 192)
		"ipad_port":
			rec_sz = Vector2(376, 214)
		"ipad_land":
			rec_sz = Vector2(332, 186)
		"phone_land":
			rec_sz = Vector2(292, 148)
	party_player = ToyWidgets.FeltRecordPlayer.new()
	party_player.custom_minimum_size = rec_sz
	party_player.toggle_play_pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.toggle_music()
	)
	rec_center.add_child(party_player)

	var crate := PanelContainer.new()
	crate.custom_minimum_size = Vector2(0, 152 if is_ph_land else 182)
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
		disc.title_str = _app._tp(tr["en"], tr["zh"]) if unlocked else _app._t("locked")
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
				party_player.set_state(true, cap_col, _app._tp(cap_tr["en"], cap_tr["zh"]))
		)
		disc_row.add_child(disc)

	sync_music_party_visuals()

func sync_music_party_visuals() -> void:
	for pup in party_buddies:
		if is_instance_valid(pup):
			pup.set_dance_mode(AudioMgr.music_on)
	if is_instance_valid(party_player):
		var col := DISC_COLORS[0]
		var title := ""
		var all_tracks := GameData.all_music()
		for i in range(all_tracks.size()):
			if all_tracks[i]["id"] == AudioMgr.current_track_id:
				col = DISC_COLORS[i % DISC_COLORS.size()]
				title = _app._tp(all_tracks[i]["en"], all_tracks[i]["zh"])
				break
		party_player.set_state(AudioMgr.music_on, col, title)

# ==============================================================================
# 2. INTERACTIVE QUIET-BOOK STICKER CANVAS + 3-BOOK FLIP ALBUM
# ==============================================================================
func build_quiet_book_screen(host: Control) -> void:
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (_app._layout_profile == "phone_land")
	var in_adv_step3: bool = GameState.is_adventure_active() and GameState.adventure_step == 3

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 6 if (is_ph_port or is_ph_land) else 10)
	host.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10 if is_ph_port else 12)
	vb.add_child(hdr)

	var b_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 48 if (is_ph_port or is_ph_land) else 58)
	b_home.name = "BtnStickersHome"
	b_home.pressed.connect(func():
		AudioMgr.sfx_click()
		if GameState.is_adventure_active():
			GameState.leave_adventure()
		_app.show_screen("title")
	)
	hdr.add_child(b_home)

	if in_adv_step3:
		var adv := GameState.ensure_today_adventure()
		var fp_center := CenterContainer.new()
		fp_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr.add_child(fp_center)
		var fps := TodayAdventure.AdventureFootprints.new()
		fps.name = "CanvasAdventureFootprints"
		fps.configure(
			3,
			bool(adv.get("step1_done", false)),
			bool(adv.get("step2_done", false)),
			bool(adv.get("step3_done", false)),
			is_ph_port or is_ph_land
		)
		fp_center.add_child(fps)

		var buddy_sp := Control.new()
		buddy_sp.custom_minimum_size = Vector2(48 if (is_ph_port or is_ph_land) else 58, 48 if (is_ph_port or is_ph_land) else 58)
		hdr.add_child(buddy_sp)

		_build_adventure_step3_canvas(vb, host)
		return

	var tabs := HBoxContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 10 if is_ph_port else 12)

	var tab_fsz := 16 if is_ph_port else 19
	var tab_h := 46 if (is_ph_port or is_ph_land) else 52
	var t_canvas := UIFactory.make_pill_button(_app._t("quiet_book_play"), UIFactory.COL_YELLOW if sticker_tab == "canvas" else UIFactory.COL_CREAM, "res://assets/ui/sparkles.svg", tab_fsz, tab_h)
	t_canvas.pressed.connect(func(): AudioMgr.sfx_click(); sticker_tab = "canvas"; _app.show_screen("stickers", false))
	tabs.add_child(t_canvas)

	var t_album := UIFactory.make_pill_button(_app._t("quiet_book_album"), UIFactory.COL_YELLOW if sticker_tab == "album" else UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", tab_fsz, tab_h)
	t_album.pressed.connect(func(): AudioMgr.sfx_click(); sticker_tab = "album"; _app.show_screen("stickers", false))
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

	if sticker_tab == "canvas":
		_build_sticker_play_canvas(vb)
	else:
		_build_sticker_flip_album(vb)

func _build_adventure_step3_canvas(parent_vb: VBoxContainer, host: Control) -> void:
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (_app._layout_profile == "phone_land")
	var adv := GameState.ensure_today_adventure()
	var theme := GameState.get_today_adventure_theme()
	var picked_sid: String = str(adv.get("picked_sticker_id", ""))

	# Warm Step-3 gentle prompt pill (zero score, zero timer; bounded horizontal width so it NEVER collapses vertically!)
	var p_cc := CenterContainer.new()
	p_cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_vb.add_child(p_cc)
	var p_pill := PanelContainer.new()
	p_pill.name = "AdventureStep3PromptPill"
	p_pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff5d6"), 22, 2, UIFactory.COL_ORANGE, 3, 18, 7, 3))
	var p_fsz := 14 if (is_ph_port or is_ph_land) else 18
	var p_txt: String = _app._t("adv_step3_prompt")
	var p_lbl := UIFactory.make_label(p_txt, p_fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false)
	var max_pill_w := minf(760.0, maxf(240.0, _app.get_viewport_rect().size.x - 68.0))
	var pf := p_lbl.get_theme_font("font")
	var text_w := pf.get_string_size(p_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, p_fsz).x if pf else float(p_txt.length()) * float(p_fsz)
	if text_w > max_pill_w:
		p_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_lbl.custom_minimum_size = Vector2(max_pill_w, 0.0)
	p_pill.add_child(p_lbl)
	p_cc.add_child(p_pill)

	# Existing Quiet-Book Canvas with placed stickers!
	var canvas := Control.new()
	canvas.name = "AdventureStickerCanvas"
	canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_vb.add_child(canvas)

	var frame := QuietBookCanvasFrame.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(frame)

	_app.call_deferred("_rewards_populate_placed_stickers", canvas)

	# Big warm Say Goodnight button once the child picks & places a theme sticker!
	if picked_sid != "":
		var gn_btn := UIFactory.make_pill_button(_app._t("adv_goodnight_btn"), Color("#ffe699"), "res://assets/felt/items/moon.png", 18 if is_ph_port else 21, 56)
		gn_btn.name = "BtnAdventureGoodnight"
		gn_btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		gn_btn.offset_left = -150
		gn_btn.offset_right = 150
		gn_btn.offset_top = -68
		gn_btn.offset_bottom = -8
		gn_btn.z_index = 25
		gn_btn.pressed.connect(func():
			AudioMgr.sfx_celebrate()
			AudioMgr.sfx_star()
			GameState.complete_adventure_step(3)
			_show_adventure_goodnight_view(host)
		)
		canvas.add_child(gn_btn)

	# Visible 2-3 theme sticker picker tray (child sees the actual stickers & picks one to decorate!)
	var tray := PanelContainer.new()
	tray.name = "AdvThemeStickerTray"
	tray.custom_minimum_size = Vector2(0, 122 if is_ph_land else 138)
	tray.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.97, 0.91, 0.94), 26, 3, UIFactory.COL_ORANGE, 5, 14, 10, 5))
	UIFactory.add_stitch_to_panel(tray, Color("#fcf4e6"), 26)
	parent_vb.add_child(tray)

	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 10 if is_ph_port else 18)
	tray.add_child(srow)

	var theme_sids: Array = theme.get("stickers", ["base-sun", "base-flower", "base-rainbow"])
	var card_w := 130 if is_ph_port else 160
	var card_h := 102 if is_ph_land else 116
	for idx in range(mini(3, theme_sids.size())):
		var sid := str(theme_sids[idx])
		var st := GameData.get_sticker(sid)
		if st.is_empty():
			continue
		var is_picked := (picked_sid == sid)
		var b := Button.new()
		b.name = "AdvThemeSticker_%d" % idx
		b.set_meta("sticker_id", sid)
		b.custom_minimum_size = Vector2(card_w, card_h)
		UIFactory.style_button(b, Color("#fff2b8") if is_picked else Color("#fffaf0"), 22, UIFactory.COL_ORANGE if is_picked else Color("#e2c29c"), 14, 6 if is_picked else 4, true)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 6; cv.offset_right = -6; cv.offset_top = 6; cv.offset_bottom = -6
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 2)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(cv)

		var ic := CenterContainer.new()
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var is_felt_st := str(st["src"]).begins_with("res://assets/felt/")
		ic.add_child(UIFactory.make_tex_rect(st["src"], Vector2(68, 62) if is_felt_st else Vector2(88, 64), is_felt_st))
		cv.add_child(ic)

		var nl := UIFactory.make_label(_app._tp(str(st["en"]), str(st["zh"])), 13 if is_ph_port else 14, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nl)

		var cap_st: Dictionary = st
		b.pressed.connect(func():
			AudioMgr.sfx_cottage_place()
			GameState.set_adventure_picked_sticker(str(cap_st["id"]))
			var placed_ok := GameState.add_placed_sticker(str(cap_st["id"]), randf_range(0.24, 0.76), randf_range(0.22, 0.62))
			if not placed_ok:
				_app._stage.show_floating_badge(b.global_position + Vector2(b.size.x * 0.5, -28.0), _app._t("canvas_full"), Color("#fff0e4"), Color("#e89a72"), false)
			_app._stage.burst_stars(b.global_position + b.size * 0.5, 16, Color("#ffe066"))
			_app._stage.burst_hearts(b.global_position + b.size * 0.5, 8)
			AudioMgr.speak_bilingual(str(cap_st["en"]) + "! Tap goodnight when you're ready!", str(cap_st["zh"]) + "！佈置好就可以跟夥伴道晚安囉！")
			_app.show_screen("stickers", false)
		)
		srow.add_child(b)

	if picked_sid == "":
		AudioMgr.speak_bilingual("Pick a sticker to decorate your meadow!", "挑一張喜歡的貼紙佈置草地吧！")

func _show_adventure_goodnight_view(host: Control) -> void:
	if not is_instance_valid(host):
		return
	for ch in host.get_children():
		ch.queue_free()

	_app._stage.set_night_mood(true)
	_app._stage.burst_stars(_app.get_viewport_rect().size * 0.5, 24, Color("#ffe066"))

	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (_app._layout_profile == "phone_land")

	var center := CenterContainer.new()
	center.name = "AdventureGoodnightView"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(center)

	var card := PanelContainer.new()
	card.name = "AdventureGoodnightCard"
	var cw := minf(620.0, _app.get_viewport_rect().size.x - 28.0)
	card.custom_minimum_size = Vector2(cw, 0)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff8e6"), 34, 4, Color("#e8b85a"), 10, 22, 18, 8))
	UIFactory.add_stitch_to_panel(card, Color("#fff8e6"), 34)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8 if is_ph_land else 12)
	card.add_child(vb)

	# All 3 footprints lit complete (3/3)!
	var fp_cc := CenterContainer.new()
	vb.add_child(fp_cc)
	var fps := TodayAdventure.AdventureFootprints.new()
	fps.name = "GoodnightAdventureFootprints"
	fps.configure(0, true, true, true, is_ph_port or is_ph_land)
	fp_cc.add_child(fps)

	# Cozy sleepy Buddy + moon emblem
	var b_row := HBoxContainer.new()
	b_row.alignment = BoxContainer.ALIGNMENT_CENTER
	b_row.add_theme_constant_override("separation", 12)
	vb.add_child(b_row)

	var buddy := FeltPuppets.FeltBuddy.new()
	buddy.custom_minimum_size = Vector2(128, 124) if is_ph_land else Vector2(158, 154)
	buddy.setup(GameState.animal_id, "sleepy", true, true, "grass")
	b_row.add_child(buddy)

	var moon_ic := UIFactory.make_tex_rect("res://assets/felt/items/moon.png", Vector2(72, 72) if is_ph_land else Vector2(88, 88), true)
	b_row.add_child(moon_ic)

	vb.add_child(UIFactory.make_label(_app._t("adv_goodnight_title"), 22 if (is_ph_port or is_ph_land) else 28, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true))

	var ani := GameData.get_animal(GameState.animal_id)
	var sub_en := GameData.t("adv_goodnight_sub", "en", GameState.zh_script).replace("{name}", str(ani["en"]))
	var sub_zh := GameData.t("adv_goodnight_sub", "zh", GameState.zh_script).replace("{name}", str(ani["zh"]))
	vb.add_child(UIFactory.make_label(_app._tp(sub_en, sub_zh), 16 if (is_ph_port or is_ph_land) else 19, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true))

	var b_home := UIFactory.make_pill_button(_app._t("adv_goodnight_home"), UIFactory.COL_YELLOW, "res://assets/ui/home.svg", 19 if is_ph_port else 21, 56)
	b_home.name = "BtnGoodnightHome"
	b_home.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.leave_adventure()
		_app.show_screen("title")
	)
	var hcc := CenterContainer.new()
	hcc.add_child(b_home)
	vb.add_child(hcc)

	AudioMgr.speak_bilingual(sub_en, sub_zh)

func _build_sticker_play_canvas(parent_vb: VBoxContainer) -> void:
	var canvas := Control.new()
	canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_vb.add_child(canvas)

	var frame := QuietBookCanvasFrame.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(frame)

	if GameState.placed_stickers.is_empty():
		var half_tip := minf(300.0, _app.get_viewport_rect().size.x * 0.44)
		var tip := UIFactory.make_label(_app._t("canvas_empty"), 20 if _app._is_phone_port() else 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
		tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		tip.offset_left = -half_tip
		tip.offset_right = half_tip
		tip.offset_top = -36
		tip.offset_bottom = 36
		tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(tip)
	else:
		var b_clr := UIFactory.make_pill_button(_app._t("canvas_clear"), Color("#fad8dc"), "", 15, 42)
		b_clr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		b_clr.offset_left = -126
		b_clr.offset_top = 10
		b_clr.offset_right = -12
		b_clr.offset_bottom = 52
		b_clr.pressed.connect(func():
			AudioMgr.sfx_click()
			GameState.clear_placed_stickers()
			_app.show_screen("stickers", false)
		)
		canvas.add_child(b_clr)

	_app.call_deferred("_rewards_populate_placed_stickers", canvas)

	var tray := PanelContainer.new()
	tray.custom_minimum_size = Vector2(0, 118 if _app._layout_profile == "phone_land" else 124)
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
		var empty_w := minf(880.0, maxf(260.0, _app.get_viewport_rect().size.x - 64.0))
		var empty_lbl := UIFactory.make_label(_app._t("sticker_hint"), 17 if _app._is_phone_port() else 19, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_lbl.custom_minimum_size = Vector2(empty_w, 84)
		srow.add_child(empty_lbl)
	else:
		for st in unlocked_list:
			var b := Button.new()
			b.name = "TraySticker_" + str(st["id"])
			b.custom_minimum_size = Vector2(106, 92)
			UIFactory.style_button(b, Color("#fffaf0"), 18, Color("#e2c29c"), 14, 4, false)
			var is_felt_st := str(st["src"]).begins_with("res://assets/felt/")
			var img := UIFactory.make_tex_rect(st["src"], Vector2(78, 72) if is_felt_st else Vector2(88, 74), is_felt_st)
			img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			var iw := 39 if is_felt_st else 44
			var ih := 36 if is_felt_st else 37
			img.offset_left = -iw
			img.offset_right = iw
			img.offset_top = -ih
			img.offset_bottom = ih
			b.add_child(img)
			var cap_st: Dictionary = st
			b.pressed.connect(func():
				var added := GameState.add_placed_sticker(cap_st["id"], randf_range(0.22, 0.78), randf_range(0.24, 0.72))
				if added:
					AudioMgr.sfx_cottage_place()
					AudioMgr.speak_bilingual(cap_st["en"] + "!", cap_st["zh"] + "！")
					_app.show_screen("stickers", false)
				else:
					AudioMgr.sfx_boing()
					_app._stage.show_floating_badge(b.global_position + Vector2(b.size.x * 0.5, -28.0), _app._t("canvas_full"), Color("#fff0e4"), Color("#e89a72"), false)
			)
			srow.add_child(b)

func populate_placed_stickers(canvas: Control) -> void:
	if not is_instance_valid(canvas):
		return
	var csz := canvas.size
	if csz.x < 100.0:
		csz = Vector2(_app.get_viewport_rect().size.x - 32.0, _app.get_viewport_rect().size.y - 240.0)
	var st_sz := Vector2(124, 96) if _app._is_phone_port() else Vector2(152, 118)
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
			_app._stage.burst_hearts(gpos, 7)
			_app._stage.burst_stars(gpos, 12, Color("#ffe066"))
			AudioMgr.speak_bilingual(sdef["en"] + "!", sdef["zh"] + "！")
		)
		canvas.add_child(ps)

func _build_sticker_flip_album(parent_vb: VBoxContainer) -> void:
	var is_ph_port: bool = _app._is_phone_port()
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

	var books := GameData.all_sticker_books()
	for i in range(books.size()):
		var bk: Dictionary = books[i]
		var is_sel := (i == sticker_book_idx)
		var bt := UIFactory.make_pill_button(_app._tp(bk["en"], bk["zh"]), UIFactory.COL_PINK if is_sel else UIFactory.COL_CREAM, "", 15 if is_ph_port else 17, 44 if is_ph_port else 46)
		bt.name = "StickerBookTab_%d" % i
		var ci: int = i
		bt.pressed.connect(func(): AudioMgr.sfx_click(); sticker_book_idx = ci; _app.show_screen("stickers", false))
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

	var cur_book: Dictionary = books[clampi(sticker_book_idx, 0, books.size() - 1)]
	for st in cur_book["stickers"]:
		var unlocked := GameState.is_sticker_unlocked(st["id"])
		var card := Button.new()
		card.name = "AlbumSticker_" + str(st["id"])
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
			var is_felt_st := str(st["src"]).begins_with("res://assets/felt/")
			ic.add_child(UIFactory.make_tex_rect(st["src"], Vector2(94, 94) if is_felt_st else Vector2(134, 94), is_felt_st))
		else:
			var lock_img := UIFactory.make_tex_rect("res://assets/ui/lock.svg", Vector2(52, 52), true, 2.5)
			lock_img.modulate = Color(1, 1, 1, 0.65)
			ic.add_child(lock_img)
		cv.add_child(ic)

		var nl := UIFactory.make_label(_app._tp(st["en"], st["zh"]) if unlocked else "???", 16, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nl)

		if unlocked:
			var cap_st: Dictionary = st
			card.pressed.connect(func(): AudioMgr.sfx_star(); _open_sticker_viewer(cap_st))
		else:
			card.pressed.connect(func(): AudioMgr.sfx_click())
		grid.add_child(card)

func _open_sticker_viewer(st: Dictionary) -> void:
	_app._clear_modal()
	_app._modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(center)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 32, 4, UIFactory.COL_YELLOW, 10, 28, 24, 6))
	UIFactory.add_stitch_to_panel(card, UIFactory.COL_CREAM, 32)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var vp: Vector2 = _app.get_viewport_rect().size
	var img_w := minf(520.0, maxf(240.0, vp.x - 88.0))
	var img_h := minf(340.0, img_w * 0.654)
	vb.add_child(UIFactory.make_tex_rect(st["src"], Vector2(img_w, img_h)))
	vb.add_child(UIFactory.make_label(_app._tp(st["en"], st["zh"]), 24 if _app._is_phone_port() else 28, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true))

	var close_btn := UIFactory.make_pill_button(_app._t("close"), UIFactory.COL_YELLOW, "", 22, 58)
	close_btn.custom_minimum_size = Vector2(180, 58)
	close_btn.pressed.connect(func(): AudioMgr.sfx_click(); _app._close_modal())
	var cc := CenterContainer.new()
	cc.add_child(close_btn)
	vb.add_child(cc)

	_app._stage.burst_stars(vp * 0.5, 22, Color("#ffe066"))
	AudioMgr.speak_bilingual(st["en"] + "!", st["zh"] + "！")

# ==============================================================================
# 3. CELEBRATION SCREEN (Self-Pick Visible Gift Choices — No Random Gacha!)
# ==============================================================================
func _build_claimed_reward_card(reward_holder: Control, claimed_reward: Dictionary, buddy: FeltPuppets.FeltBuddy, animate: bool) -> PanelContainer:
	for ch in reward_holder.get_children():
		ch.queue_free()

	var card := PanelContainer.new()
	card.name = "PickedRewardCard"
	card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff8db"), 28, 3, UIFactory.COL_ORANGE, 7, 26, 14, 6))
	UIFactory.add_stitch_to_panel(card, Color("#fff8db"), 28)
	reward_holder.add_child(card)

	var rvb := VBoxContainer.new()
	rvb.alignment = BoxContainer.ALIGNMENT_CENTER
	rvb.add_theme_constant_override("separation", 8)
	card.add_child(rvb)

	var it: Dictionary = claimed_reward.get("item", {})
	var rtype: String = str(claimed_reward.get("type", ""))
	if rtype == "sticker":
		rvb.add_child(UIFactory.make_label(_app._t("new_sticker"), 21, Color("#cf601d")))
		var rc := CenterContainer.new()
		var is_felt_st := str(it.get("src", "")).begins_with("res://assets/felt/")
		rc.add_child(UIFactory.make_tex_rect(str(it.get("src", "")), Vector2(116, 110) if is_felt_st else Vector2(158, 114), is_felt_st))
		rvb.add_child(rc)
		rvb.add_child(UIFactory.make_label(_app._tp(str(it.get("en", "")), str(it.get("zh", ""))), 20, UIFactory.COL_INK))
		var stick_btn := UIFactory.make_pill_button(_app._t("btn_stick_now"), UIFactory.COL_YELLOW, "res://assets/ui/sparkles.svg", 17, 44)
		stick_btn.name = "BtnStickNow"
		stick_btn.pressed.connect(func():
			AudioMgr.sfx_pick()
			sticker_tab = "canvas"
			_app.show_screen("stickers")
		)
		var scc := CenterContainer.new()
		scc.add_child(stick_btn)
		rvb.add_child(scc)
	elif rtype == "accessory":
		rvb.add_child(UIFactory.make_label(_app._t("new_accessory"), 21, Color("#cf601d")))
		var rc := CenterContainer.new()
		rc.add_child(UIFactory.make_tex_rect(str(it.get("src", "")), Vector2(102, 102), true))
		rvb.add_child(rc)
		rvb.add_child(UIFactory.make_label(_app._tp(str(it.get("en", "")), str(it.get("zh", ""))), 20, UIFactory.COL_INK))
		var wear_btn := UIFactory.make_pill_button(_app._t("btn_wear_now"), UIFactory.COL_PINK, "", 18, 44)
		wear_btn.name = "BtnWearNow"
		var cap_acc_id: String = str(it.get("id", ""))
		wear_btn.pressed.connect(func():
			AudioMgr.sfx_star()
			GameState.equip_buddy_accessory(GameState.animal_id, cap_acc_id)
			if is_instance_valid(buddy):
				buddy.apply_outfit(GameState.get_buddy_outfit(GameState.animal_id), true)
				buddy.play_hop()
				_app._stage.burst_stars(buddy.global_position + buddy.size * 0.5, 18, Color("#ffe066"))
				_app._stage.burst_hearts(buddy.global_position + buddy.size * 0.5, 8)
		)
		var wcc := CenterContainer.new()
		wcc.add_child(wear_btn)
		rvb.add_child(wcc)
	else:
		rvb.add_child(UIFactory.make_label(_app._t("new_song"), 21, Color("#cf601d")))
		var rc := CenterContainer.new()
		rc.add_child(UIFactory.make_tex_rect("res://assets/ui/music.svg", Vector2(82, 82), true, 4.0))
		rvb.add_child(rc)
		rvb.add_child(UIFactory.make_label(_app._tp(str(it.get("en", "")), str(it.get("zh", ""))), 20, UIFactory.COL_INK))

	if animate and not GameState.reduce_motion:
		card.scale = Vector2(0.45, 0.45)
		card.pivot_offset = Vector2(130, 90)
		card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return card

func build_celebrate_screen(host: Control) -> void:
	AudioMgr.sfx_celebrate()
	_app._stage.burst_confetti(_app.get_viewport_rect().size.x)

	var is_memory := (GameState.mode == "memory")
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (_app._layout_profile == "phone_land")

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6 if is_ph_land else 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(vb)

	var b_center := CenterContainer.new()
	vb.add_child(b_center)
	var buddy := FeltPuppets.FeltBuddy.new()
	buddy.custom_minimum_size = Vector2(124, 120) if is_ph_land else (Vector2(148, 144) if is_ph_port else Vector2(166, 162))
	buddy.setup(GameState.animal_id, "happy", true, true, "grass")
	b_center.add_child(buddy)
	buddy.play_celebrate_dance("play")

	var title_txt: String = _app._t("memory_win_title") if is_memory else _app._t("all_done")
	vb.add_child(UIFactory.make_label(title_txt, 24 if is_ph_land else (28 if is_ph_port else 36), UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))

	if is_memory:
		var pairs_n := GameState.memory_pairs
		var moves_n := GameState.memory_moves
		var en_msg := GameData.t("memory_win_msg_fmt", "en", GameState.zh_script) % [pairs_n, moves_n]
		var zh_msg := GameData.t("memory_win_msg_fmt", "zh", GameState.zh_script) % [moves_n, pairs_n]
		var win_msg := en_msg if GameState.lang == "en" else (zh_msg + " / " + en_msg if GameState.lang == "both" else zh_msg)
		vb.add_child(UIFactory.make_label(win_msg, 17 if is_ph_land else (19 if is_ph_port else 23), Color("#2f8f54"), HORIZONTAL_ALIGNMENT_CENTER, true, true))
	else:
		var rights := 0
		for r in GameState.results:
			if r == "right":
				rights += 1
		vb.add_child(UIFactory.make_label("%d / %d" % [rights, GameState.play_questions], 22 if is_ph_land else (25 if is_ph_port else 29), Color("#2f8f54"), HORIZONTAL_ALIGNMENT_CENTER, false, true))

	var reward_holder := CenterContainer.new()
	reward_holder.name = "RewardHolder"
	vb.add_child(reward_holder)

	var choices: Array = GameState.pending_reward_choices
	var reward: Dictionary = GameState.last_reward
	if not choices.is_empty():
		var gift_vb := VBoxContainer.new()
		gift_vb.name = "GiftChoiceTray"
		gift_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		gift_vb.add_theme_constant_override("separation", 8 if is_ph_land else 10)
		reward_holder.add_child(gift_vb)

		gift_vb.add_child(UIFactory.make_label(_app._t("pick_gift_prompt"), 18 if is_ph_land else (20 if is_ph_port else 23), Color("#d45c2a"), HORIZONTAL_ALIGNMENT_CENTER, true, true))

		var row := HBoxContainer.new()
		row.name = "GiftChoiceRow"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 8 if is_ph_port else (12 if is_ph_land else 16))
		gift_vb.add_child(row)

		var card_w := 142 if is_ph_port else (168 if is_ph_land else 188)
		var card_h := 162 if is_ph_port else (140 if is_ph_land else 184)
		var st_img_sz := Vector2(96, 72) if is_ph_port else (Vector2(98, 68) if is_ph_land else Vector2(126, 90))
		var ac_img_sz := Vector2(74, 74) if is_ph_port else (Vector2(68, 68) if is_ph_land else Vector2(88, 88))
		var name_fsz := 13 if is_ph_port else (14 if is_ph_land else 16)
		var tag_fsz := 11 if is_ph_port else 12

		for idx in range(choices.size()):
			var ch_dict: Dictionary = choices[idx]
			var rtype: String = str(ch_dict.get("type", "sticker"))
			var it: Dictionary = ch_dict.get("item", {})
			var is_acc := (rtype == "accessory")

			var btn := Button.new()
			btn.name = "GiftChoiceCard_%d" % idx
			btn.set_meta("choice_type", rtype)
			btn.set_meta("choice_id", str(it.get("id", "")))
			btn.custom_minimum_size = Vector2(card_w, card_h)
			var card_bg := Color("#fff2f7") if is_acc else Color("#fff9ea")
			var card_rim := Color("#e884ac") if is_acc else UIFactory.COL_ORANGE
			UIFactory.style_button(btn, card_bg, 24, card_rim, name_fsz, 6, true)

			var cv := VBoxContainer.new()
			cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			cv.offset_left = 8; cv.offset_right = -8; cv.offset_top = 8; cv.offset_bottom = -8
			cv.alignment = BoxContainer.ALIGNMENT_CENTER
			cv.add_theme_constant_override("separation", 4)
			cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(cv)

			var tag_wrap := CenterContainer.new()
			tag_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tag_pill := PanelContainer.new()
			tag_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tag_col := Color("#ffd9ea") if is_acc else Color("#ffe9b8")
			tag_pill.add_theme_stylebox_override("panel", UIFactory.make_box(tag_col, 12, 1, card_rim, 2, 8, 2, 2))
			var tag_lbl := UIFactory.make_label(_app._t("gift_tag_accessory" if is_acc else "gift_tag_sticker"), tag_fsz, UIFactory.COL_INK)
			tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tag_pill.add_child(tag_lbl)
			tag_wrap.add_child(tag_pill)
			cv.add_child(tag_wrap)

			var ic := CenterContainer.new()
			ic.size_flags_vertical = Control.SIZE_EXPAND_FILL
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var src_p := str(it.get("src", ""))
			var use_plush := is_acc or src_p.begins_with("res://assets/felt/")
			ic.add_child(UIFactory.make_tex_rect(src_p, ac_img_sz if use_plush else st_img_sz, use_plush))
			cv.add_child(ic)

			var nl := UIFactory.make_label(_app._tp(str(it.get("en", "")), str(it.get("zh", ""))), name_fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
			nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(nl)

			var cap_idx: int = idx
			btn.pressed.connect(func():
				var claimed := GameState.claim_reward_choice(cap_idx)
				if claimed.is_empty():
					return
				AudioMgr.sfx_celebrate()
				AudioMgr.sfx_star()
				_app._stage.punch_zoom(0.05)
				_app._stage.burst_confetti(_app.get_viewport_rect().size.x)
				_app._stage.burst_stars(reward_holder.global_position + reward_holder.size * 0.5, 28, Color("#ffe066"))
				if is_instance_valid(buddy):
					buddy.play_celebrate_dance("play")
				var cit: Dictionary = claimed.get("item", {})
				AudioMgr.speak_bilingual(
					"Yay! You picked %s!" % str(cit.get("en", "a gift")),
					"太棒了！你選了%s！" % str(cit.get("zh", "新禮物"))
				)
				_build_claimed_reward_card(reward_holder, claimed, buddy, true)
			)
			row.add_child(btn)

		if is_memory:
			AudioMgr.speak_bilingual("Yay! You matched all the cards! Pick a gift you like!", "太棒了！全部配對成功！選一個你最喜歡的禮物吧！")
		else:
			AudioMgr.speak_bilingual("All done! Pick a gift you like!", "太棒了！選一個你最喜歡的禮物吧！")
	elif not reward.is_empty():
		_build_claimed_reward_card(reward_holder, reward, buddy, false)
	else:
		var all_done := GameState.next_locked_sticker().is_empty() and GameState.next_locked_music().is_empty() and GameState.next_locked_accessory().is_empty()
		var msg: String = _app._t("all_prizes_done") if all_done else (_app._t("memory_hint") if is_memory else _app._fmt_num("keep_trying_prize", GameState.unlock_min))
		reward_holder.add_child(UIFactory.make_label(msg, 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
		if is_memory:
			AudioMgr.speak_bilingual("Yay! You matched all the cards!", "太棒了！全部配對成功！")
		else:
			AudioMgr.speak_bilingual("All done! You are a super helper!", "太棒了！你是最棒的小幫手！")

	var is_both := (GameState.lang == "both")
	var btn_h := 54 if is_ph_port else (56 if is_both else 62)
	var main_fsz := 17 if (is_ph_port and is_both) else (19 if (is_ph_port or is_both) else 22)
	var sec_fsz := 15 if (is_ph_port and is_both) else (17 if (is_ph_port or is_both) else 20)

	var acts := HFlowContainer.new()
	acts.name = "CelebrateActionBar"
	acts.alignment = FlowContainer.ALIGNMENT_CENTER
	acts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acts.add_theme_constant_override("h_separation", 10 if is_ph_port else (10 if is_both else 14))
	acts.add_theme_constant_override("v_separation", 10)
	vb.add_child(acts)

	var b_again := UIFactory.make_pill_button(_app._t("btn_play_again"), UIFactory.COL_YELLOW, "", main_fsz, btn_h)
	b_again.custom_minimum_size = Vector2(156 if is_ph_port else 170, btn_h)
	b_again.pressed.connect(func():
		AudioMgr.sfx_pick()
		if GameState.mode == "memory":
			_app.show_screen("memory")
		else:
			_app._begin_session()
	)
	acts.add_child(b_again)

	var b_st := UIFactory.make_pill_button(_app._t("btn_stickers"), UIFactory.COL_CREAM, "res://assets/ui/stickers.svg", sec_fsz, btn_h)
	b_st.custom_minimum_size = Vector2(0, btn_h)
	b_st.add_theme_constant_override("h_separation", 6)
	b_st.pressed.connect(func(): AudioMgr.sfx_click(); _app.show_screen("stickers"))
	acts.add_child(b_st)

	var b_so := UIFactory.make_pill_button(_app._t("btn_songs"), UIFactory.COL_CREAM, "res://assets/ui/music.svg", sec_fsz, btn_h)
	b_so.custom_minimum_size = Vector2(0, btn_h)
	b_so.add_theme_constant_override("h_separation", 6)
	b_so.pressed.connect(func(): AudioMgr.sfx_click(); _app.show_screen("music"))
	acts.add_child(b_so)

	var b_home := UIFactory.make_pill_button(_app._t("btn_home"), Color("#f5ebdd"), "res://assets/ui/home.svg", sec_fsz, btn_h)
	b_home.custom_minimum_size = Vector2(0, btn_h)
	b_home.add_theme_constant_override("h_separation", 6)
	b_home.pressed.connect(func(): AudioMgr.sfx_click(); _app.show_screen("title"))
	acts.add_child(b_home)

# ==============================================================================
# 4. SETTINGS SCREEN + 1-2-3 PARENT GATE
# ==============================================================================
func build_settings_screen(host: Control) -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 12)
	host.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)
	var b_back := UIFactory.make_icon_circle_button("", "", UIFactory.COL_CREAM, 58)
	UIFactory.set_button_felt_icon(b_back, "back", 26)
	b_back.pressed.connect(func(): AudioMgr.sfx_click(); _app.show_screen("title"))
	hdr.add_child(b_back)
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(UIFactory.make_label(_app._t("settings_title"), 24 if _app._is_phone_port() else 30, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	mid.add_child(UIFactory.make_label(_app._t("settings_sub"), 14 if _app._is_phone_port() else 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	hdr.add_child(mid)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(58, 58)
	hdr.add_child(sp)

	# 2-Tab Segmented Switch: Settings & Lock | 4-Card Learning Progress Dashboard
	var tab_row := HBoxContainer.new()
	tab_row.name = "ParentTabBar"
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 12)
	vb.add_child(tab_row)
	var t_set := UIFactory.make_pill_button(_app._t("tab_settings"), UIFactory.COL_YELLOW if settings_tab == "settings" else UIFactory.COL_CREAM, "", 17, 46)
	t_set.name = "TabSettingsBtn"
	t_set.pressed.connect(func(): AudioMgr.sfx_click(); settings_tab = "settings"; _app.show_screen("settings", false))
	tab_row.add_child(t_set)
	var t_prog := UIFactory.make_pill_button(_app._t("tab_progress"), UIFactory.COL_YELLOW if settings_tab == "progress" else UIFactory.COL_CREAM, "", 17, 46)
	t_prog.name = "TabProgressBtn"
	t_prog.pressed.connect(func(): AudioMgr.sfx_click(); settings_tab = "progress"; _app.show_screen("settings", false))
	tab_row.add_child(t_prog)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	vb.add_child(scroll)

	var list_vb := VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 14)
	scroll.add_child(list_vb)

	if settings_tab == "progress":
		_build_progress_dashboard(list_vb)
		return

	# 1. Parent Play-Time Lock (PIN + Max Rounds + Max Minutes + Rest Cooldown)
	list_vb.add_child(_build_play_lock_block())

	# 2. Eye Care & Safety (Night Warm Mode + Reduce Motion)
	list_vb.add_child(_make_setting_block(_app._t("set_eyecare"), [
		[_app._t("eye_warm_on") if GameState.night_warm_mode else _app._t("eye_warm_off"), GameState.night_warm_mode, func(): GameState.set_night_warm_mode(not GameState.night_warm_mode); _app.show_screen("settings", false)],
		[_app._t("eye_motion_on") if GameState.reduce_motion else _app._t("eye_motion_off"), GameState.reduce_motion, func(): GameState.set_reduce_motion(not GameState.reduce_motion); _app.show_screen("settings", false)],
	]))

	list_vb.add_child(_make_setting_block(_app._t("set_lang"), [
		[GameData.fmt_zh("中文", GameState.zh_script), GameState.lang == "zh", func(): GameState.set_lang("zh")],
		["English", GameState.lang == "en", func(): GameState.set_lang("en")],
		[GameData.fmt_zh("中英雙語", GameState.zh_script), GameState.lang == "both", func(): GameState.set_lang("both")],
	]))

	list_vb.add_child(_make_setting_block(_app._t("set_zh_script"), [
		["繁體中文", GameState.zh_script == "trad", func(): GameState.set_zh_script("trad")],
		["简体中文", GameState.zh_script == "simp", func(): GameState.set_zh_script("simp")],
		[GameData.fmt_zh("國語/普通話", GameState.zh_script), GameState.zh_dialect == "mandarin", func(): GameState.set_zh_dialect("mandarin")],
		[GameData.fmt_zh("廣東話", GameState.zh_script), GameState.zh_dialect == "cantonese", func(): GameState.set_zh_dialect("cantonese")],
	]))

	var voice_opts: Array = [
		[_app._t("voice_mode_buddy"), GameState.en_voice_mode == "buddy", func(): GameState.set_en_voice_mode("buddy"); _app.show_screen("settings", false); AudioMgr.preview_en_voice("buddy", GameState.animal_id)],
		[_app._t("voice_mode_random"), GameState.en_voice_mode == "random", func(): GameState.set_en_voice_mode("random"); _app.show_screen("settings", false); AudioMgr.preview_en_voice("random", GameState.animal_id)],
	]
	for sv in AudioMgr.EN_STUDIO_VOICES:
		var sv_id: String = str(sv["id"])
		var sv_zh: String = GameData.fmt_zh(str(sv["label_zh"]), GameState.zh_script)
		var sv_lbl: String = str(sv["label_en"]) if GameState.lang == "en" else (sv_zh + " · " + str(sv["label_en"]) if GameState.lang == "both" else sv_zh + " " + str(sv["name"]))
		voice_opts.append([sv_lbl, GameState.en_voice_mode == sv_id, func(): GameState.set_en_voice_mode(sv_id); _app.show_screen("settings", false); AudioMgr.preview_en_voice(sv_id, sv_id)])
	list_vb.add_child(_make_setting_block(_app._t("set_en_voice"), voice_opts))

	var len_opts: Array = []
	for q in GameState.VALID_LENGTHS:
		var cq: int = q
		len_opts.append([_app._fmt_num("questions_fmt", cq), GameState.play_questions == cq, func(): GameState.set_play_questions(cq); _app.show_screen("settings", false)])
	list_vb.add_child(_make_setting_block(_app._t("set_length"), len_opts))

	var u_opts: Array = []
	var allowed: Array = GameState.UNLOCK_BY_LENGTH.get(GameState.play_questions, [5])
	for u in allowed:
		var cu: int = u
		u_opts.append([_app._fmt_num("correct_fmt", cu), GameState.unlock_min == cu, func(): GameState.set_unlock_min(cu); _app.show_screen("settings", false)])
	list_vb.add_child(_make_setting_block(_app._t("set_unlock"), u_opts))

	list_vb.add_child(_make_setting_block(_app._t("set_labels"), [
		[_app._t("hide_words"), not GameState.show_choice_labels, func(): GameState.set_show_choice_labels(false); _app.show_screen("settings", false)],
		[_app._t("show_words"), GameState.show_choice_labels, func(): GameState.set_show_choice_labels(true); _app.show_screen("settings", false)],
	]))

	list_vb.add_child(_make_setting_block(_app._t("set_speak_style"), [
		[_app._t("speak_sentence"), GameState.speak_style == "sentence", func(): GameState.set_speak_style("sentence"); _app.show_screen("settings", false)],
		[_app._t("speak_word"), GameState.speak_style == "word", func(): GameState.set_speak_style("word"); _app.show_screen("settings", false)],
	]))

	list_vb.add_child(_make_setting_block(_app._t("set_parent_gate"), [
		[_app._t("gate_on"), GameState.parent_gate, func(): GameState.set_parent_gate(true); _app.show_screen("settings", false)],
		[_app._t("gate_off"), not GameState.parent_gate, func(): GameState.set_parent_gate(false); _app.show_screen("settings", false)],
	]))

	list_vb.add_child(_make_setting_block(_app._t("set_reset"), [
		[_app._t("reset_stickers"), false, func(): open_parent_gate(func(): GameState.reset_stickers(); _app.show_screen("settings", false))],
		[_app._t("reset_accessories"), false, func(): open_parent_gate(func(): GameState.reset_accessories(); _app.show_screen("settings", false))],
	]))

func _build_play_lock_block() -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "PlayLockSettingsCard"
	var rim_col := UIFactory.COL_ORANGE if GameState.limit_enabled else Color("#dec4a6")
	p.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 22, 2, rim_col, 4, 18, 14, 4))
	UIFactory.add_stitch_to_panel(p, UIFactory.COL_CREAM, 22)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	p.add_child(vb)

	vb.add_child(UIFactory.make_label(_app._t("set_play_lock"), 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	# Live protection status summary
	var status_txt: String = _app._t("lock_status_off")
	if GameState.limit_enabled:
		var parts: Array[String] = []
		var rem_r: int = GameState.limit_remaining_rounds()
		if rem_r >= 0:
			parts.append(_app._fmt_num("lock_rem_rounds", rem_r))
		var rem_s: int = GameState.limit_remaining_play_seconds()
		if rem_s >= 0:
			parts.append(_app._t("lock_rem_time").replace("%s", GameState.format_mm_ss(rem_s)))
		status_txt = _app._t("lock_status_on").replace("%s", " · ".join(parts) if not parts.is_empty() else "ON")
	var st_lbl := UIFactory.make_label(status_txt, 15, Color("#2f7a4b") if GameState.limit_enabled else UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT, true, true)
	st_lbl.name = "PlayLockStatusLabel"
	vb.add_child(st_lbl)

	var guard_or_apply := func(apply_cb: Callable) -> void:
		if GameState.limit_enabled and _app._parent_lock != null:
			_app._parent_lock.open_pin_modal("verify", _app._t("pin_title_unlock"), apply_cb)
		else:
			apply_cb.call()

	# Row 1: Max Rounds
	vb.add_child(UIFactory.make_label(_app._t("lock_rounds_lbl"), 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	var r_flow := HFlowContainer.new()
	r_flow.add_theme_constant_override("h_separation", 8)
	r_flow.add_theme_constant_override("v_separation", 8)
	vb.add_child(r_flow)
	for rc in GameState.VALID_LIMIT_ROUNDS:
		var crc: int = rc
		var lbl: String = _app._t("lock_unlimited") if crc == 0 else _app._fmt_num("lock_rounds_fmt", crc)
		var b := UIFactory.make_pill_button(lbl, UIFactory.COL_YELLOW if GameState.limit_max_rounds == crc else Color("#fffaf2"), "", 16, 42)
		b.pressed.connect(func(): AudioMgr.sfx_click(); guard_or_apply.call(func(): GameState.set_limit_config(crc, GameState.limit_max_minutes, GameState.limit_cooldown_minutes); _app.show_screen("settings", false)))
		r_flow.add_child(b)

	# Row 2: Max Play Time (includes 10 / 15 / 20 min defaults!)
	vb.add_child(UIFactory.make_label(_app._t("lock_time_lbl"), 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	var t_flow := HFlowContainer.new()
	t_flow.add_theme_constant_override("h_separation", 8)
	t_flow.add_theme_constant_override("v_separation", 8)
	vb.add_child(t_flow)
	for tm in GameState.VALID_LIMIT_MINUTES:
		var ctm: int = tm
		var lbl: String = _app._t("lock_unlimited") if ctm == 0 else _app._fmt_num("lock_mins_fmt", ctm)
		var b := UIFactory.make_pill_button(lbl, UIFactory.COL_YELLOW if GameState.limit_max_minutes == ctm else Color("#fffaf2"), "", 16, 42)
		b.pressed.connect(func(): AudioMgr.sfx_click(); guard_or_apply.call(func(): GameState.set_limit_config(GameState.limit_max_rounds, ctm, GameState.limit_cooldown_minutes); _app.show_screen("settings", false)))
		t_flow.add_child(b)

	# Row 3: Lock Rest Cooldown Duration
	vb.add_child(UIFactory.make_label(_app._t("lock_rest_lbl"), 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	var c_flow := HFlowContainer.new()
	c_flow.add_theme_constant_override("h_separation", 8)
	c_flow.add_theme_constant_override("v_separation", 8)
	vb.add_child(c_flow)
	for cm in GameState.VALID_COOLDOWN_MINUTES:
		var ccm: int = cm
		var lbl: String = _app._t("lock_manual") if ccm == 0 else _app._fmt_num("lock_mins_fmt", ccm)
		var b := UIFactory.make_pill_button(lbl, UIFactory.COL_YELLOW if GameState.limit_cooldown_minutes == ccm else Color("#fffaf2"), "", 16, 42)
		b.pressed.connect(func(): AudioMgr.sfx_click(); guard_or_apply.call(func(): GameState.set_limit_config(GameState.limit_max_rounds, GameState.limit_max_minutes, ccm); _app.show_screen("settings", false)))
		c_flow.add_child(b)

	# Row 4: PIN-Protected Action Buttons
	var act_flow := HFlowContainer.new()
	act_flow.add_theme_constant_override("h_separation", 10)
	act_flow.add_theme_constant_override("v_separation", 10)
	vb.add_child(act_flow)

	if not GameState.limit_enabled:
		var b_arm := UIFactory.make_pill_button(_app._t("lock_btn_arm"), UIFactory.COL_ORANGE, "", 17, 46)
		b_arm.name = "BtnEnablePlayLock"
		b_arm.pressed.connect(func():
			AudioMgr.sfx_click()
			if GameState.limit_max_rounds == 0 and GameState.limit_max_minutes == 0:
				st_lbl.text = _app._t("lock_need_rule")
				st_lbl.add_theme_color_override("font_color", Color("#c94a38"))
				AudioMgr.sfx_boing()
				return
			_app._parent_lock.open_pin_modal("verify", _app._t("pin_title_arm"), func():
				GameState.arm_play_limit(GameState.limit_max_rounds, GameState.limit_max_minutes, GameState.limit_cooldown_minutes)
				_app.show_screen("settings", false)
			)
		)
		act_flow.add_child(b_arm)
	else:
		var b_off := UIFactory.make_pill_button(_app._t("lock_btn_disable"), Color("#d6f2df"), "", 17, 46)
		b_off.name = "BtnDisablePlayLock"
		b_off.pressed.connect(func():
			AudioMgr.sfx_click()
			_app._parent_lock.open_pin_modal("verify", _app._t("pin_title_unlock"), func():
				GameState.unlock_play_limit(true)
				_app.show_screen("settings", false)
			)
		)
		act_flow.add_child(b_off)

	var b_now := UIFactory.make_pill_button(_app._t("lock_btn_now"), Color("#ffd9c7"), "", 17, 46)
	b_now.name = "BtnLockNow"
	b_now.pressed.connect(func():
		AudioMgr.sfx_click()
		_app._parent_lock.open_pin_modal("verify", _app._t("pin_title_arm"), func():
			GameState.trigger_cooldown_lock()
			_app._parent_lock.show_nap_lock()
		)
	)
	act_flow.add_child(b_now)

	var b_pin := UIFactory.make_pill_button(_app._t("lock_btn_pin"), Color("#eaf2ff"), "", 17, 46)
	b_pin.name = "BtnChangePin"
	b_pin.pressed.connect(func():
		AudioMgr.sfx_click()
		_app._parent_lock.open_pin_modal("verify", _app._t("pin_title_unlock"), func():
			_app._parent_lock.open_pin_modal("set_pin", _app._t("pin_title_new1"), func():
				_app.show_screen("settings", false)
			)
		)
	)
	act_flow.add_child(b_pin)
	return p

func _build_progress_dashboard(list_vb: VBoxContainer) -> void:
	# Card 1: Weekly Play Days & Duration (7-day bar chart!)
	var c1 := PanelContainer.new()
	c1.name = "DashCard1_Weekly"
	c1.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 22, 2, Color("#dec4a6"), 4, 18, 14, 4))
	UIFactory.add_stitch_to_panel(c1, UIFactory.COL_CREAM, 22)
	var vb1 := VBoxContainer.new()
	vb1.add_theme_constant_override("separation", 8)
	c1.add_child(vb1)
	vb1.add_child(UIFactory.make_label(_app._t("dash_card1_title"), 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	var wsum: Dictionary = GameState.get_weekly_summary()
	vb1.add_child(UIFactory.make_label(_app._fmt_num("dash_days_fmt", int(wsum["days_played"])), 24, Color("#cf601d"), HORIZONTAL_ALIGNMENT_LEFT, true, true))
	var tot_m: int = int(wsum["total_minutes"])
	var tot_r: int = int(wsum["total_rounds"])
	var mins_en: String = str(GameData.UI_STRINGS["dash_mins_fmt"]["en"]) % [tot_m, tot_r]
	var mins_zh: String = str(GameData.UI_STRINGS["dash_mins_fmt"]["zh"]) % [tot_m, tot_r]
	vb1.add_child(UIFactory.make_label(_app._tp(mins_en, mins_zh), 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	var bars_row := HBoxContainer.new()
	bars_row.add_theme_constant_override("separation", 8)
	bars_row.custom_minimum_size = Vector2(0, 74)
	vb1.add_child(bars_row)
	var max_sec := 60
	for b_it in wsum["daily_bars"]:
		max_sec = maxi(max_sec, int(b_it["seconds"]))
	for b_it in wsum["daily_bars"]:
		var col_vb := VBoxContainer.new()
		col_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col_vb.alignment = BoxContainer.ALIGNMENT_END
		var sec_v: int = int(b_it["seconds"])
		var h_px := clampf(float(sec_v) / float(max_sec) * 44.0, 6.0 if sec_v > 0 else 4.0, 44.0)
		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(0, h_px)
		bar.color = Color("#f09a52") if sec_v > 0 else Color("#e6d8c5")
		col_vb.add_child(bar)
		col_vb.add_child(UIFactory.make_label(str(b_it["label"]), 12, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		bars_row.add_child(col_vb)
	list_vb.add_child(c1)

	# Card 2: Weekly Vocabulary Mastery (Seen / Practicing / Mastered, separated by ZH & EN!)
	var c2 := PanelContainer.new()
	c2.name = "DashCard2_Vocab"
	c2.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 22, 2, Color("#dec4a6"), 4, 18, 14, 4))
	UIFactory.add_stitch_to_panel(c2, UIFactory.COL_CREAM, 22)
	var vb2 := VBoxContainer.new()
	vb2.add_theme_constant_override("separation", 8)
	c2.add_child(vb2)
	vb2.add_child(UIFactory.make_label(_app._t("dash_card2_title"), 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	var v_tabs := HBoxContainer.new()
	v_tabs.add_theme_constant_override("separation", 10)
	vb2.add_child(v_tabs)
	var b_zh := UIFactory.make_pill_button(GameData.fmt_zh("中文詞彙", GameState.zh_script), UIFactory.COL_YELLOW if vocab_tab == "zh" else Color("#fffaf2"), "", 15, 38)
	b_zh.pressed.connect(func(): AudioMgr.sfx_click(); vocab_tab = "zh"; _app.show_screen("settings", false))
	v_tabs.add_child(b_zh)
	var b_en := UIFactory.make_pill_button("English Words", UIFactory.COL_YELLOW if vocab_tab == "en" else Color("#fffaf2"), "", 15, 38)
	b_en.pressed.connect(func(): AudioMgr.sfx_click(); vocab_tab = "en"; _app.show_screen("settings", false))
	v_tabs.add_child(b_en)

	var tiers: Dictionary = GameState.get_vocab_tiers(vocab_tab)
	var tier_defs := [
		["seen", _app._t("dash_tier_seen"), Color("#e8f1fb")],
		["practicing", _app._t("dash_tier_prac"), Color("#fff0cc")],
		["mastered", _app._t("dash_tier_mast"), Color("#dff5e4")],
	]
	var total_v: int = (tiers["seen"] as Array).size() + (tiers["practicing"] as Array).size() + (tiers["mastered"] as Array).size()
	if total_v == 0:
		vb2.add_child(UIFactory.make_label(_app._t("dash_no_words"), 15, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT, true, true))
	else:
		for td in tier_defs:
			var arr: Array = tiers[td[0]]
			var names: Array[String] = []
			for i in range(mini(6, arr.size())):
				var it: Dictionary = GameData.get_item(str(arr[i]))
				names.append(str(it.get("en", arr[i])) if vocab_tab == "en" else GameData.fmt_zh(str(it.get("zh", arr[i])), GameState.zh_script))
			var sample_str := (" · " + ", ".join(names)) if not names.is_empty() else ""
			var row_p := PanelContainer.new()
			row_p.add_theme_stylebox_override("panel", UIFactory.make_box(td[2], 14, 1, Color("#d8c8b6"), 2, 12, 8, 2))
			row_p.add_child(UIFactory.make_label("%s (%d)%s" % [td[1], arr.size(), sample_str], 15, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true))
			vb2.add_child(row_p)
	list_vb.add_child(c2)

	# Card 3: 5 Learning Domains Progress
	var c3 := PanelContainer.new()
	c3.name = "DashCard3_Domains"
	c3.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 22, 2, Color("#dec4a6"), 4, 18, 14, 4))
	UIFactory.add_stitch_to_panel(c3, UIFactory.COL_CREAM, 22)
	var vb3 := VBoxContainer.new()
	vb3.add_theme_constant_override("separation", 8)
	c3.add_child(vb3)
	vb3.add_child(UIFactory.make_label(_app._t("dash_card3_title"), 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true))
	for dom in GameState.get_domain_progress():
		var d_row := VBoxContainer.new()
		d_row.add_theme_constant_override("separation", 3)
		var dlbl := "%s  (%d%% · %d)" % [_app._tp(str(dom["en"]), str(dom["zh"])), int(dom["pct"]), int(dom["played"])]
		d_row.add_child(UIFactory.make_label(dlbl, 15, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true))
		var pb := ProgressBar.new()
		pb.min_value = 0.0; pb.max_value = 100.0; pb.value = float(dom["pct"])
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 12)
		var pbg := StyleBoxFlat.new(); pbg.bg_color = Color("#ecdcc8"); pbg.corner_radius_top_left = 6; pbg.corner_radius_top_right = 6; pbg.corner_radius_bottom_left = 6; pbg.corner_radius_bottom_right = 6
		var pfg := StyleBoxFlat.new(); pfg.bg_color = Color("#64b882"); pfg.corner_radius_top_left = 6; pfg.corner_radius_top_right = 6; pfg.corner_radius_bottom_left = 6; pfg.corner_radius_bottom_right = 6
		pb.add_theme_stylebox_override("background", pbg)
		pb.add_theme_stylebox_override("fill", pfg)
		d_row.add_child(pb)
		vb3.add_child(d_row)
	list_vb.add_child(c3)

	# Card 4: Next Co-Play Suggestions
	var c4 := PanelContainer.new()
	c4.name = "DashCard4_CoPlay"
	c4.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 22, 2, Color("#dec4a6"), 4, 18, 14, 4))
	UIFactory.add_stitch_to_panel(c4, UIFactory.COL_CREAM, 22)
	var vb4 := VBoxContainer.new()
	vb4.add_theme_constant_override("separation", 10)
	c4.add_child(vb4)
	vb4.add_child(UIFactory.make_label(_app._t("dash_card4_title"), 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true))
	for sug in GameState.get_coplay_suggestions():
		var s_row := HBoxContainer.new()
		s_row.add_theme_constant_override("separation", 10)
		var sl := UIFactory.make_label(_app._tp(str(sug["en"]), str(sug["zh"])), 15, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, true, true)
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s_row.add_child(sl)
		var cap_cat: String = str(sug["cat"])
		var go_btn := UIFactory.make_pill_button(_app._t("dash_try_now"), UIFactory.COL_YELLOW, "", 15, 40)
		go_btn.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.mode = "practice"
			GameState.category_id = cap_cat
			_app._begin_session()
		)
		s_row.add_child(go_btn)
		vb4.add_child(s_row)
	list_vb.add_child(c4)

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

func open_parent_gate(on_pass: Callable) -> void:
	if _app._parent_lock != null:
		_app._parent_lock.open_hold_then_pin_gate(on_pass)
		return
	_app._clear_modal()
	_app._active_playboard_kind = ""
	_app._modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.68)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(minf(410.0, maxf(300.0, _app.get_viewport_rect().size.x - 36.0)), 300)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 30, 3, UIFactory.COL_ORANGE, 8, 24, 22, 6))
	UIFactory.add_stitch_to_panel(card, UIFactory.COL_CREAM, 30)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	vb.add_child(UIFactory.make_label(_app._t("gate_kicker"), 17, UIFactory.COL_INK_SOFT))
	vb.add_child(UIFactory.make_label(_app._t("gate_title"), 24, UIFactory.COL_INK))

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
					_app._close_modal()
					on_pass.call()
			else:
				AudioMgr.sfx_wrong()
				step_state["next"] = 1
				for sib in row.get_children():
					if sib is Button:
						UIFactory.style_button(sib, UIFactory.COL_BLUE, 36, Color(0, 0, 0, 0), 28, 5, true)
		)
		row.add_child(b)

	var cancel := UIFactory.make_pill_button(_app._t("gate_cancel"), Color("#f5ebdd"), "", 18, 48)
	cancel.pressed.connect(func(): AudioMgr.sfx_click(); _app._close_modal())
	var cc := CenterContainer.new()
	cc.add_child(cancel)
	vb.add_child(cc)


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
		card.add_child(UIFactory.make_tex_rect(sticker_def.get("src", ""), Vector2(118, 86), str(sticker_def.get("src", "")).begins_with("res://assets/felt/")))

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
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var plush_mat := UIFactory.make_plush_item_mat()

		var bl := TextureRect.new()
		bl.name = "CornerPatchPink"
		bl.texture = UIFactory.load_tex("res://assets/felt/ui/corner_patch_pink.png")
		bl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		bl.offset_left = 4
		bl.offset_top = -50
		bl.offset_right = 50
		bl.offset_bottom = -4
		bl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bl.material = plush_mat
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bl)

		var br := TextureRect.new()
		br.name = "CornerPatchMint"
		br.texture = UIFactory.load_tex("res://assets/felt/ui/corner_patch_mint.png")
		br.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		br.offset_left = -50
		br.offset_top = -50
		br.offset_right = -4
		br.offset_bottom = -4
		br.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		br.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		br.material = plush_mat
		br.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(br)
