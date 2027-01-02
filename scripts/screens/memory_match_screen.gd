class_name MemoryMatchScreen
extends RefCounted

# Match Pair (Memory Match) Screen
# - Responsive 2 / 3 / 6 pair wool-felt card boards
# - Generation-token guard against stale timers on restart or Home navigation
# - Unlocks reward immediately on winning ANY board size (2, 3, or 6 pairs) for joyful 3-year-old pacing

var _app: Control
var board_gen: int = 0
var locked: bool = false
var cards: Array = []
var flipped: Array = []
var grid: GridContainer
var title_lbl: Label
var sub_lbl: Label
var prog_lbl: Label
var restart_btn: Button
var lang_btn: Button
var music_btn: Button
var size_btns: Dictionary = {}
var _mem_root: Control
var _active_cameo: BuddyMagic.FriendCameo
var _last_cameo_friend_id: String = ""
var _next_cameo_timer: float = 12.0

func _init(app: Control) -> void:
	_app = app

func reset_state() -> void:
	board_gen += 1
	locked = false
	cards.clear()
	flipped.clear()
	size_btns.clear()
	grid = null
	title_lbl = null
	sub_lbl = null
	prog_lbl = null
	restart_btn = null
	lang_btn = null
	music_btn = null
	if is_instance_valid(_active_cameo):
		_active_cameo.dismiss()
	_active_cameo = null
	_mem_root = null
	_sync_app_mirror()

func _sync_app_mirror() -> void:
	_app._memory_board_gen = board_gen
	_app._memory_locked = locked
	_app._memory_sub_lbl = sub_lbl
	_app._memory_lang_btn = lang_btn
	_app._memory_music_btn = music_btn

func build_screen(host: Control) -> void:
	GameState.mode = "memory"
	var prof: String = _app._layout_profile
	var is_port: bool = _app._is_portrait()
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (prof == "phone_land")
	var is_ipad_land: bool = (prof == "ipad_land")

	var mem_root := Control.new()
	mem_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mem_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(mem_root)
	_mem_root = mem_root
	_next_cameo_timer = randf_range(10.0, 22.0)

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
		board_gen += 1
		_sync_app_mirror()
		_app.show_screen("title")
	)
	hud.add_child(btn_home)

	var mid_h := VBoxContainer.new()
	mid_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_h.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_h.add_theme_constant_override("separation", 1)
	mid_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title_fsz := 24 if is_ph_port else (22 if is_ph_land else (26 if is_ipad_land else 28))
	var sub_fsz := 14 if (is_ph_port or is_ph_land) else 16
	title_lbl = UIFactory.make_label(_app._t("memory_title"), title_fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, is_port, true)
	mid_h.add_child(title_lbl)
	sub_lbl = UIFactory.make_label(_format_memory_sub(0, GameState.memory_pairs), sub_fsz, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, is_port, true)
	mid_h.add_child(sub_lbl)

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
	prog_lbl = UIFactory.make_label("%d/%d" % [0, GameState.memory_pairs], 16 if is_ph_port else 18, UIFactory.COL_INK)
	prog_pill.add_child(prog_lbl)
	hud.add_child(prog_pill)

	restart_btn = UIFactory.make_pill_button(_app._t("memory_restart"), UIFactory.COL_CREAM, "res://assets/ui/sparkles.svg", 14 if is_ph_port else 16, 44 if (is_ph_port or is_ph_land) else 48)
	restart_btn.pressed.connect(func():
		AudioMgr.sfx_pick()
		AudioMgr.stop_speech()
		start_board(GameState.memory_pairs)
	)
	hud.add_child(restart_btn)

	var lang_h := 44 if (is_ph_port or is_ph_land) else 52
	lang_btn = UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 14 if is_ph_port else 15, lang_h)
	lang_btn.custom_minimum_size = Vector2(60 if is_ph_port else 72, lang_h)
	lang_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
	)
	hud.add_child(lang_btn)

	music_btn = UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, btn_sz)
	music_btn.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	hud.add_child(music_btn)

	if is_port:
		vb.add_child(mid_h)

	# --- SIZE BAR (2 / 3 / 6 PAIRS) ---
	var size_bar := HBoxContainer.new()
	size_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	size_bar.add_theme_constant_override("separation", 10 if is_ph_port else 12)
	size_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(size_bar)

	size_btns.clear()
	var sz_h := 42 if (is_ph_port or is_ph_land) else 46
	var sz_w := 100 if is_ph_port else 116
	for psz in GameState.VALID_MEMORY_PAIRS:
		var p_val: int = psz
		var btn := UIFactory.make_pill_button(_app._t("memory_size_%d" % p_val), UIFactory.COL_CREAM, "", 15 if is_ph_port else 17, sz_h)
		btn.custom_minimum_size = Vector2(sz_w, sz_h)
		btn.pressed.connect(func():
			AudioMgr.sfx_pick()
			AudioMgr.stop_speech()
			start_board(p_val)
		)
		size_bar.add_child(btn)
		size_btns[p_val] = btn

	# --- CENTERED CARD GRID ---
	var board_center := CenterContainer.new()
	board_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(board_center)

	grid = GridContainer.new()
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_center.add_child(grid)

	# --- BUDDY COMPANION (Clear of centered grid on EVERY device!) ---
	var surface_tone: String = _app._stage.get_surface_tone_for_scene(FeltStage.get_buddy_scene_key(GameState.animal_id))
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

	var seat_mat := PlaySessionScreen.FeltSeatMat.new()
	seat_mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seat_mat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buddy_holder.add_child(seat_mat)

	var buddy := FeltPuppets.FeltBuddy.new()
	buddy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	buddy.setup(GameState.animal_id, "happy", true, true, surface_tone)
	buddy.tapped.connect(_app._on_tap_play_buddy)
	buddy_holder.add_child(buddy)
	_app._play_buddy = buddy

	_sync_app_mirror()
	start_board(GameState.memory_pairs)

