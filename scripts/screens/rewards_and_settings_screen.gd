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

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 8 if (is_ph_port or is_ph_land) else 10)
	host.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10 if is_ph_port else 12)
	vb.add_child(hdr)

	var b_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, 48 if (is_ph_port or is_ph_land) else 58)
	b_home.pressed.connect(func(): AudioMgr.sfx_click(); _app.show_screen("title"))
	hdr.add_child(b_home)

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
			b.custom_minimum_size = Vector2(106, 92)
			UIFactory.style_button(b, Color("#fffaf0"), 18, Color("#e2c29c"), 14, 4, false)
			var img := UIFactory.make_tex_rect(st["src"], Vector2(88, 74))
			img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			img.offset_left = -44
			img.offset_right = 44
			img.offset_top = -37
			img.offset_bottom = 37
			b.add_child(img)
			var cap_st: Dictionary = st
			b.pressed.connect(func():
				AudioMgr.sfx_star()
				GameState.add_placed_sticker(cap_st["id"], randf_range(0.22, 0.78), randf_range(0.24, 0.72))
				AudioMgr.speak_bilingual(cap_st["en"] + "!", cap_st["zh"] + "！")
				_app.show_screen("stickers", false)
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

	for i in range(GameData.STICKER_BOOKS.size()):
		var bk: Dictionary = GameData.STICKER_BOOKS[i]
		var is_sel := (i == sticker_book_idx)
		var bt := UIFactory.make_pill_button(_app._tp(bk["en"], bk["zh"]), UIFactory.COL_PINK if is_sel else UIFactory.COL_CREAM, "", 15 if is_ph_port else 17, 44 if is_ph_port else 46)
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

	var cur_book: Dictionary = GameData.STICKER_BOOKS[clampi(sticker_book_idx, 0, GameData.STICKER_BOOKS.size() - 1)]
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
# 3. CELEBRATION SCREEN (Tap-to-Open Wool-Felt Gift Box)
# ==============================================================================
func build_celebrate_screen(host: Control) -> void:
	AudioMgr.sfx_celebrate()
	_app._stage.burst_confetti(_app.get_viewport_rect().size.x)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(vb)

	var b_center := CenterContainer.new()
	vb.add_child(b_center)
	var buddy := FeltPuppets.FeltBuddy.new()
	buddy.custom_minimum_size = Vector2(170, 166)
	buddy.setup(GameState.animal_id, "happy", true, true, "grass")
	b_center.add_child(buddy)
	buddy.play_celebrate_dance("play")

	var is_memory := (GameState.mode == "memory")
	var is_port: bool = _app._is_portrait()
	var is_ph_port: bool = _app._is_phone_port()
	var title_txt: String = _app._t("memory_win_title") if is_memory else _app._t("all_done")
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

		gift_vb.add_child(UIFactory.make_label(_app._t("gacha_prompt"), 20 if is_ph_port else 22, Color("#d45c2a"), HORIZONTAL_ALIGNMENT_CENTER, false, true))
		var g_center := CenterContainer.new()
		gift_vb.add_child(g_center)
		var gacha := WardrobeGacha.FeltGachaMachine.new()
		gacha.name = "CelebrateGacha"
		gacha.custom_minimum_size = Vector2(182, 190) if is_ph_port else Vector2(198, 206)
		g_center.add_child(gacha)

		if is_memory:
			AudioMgr.speak_bilingual("Yay! You matched all the cards! Spin the gacha machine!", "太棒了！全部配對成功！快來轉轉毛氈扭蛋機！")
		else:
			AudioMgr.speak_bilingual("All done! Spin the gacha machine for a surprise!", "太棒了！快來轉轉毛氈扭蛋機！")

		var captured_reward: Dictionary = reward.duplicate(true)
		gacha.opened.connect(func():
			# Consume last_reward immediately so rotating/rebuilding Celebrate NEVER re-opens the same prize!
			GameState.last_reward = {}
			AudioMgr.sfx_celebrate()
			AudioMgr.sfx_star()
			_app._stage.punch_zoom(0.06)
			_app._stage.burst_confetti(_app.get_viewport_rect().size.x)
			_app._stage.burst_stars(reward_holder.global_position + reward_holder.size * 0.5, 28, Color("#ffe066"))
			buddy.play_celebrate_dance("play")
			for ch in reward_holder.get_children():
				ch.queue_free()

			var card := PanelContainer.new()
			card.name = "GachaRewardCard"
			card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff8db"), 28, 3, UIFactory.COL_ORANGE, 7, 26, 16, 6))
			UIFactory.add_stitch_to_panel(card, Color("#fff8db"), 28)
			reward_holder.add_child(card)

			var rvb := VBoxContainer.new()
			rvb.alignment = BoxContainer.ALIGNMENT_CENTER
			rvb.add_theme_constant_override("separation", 8)
			card.add_child(rvb)

			var it: Dictionary = captured_reward["item"]
			var rtype: String = str(captured_reward["type"])
			if rtype == "sticker":
				rvb.add_child(UIFactory.make_label(_app._t("new_sticker"), 22, Color("#cf601d")))
				var rc := CenterContainer.new()
				rc.add_child(UIFactory.make_tex_rect(it["src"], Vector2(165, 120)))
				rvb.add_child(rc)
				rvb.add_child(UIFactory.make_label(_app._tp(it["en"], it["zh"]), 20, UIFactory.COL_INK))
				AudioMgr.speak_bilingual("Wow! You got a new sticker!", "哇！轉出了一張新貼紙！")
			elif rtype == "accessory":
				rvb.add_child(UIFactory.make_label(_app._t("new_accessory"), 22, Color("#cf601d")))
				var rc := CenterContainer.new()
				rc.add_child(UIFactory.make_tex_rect(str(it.get("src", "")), Vector2(106, 106), true))
				rvb.add_child(rc)
				rvb.add_child(UIFactory.make_label(_app._tp(it["en"], it["zh"]), 20, UIFactory.COL_INK))
				var wear_btn := UIFactory.make_pill_button(_app._t("btn_wear_now"), UIFactory.COL_PINK, "", 18, 46)
				wear_btn.name = "BtnWearNow"
				var cap_acc_id: String = str(it["id"])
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
				AudioMgr.speak_bilingual("Wow! A new dress-up accessory!", "哇！轉出了可愛的新毛氈配件！")
			else:
				rvb.add_child(UIFactory.make_label(_app._t("new_song"), 22, Color("#cf601d")))
				var rc := CenterContainer.new()
				rc.add_child(UIFactory.make_tex_rect("res://assets/ui/music.svg", Vector2(86, 86), true, 4.0))
				rvb.add_child(rc)
				rvb.add_child(UIFactory.make_label(_app._tp(it["en"], it["zh"]), 22, UIFactory.COL_INK))
				AudioMgr.speak_bilingual("Wow! You unlocked a new song!", "哇！解鎖了一首新歌曲！")

			card.scale = Vector2(0.4, 0.4)
			card.pivot_offset = Vector2(130, 90)
			card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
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

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	vb.add_child(scroll)

	var list_vb := VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 14)
	scroll.add_child(list_vb)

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
		[_app._t("reset_songs"), false, func(): open_parent_gate(func(): GameState.reset_music(); _app.show_screen("settings", false))],
		[_app._t("reset_accessories"), false, func(): open_parent_gate(func(): GameState.reset_accessories(); _app.show_screen("settings", false))],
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

func open_parent_gate(on_pass: Callable) -> void:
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