func _format_memory_sub(matched: int, pairs: int) -> String:
	var en_s := GameData.t("memory_sub_fmt", "en", GameState.zh_script) % [matched, pairs]
	var zh_s := GameData.t("memory_sub_fmt", "zh", GameState.zh_script) % [matched, pairs]
	if GameState.lang == "en":
		return en_s
	elif GameState.lang == "both":
		return zh_s + " / " + en_s
	return zh_s

func _card_layout_for(p: int) -> Dictionary:
	match _app._layout_profile:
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

func start_board(pairs: int = -1) -> void:
	board_gen += 1
	var p: int = GameState.memory_pairs if pairs <= 0 else (6 if pairs == 6 else (3 if pairs == 3 else 2))
	GameState.set_memory_pairs(p)
	GameState.memory_moves = 0
	GameState.memory_matched = 0
	GameState.pending_reward_choices = []
	GameState.last_reward = {}
	locked = false
	flipped.clear()
	cards.clear()
	_sync_app_mirror()

	_sync_size_bar()
	_update_hud()

	if not is_instance_valid(grid):
		return

	var old_children := grid.get_children()
	for ch in old_children:
		grid.remove_child(ch)
		ch.queue_free()

	var mlay := _card_layout_for(p)
	grid.columns = int(mlay["cols"])
	grid.add_theme_constant_override("h_separation", int(mlay["hsep"]))
	grid.add_theme_constant_override("v_separation", int(mlay["vsep"]))

	var pool := GameData.MEMORY_ITEM_POOL.duplicate()
	pool.shuffle()
	var chosen := pool.slice(0, p)
	var deck_ids: Array[String] = []
	for cid in chosen:
		deck_ids.append(str(cid))
		deck_ids.append(str(cid))
	deck_ids.shuffle()

	var card_sz: Vector2 = mlay["size"]
	var surface_tone: String = _app._stage.get_surface_tone_for_scene(FeltStage.get_buddy_scene_key(GameState.animal_id))
	for idx in range(deck_ids.size()):
		var cid: String = deck_ids[idx]
		var item := GameData.get_item(cid)
		var card := ToyWidgets.FeltMemoryCard.new()
		card.setup(idx, item, _app._tp(item["en"], item["zh"]), p, surface_tone, card_sz)
		card.card_tapped.connect(_on_card_tap)
		grid.add_child(card)
		cards.append({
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

func _sync_size_bar() -> void:
	for psz in size_btns:
		var btn: Button = size_btns[psz]
		if not is_instance_valid(btn):
			continue
		var is_act: bool = (int(psz) == GameState.memory_pairs)
		var bg := UIFactory.COL_YELLOW if is_act else UIFactory.COL_CREAM
		var rim := UIFactory.COL_ORANGE if is_act else Color(0, 0, 0, 0)
		UIFactory.style_button(btn, bg, 23, rim, 17, 5, true)

func _update_hud() -> void:
	if is_instance_valid(prog_lbl):
		prog_lbl.text = "%d/%d" % [GameState.memory_matched, GameState.memory_pairs]
	if is_instance_valid(sub_lbl):
		sub_lbl.text = _format_memory_sub(GameState.memory_matched, GameState.memory_pairs)

func update_texts() -> void:
	if is_instance_valid(title_lbl):
		title_lbl.text = _app._t("memory_title")
	if is_instance_valid(restart_btn):
		restart_btn.text = _app._t("memory_restart")
	if is_instance_valid(lang_btn):
		lang_btn.text = GameState.lang_badge_text()
	for psz in size_btns:
		var btn: Button = size_btns[psz]
		if is_instance_valid(btn):
			btn.text = _app._t("memory_size_%d" % int(psz))
	_update_hud()
	for entry in cards:
		var card: ToyWidgets.FeltMemoryCard = entry["node"]
		if is_instance_valid(card):
			var item := GameData.get_item(str(entry["id"]))
			card.label_text = _app._tp(item["en"], item["zh"])
			for desc in card.find_children("*", "Label", true, false):
				(desc as Label).text = card.label_text

func _on_card_tap(idx: int) -> void:
	if locked or _app._current_screen != "memory":
		return
	if idx < 0 or idx >= cards.size():
		return
	var entry: Dictionary = cards[idx]
	if entry["flipped"] or entry["matched"]:
		return

	entry["flipped"] = true
	flipped.append(idx)
	var card_node: ToyWidgets.FeltMemoryCard = entry["node"]
	if is_instance_valid(card_node):
		card_node.set_flipped(true, true)
	AudioMgr.sfx_card_flip()

	var item := GameData.get_item(str(entry["id"]))
	AudioMgr.speak_bilingual(item["en"], item["zh"], item["en"], item["zh"])

	if flipped.size() < 2:
		return

	GameState.memory_moves += 1
	var i1: int = flipped[0]
	var i2: int = flipped[1]
	var c1: Dictionary = cards[i1]
	var c2: Dictionary = cards[i2]

	if c1["id"] == c2["id"]:
		c1["matched"] = true
		c2["matched"] = true
		c1["flipped"] = false
		c2["flipped"] = false
		flipped.clear()
		GameState.memory_matched += 1
		GameState.record_vocab_attempt(str(c1.get("id", "")), true, "all")
		_update_hud()

		for matched_card in [c1["node"], c2["node"]]:
			if is_instance_valid(matched_card):
				matched_card.set_matched(true)
				_app._stage.burst_stars(matched_card.global_position + matched_card.size * 0.5, 12, Color("#ffe066"))
		AudioMgr.sfx_success()
		AudioMgr.sfx_star()
		if is_instance_valid(_app._play_buddy):
			_app._play_buddy.play_celebrate_dance("play")

		if GameState.memory_matched >= GameState.memory_pairs:
			locked = true
			_sync_app_mirror()
			var gen := board_gen
			var wt := _app.get_tree().create_timer(0.75)
			wt.timeout.connect(func():
				if gen != board_gen or _app._current_screen != "memory":
					return
				_win_session()
			)
	else:
		locked = true
		_sync_app_mirror()
		if is_instance_valid(_app._play_buddy):
			_app._play_buddy.play_confused_tilt()
		AudioMgr.sfx_boing()
		var gen := board_gen
		var mt := _app.get_tree().create_timer(0.85)
		mt.timeout.connect(func():
			if gen != board_gen or _app._current_screen != "memory":
				return
			for mi in [i1, i2]:
				if mi >= 0 and mi < cards.size():
					cards[mi]["flipped"] = false
					var mn: ToyWidgets.FeltMemoryCard = cards[mi]["node"]
					if is_instance_valid(mn):
						mn.play_mismatch_wobble()
						mn.set_flipped(false, true)
			flipped.clear()
			locked = false
			_sync_app_mirror()
		)

func tick_ambient_cameo(delta: float) -> void:
	if _app._current_screen != "memory" or locked:
		return
	if not is_instance_valid(_mem_root) or is_instance_valid(_active_cameo):
		return
	if is_instance_valid(_app._modal_layer) and _app._modal_layer.visible:
		return
	_next_cameo_timer -= delta
	if _next_cameo_timer <= 0.0:
		_next_cameo_timer = randf_range(14.0, 28.0)
		_active_cameo = BuddyMagic.spawn_friend_cameo(_app, _mem_root, _last_cameo_friend_id)
		if is_instance_valid(_active_cameo):
			_last_cameo_friend_id = _active_cameo.friend_id
			_active_cameo.friend_tapped.connect(func(fid: String):
				var f_ani := GameData.get_animal(fid)
				AudioMgr.speak_bilingual("Hi! I'm %s!" % f_ani["en"], "哈囉！我是%s！" % f_ani["zh"])
			)

func _win_session() -> void:
	GameState.bump_streak()
	GameState.record_completed_round()
	# Every completed Memory Match board (2, 3, or 6 pairs) offers visible self-pick gift choices!
	GameState.prepare_reward_choices()
	_app.show_screen("celebrate")
