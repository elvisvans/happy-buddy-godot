extends SceneTree

# Headless Contract & Acceptance Suite for Happy Buddy (R1-R4)
# Run:
#   Godot_v4.8-stable_win64_console.exe --headless --path "<repo>" --script "res://tests/verify_contracts.gd"

var _failures: Array[String] = []
var _checks: int = 0

var _ui_factory: GDScript
var _toy_widgets: GDScript
var _felt_stage: GDScript

func _check(cond: bool, msg: String) -> bool:
	_checks += 1
	if not cond:
		_failures.append(msg)
		printerr("[FAIL] ", msg)
	return cond

func _initialize() -> void:
	call_deferred("_run_all")

func _run_all() -> void:
	await process_frame
	await process_frame

	var game_data: Node = root.get_node_or_null("GameData")
	var game_state: Node = root.get_node_or_null("GameState")
	var audio_mgr: Node = root.get_node_or_null("AudioMgr")

	if not _check(game_data != null, "Autoload GameData not found"):
		_finish()
		return
	if not _check(game_state != null, "Autoload GameState not found"):
		_finish()
		return
	if not _check(audio_mgr != null, "Autoload AudioMgr not found"):
		_finish()
		return

	_ui_factory = load("res://scripts/ui_factory.gd") as GDScript
	_toy_widgets = load("res://scripts/toy_widgets.gd") as GDScript
	_felt_stage = load("res://scripts/felt_stage.gd") as GDScript
	if not _check(_ui_factory != null and _toy_widgets != null and _felt_stage != null, "Failed to load core scripts"):
		_finish()
		return

	# Snapshot GameState & raw save file so tests are non-destructive
	var save_existed := FileAccess.file_exists(game_state.SAVE_PATH)
	var save_bytes := PackedByteArray()
	if save_existed:
		var rf := FileAccess.open(game_state.SAVE_PATH, FileAccess.READ)
		if rf:
			save_bytes = rf.get_buffer(rf.get_length())
			rf.close()
	var state_snapshot: Dictionary = game_state.to_dict()

	_test_r1_data_and_state(game_data, game_state)
	_test_r2_find_textures_and_anchors(game_data)
	_test_r3_buddy_backgrounds(game_data)
	_test_r4_desktop_voices(game_data, audio_mgr)
	_test_r5_difficulty_tiers_and_branding(game_data)
	await _test_r1_runtime_memory_flow(game_data, game_state)

	# Restore GameState & save file cleanly
	game_state.apply_dict(state_snapshot)
	if save_existed:
		var wf := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
		if wf:
			wf.store_buffer(save_bytes)
			wf.close()
	elif FileAccess.file_exists(game_state.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game_state.SAVE_PATH))

	_finish()

func _finish() -> void:
	print("=== verify_contracts summary: %d checks, %d failures ===" % [_checks, _failures.size()])
	if not _failures.is_empty():
		for f in _failures:
			printerr("  * ", f)
		quit(1)
	else:
		print("ALL CONTRACT CHECKS PASSED")
		quit(0)

# ------------------------------------------------------------------------------
# R1: Data, State & Widget Contracts
# ------------------------------------------------------------------------------
func _test_r1_data_and_state(game_data: Node, game_state: Node) -> void:
	print("[R1] Checking GameData.MEMORY_ITEM_POOL, UI_STRINGS, GameState, FeltMemoryCard...")
	var pool_v: Variant = game_data.get("MEMORY_ITEM_POOL")
	if _check(pool_v is Array, "GameData.MEMORY_ITEM_POOL must exist and be an Array"):
		var pool: Array = pool_v
		_check(pool.size() == 24, "MEMORY_ITEM_POOL size expected 24, got %d" % pool.size())
		var seen := {}
		for raw_id in pool:
			var id := str(raw_id)
			_check(not seen.has(id), "Duplicate ID in MEMORY_ITEM_POOL: %s" % id)
			seen[id] = true
			_check(game_data.ITEMS.has(id), "MEMORY_ITEM_POOL ID missing from GameData.ITEMS: %s" % id)
			if game_data.ITEMS.has(id):
				var item: Dictionary = game_data.ITEMS[id]
				var icon_path: String = str(item.get("icon", ""))
				var resolved: Dictionary = _ui_factory.call("resolve_felt_path", icon_path)
				var res_path: String = str(resolved.get("path", ""))
				_check(bool(resolved.get("is_plush", false)), "Item %s did not resolve to plush felt asset (%s)" % [id, icon_path])
				_check(res_path.begins_with("res://assets/felt/items/") and res_path.ends_with(".png"),
					"Item %s resolved path unexpected: %s" % [id, res_path])
				_check(FileAccess.file_exists(res_path) or ResourceLoader.exists(res_path),
					"Item %s felt PNG missing on disk: %s" % [id, res_path])

	# Memory UI_STRINGS & TRAD_TO_SIMP
	var required_keys := [
		"mode_memory", "memory_title", "memory_sub_fmt", "memory_hint",
		"memory_size_2", "memory_size_3", "memory_size_6", "memory_restart",
		"memory_win_title", "memory_win_msg_fmt"
	]
	for k in required_keys:
		_check(game_data.UI_STRINGS.has(k), "GameData.UI_STRINGS missing key: %s" % k)
	var simp_probe: String = game_data.fmt_zh("配對翻張兩記憶樣步成功找牌", "simp")
	_check(simp_probe == "配对翻张两记忆样步成功找牌", "TRAD_TO_SIMP incomplete for Memory strings, got: %s" % simp_probe)

	# Regression: Simplified Chinese conversion on all 24 MEMORY_ITEM_POOL items (specifically sun -> 太阳, pizza -> 披萨)
	var expected_simp := {
		"apple": "苹果",
		"banana": "香蕉",
		"carrot": "红萝卜",
		"cookie": "饼干",
		"fish": "鱼",
		"milk": "牛奶",
		"ball": "球",
		"hat": "帽子",
		"shoes": "鞋子",
		"dress": "裙子",
		"car": "汽车",
		"tree": "大树",
		"flower": "花朵",
		"star": "星星",
		"sun": "太阳",
		"moon": "月亮",
		"cake": "蛋糕",
		"strawberry": "草莓",
		"watermelon": "西瓜",
		"pizza": "披萨",
		"bike": "脚踏车",
		"rocket": "火箭",
		"umbrella": "雨伞",
		"gift": "礼物",
	}
	_check(game_data.fmt_zh(game_data.get_item("sun")["zh"], "simp") == "太阳",
		"Expected sun in simp to be '太阳', got '%s'" % game_data.fmt_zh(game_data.get_item("sun")["zh"], "simp"))
	_check(game_data.fmt_zh(game_data.get_item("pizza")["zh"], "simp") == "披萨",
		"Expected pizza in simp to be '披萨', got '%s'" % game_data.fmt_zh(game_data.get_item("pizza")["zh"], "simp"))
	if pool_v is Array:
		for raw_id in (pool_v as Array):
			var mid := str(raw_id)
			var m_item: Dictionary = game_data.get_item(mid)
			var got_simp: String = game_data.fmt_zh(str(m_item.get("zh", "")), "simp")
			var exp_s: String = str(expected_simp.get(mid, ""))
			_check(exp_s != "" and got_simp == exp_s,
				"MEMORY_ITEM_POOL item '%s' simp mismatch: expected '%s', got '%s'" % [mid, exp_s, got_simp])

	# GameState memory properties & unlock_any_reward()
	_check(game_state.get("memory_pairs") != null, "GameState missing memory_pairs")
	_check(game_state.get("memory_moves") != null, "GameState missing memory_moves")
	_check(game_state.get("memory_matched") != null, "GameState missing memory_matched")
	_check(game_state.has_method("unlock_any_reward"), "GameState missing unlock_any_reward()")

	for psz in [2, 3, 6]:
		game_state.set("memory_pairs", psz)
		var d: Dictionary = game_state.to_dict()
		_check(int(d.get("memory_pairs", -1)) == psz, "GameState.to_dict() did not persist memory_pairs=%d" % psz)
		game_state.set("memory_pairs", 2)
		game_state.apply_dict(d)
		_check(int(game_state.get("memory_pairs")) == psz, "GameState.apply_dict() did not restore memory_pairs=%d" % psz)

	if game_state.has_method("unlock_any_reward"):
		game_state.unlocked_stickers.clear()
		game_state.unlocked_music.clear()
		game_state.unlock_min = 999
		var rw: Dictionary = game_state.unlock_any_reward()
		_check(not rw.is_empty(), "GameState.unlock_any_reward() must unlock a reward regardless of unlock_min")
		_check(rw.get("type", "") in ["sticker", "music"], "unlock_any_reward() returned invalid reward type: %s" % str(rw))
		_check(game_state.last_reward == rw, "unlock_any_reward() must store result in GameState.last_reward")

		# Exhaust all stickers and unlockable music -> should return {}
		for st in game_data.all_stickers():
			if not (st["id"] in game_state.unlocked_stickers):
				game_state.unlocked_stickers.append(st["id"])
		for mu in game_data.UNLOCK_MUSIC:
			if not (mu["id"] in game_state.unlocked_music):
				game_state.unlocked_music.append(mu["id"])
		var rw_empty: Dictionary = game_state.unlock_any_reward()
		_check(rw_empty.is_empty(), "unlock_any_reward() must return {} when all prizes are collected")

	# ToyWidgets.FeltMemoryCard existence & basic API
	var tw_consts := _toy_widgets.get_script_constant_map()
	var fmc_cls: GDScript = tw_consts.get("FeltMemoryCard", null) as GDScript
	if _check(fmc_cls != null, "ToyWidgets.FeltMemoryCard class missing"):
		var card: Control = fmc_cls.new() as Control
		_check(card != null, "Failed to instantiate ToyWidgets.FeltMemoryCard")
		if card:
			root.add_child(card)
			var sample_item: Dictionary = game_data.get_item("apple")
			if card.has_method("setup"):
				card.call("setup", 0, sample_item, "Apple")
			_check(card.get("flipped") != null, "FeltMemoryCard missing flipped property")
			_check(card.get("matched") != null, "FeltMemoryCard missing matched property")
			_check(card.get("item_data") is Dictionary and str(card.get("item_data").get("id", "")) == "apple",
				"FeltMemoryCard.item_data should store item dictionary with id='apple'")
			if card.has_method("set_flipped"):
				card.call("set_flipped", true, false)
				_check(bool(card.get("flipped")) == true, "FeltMemoryCard.set_flipped(true) did not set flipped=true")
				card.call("set_flipped", false, false)
				_check(bool(card.get("flipped")) == false, "FeltMemoryCard.set_flipped(false) did not set flipped=false")
			if card.has_method("set_matched"):
				card.call("set_matched", true)
				_check(bool(card.get("matched")) == true, "FeltMemoryCard.set_matched(true) did not set matched=true")
			card.queue_free()

# ------------------------------------------------------------------------------
# R1 Runtime: Memory Match Flow, Board Sizes, Mismatch & Generation-Token Guard
# ------------------------------------------------------------------------------
func _test_r1_runtime_memory_flow(game_data: Node, game_state: Node) -> void:
	print("[R1-Runtime] Instantiating main.tscn and driving Memory Match flow...")
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	if not _check(main_scene != null, "Failed to load res://scenes/main.tscn"):
		return
	var main := main_scene.instantiate() as Control
	if not _check(main != null, "Failed to instantiate main.tscn"):
		return
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# Check Village Hub 6th landmark ("memory") — filter strictly to VillageLandmark instances
	var tw_consts := _toy_widgets.get_script_constant_map()
	var lm_cls: Variant = tw_consts.get("VillageLandmark", null)
	var landmarks := _find_nodes_by_prop_and_class(main, "kind", "memory", lm_cls)
	_check(landmarks.size() == 1, "Village Hub should have exactly 1 VillageLandmark with kind='memory', found %d" % landmarks.size())
	if not landmarks.is_empty():
		var lm: Control = landmarks[0]
		lm.emit_signal("activated", lm.global_position + lm.size * 0.5)
		for _w in range(25):
			await create_timer(0.05).timeout
			if str(main.get("_current_screen")) == "memory":
				break
		_check(game_state.mode == "memory", "Activating memory landmark must set GameState.mode='memory', got '%s'" % game_state.mode)
		_check(str(main.get("_current_screen")) == "memory", "Activating memory landmark must open 'memory' screen, got '%s'" % str(main.get("_current_screen")))
	else:
		game_state.mode = "memory"
		main.show_screen("memory", false)
		await process_frame

	# Verify 2-pair, 3-pair, and 6-pair boards
	var pool: Array = game_data.get("MEMORY_ITEM_POOL") if game_data.get("MEMORY_ITEM_POOL") is Array else []
	var expected_cols := {2: 2, 3: 3, 6: 4}
	for psz in [2, 3, 6]:
		if main.has_method("_start_memory_board"):
			main.call("_start_memory_board", psz)
		else:
			game_state.set("memory_pairs", psz)
			main.show_screen("memory", false)
		await process_frame
		await process_frame

		_check(int(game_state.get("memory_pairs")) == psz, "Expected memory_pairs=%d, got %s" % [psz, str(game_state.get("memory_pairs"))])
		_check(int(game_state.get("memory_moves")) == 0, "Expected memory_moves=0 on fresh board")
		_check(int(game_state.get("memory_matched")) == 0, "Expected memory_matched=0 on fresh board")

		var cards := _find_memory_cards(main)
		_check(cards.size() == psz * 2, "For %d pairs expected %d FeltMemoryCards, got %d" % [psz, psz * 2, cards.size()])

		if not cards.is_empty():
			var grid := cards[0].get_parent() as GridContainer
			if _check(grid != null, "FeltMemoryCard parent should be a GridContainer"):
				_check(grid.columns == expected_cols[psz], "For %d pairs expected %d columns, got %d" % [psz, expected_cols[psz], grid.columns])

			var id_counts := {}
			for c in cards:
				var cid := _card_item_id(c)
				_check(cid != "", "Card missing item_data['id']")
				id_counts[cid] = int(id_counts.get(cid, 0)) + 1
				if not pool.is_empty():
					_check(cid in pool, "Card item_id '%s' not in MEMORY_ITEM_POOL" % cid)
			_check(id_counts.size() == psz, "Expected %d distinct pairs on %d-pair board, got %d" % [psz, psz, id_counts.size()])
			for cid in id_counts:
				_check(id_counts[cid] == 2, "Item '%s' appeared %d times (expected 2)" % [cid, id_counts[cid]])

			# Buddy companion non-overlap check
			var buddy := main.get("_play_buddy") as Control
			if _check(is_instance_valid(buddy), "Memory screen missing _play_buddy companion") and grid != null:
				var b_rect := buddy.get_global_rect()
				for c in cards:
					_check(not b_rect.intersects(c.get_global_rect()),
						"Memory buddy overlaps card '%s' (%s vs %s)" % [_card_item_id(c), str(b_rect), str(c.get_global_rect())])

	# Test mismatch reset + generation-token guard + 2-pair & 3-pair win celebrate flows
	if main.has_method("_start_memory_board"):
		main.call("_start_memory_board", 2)
		await process_frame
		var cards := _find_memory_cards(main)
		if cards.size() == 4:
			var pair_map := {}
			for c in cards:
				var cid := _card_item_id(c)
				if not pair_map.has(cid):
					pair_map[cid] = []
				pair_map[cid].append(c)
			var keys := pair_map.keys()
			var p0: Array = pair_map[keys[0]]
			var p1: Array = pair_map[keys[1]]

			# 1. Mismatch + Restart generation-token cancellation
			_tap_memory_card(p0[0])
			_tap_memory_card(p1[0])
			await process_frame
			_check(int(game_state.get("memory_moves")) == 1, "Mismatch should increment memory_moves to 1")
			var gen_before := int(main.get("_memory_board_gen"))
			main.call("_start_memory_board", 2)
			await process_frame
			_check(int(main.get("_memory_board_gen")) > gen_before, "_start_memory_board must increment _memory_board_gen")
			await create_timer(1.05).timeout
			_check(not bool(main.get("_memory_locked")), "Stale mismatch timer must not lock new board")

			# 2. Full mismatch wait & flip-back recovery
			cards = _find_memory_cards(main)
			pair_map.clear()
			for c in cards:
				var cid := _card_item_id(c)
				if not pair_map.has(cid):
					pair_map[cid] = []
				pair_map[cid].append(c)
			keys = pair_map.keys()
			p0 = pair_map[keys[0]]
			p1 = pair_map[keys[1]]
			_tap_memory_card(p0[0])
			_tap_memory_card(p1[0])
			await process_frame
			_check(bool(main.get("_memory_locked")), "Board should briefly lock during mismatch reveal")
			await create_timer(1.05).timeout
			_check(not bool(main.get("_memory_locked")), "Board must unlock after mismatch flip-back")
			_check(not bool(p0[0].get("flipped")) and not bool(p1[0].get("flipped")), "Mismatched cards must flip back face-down")

			# 3. Win 2-pair board -> NO reward unlocked, celebrate hides %d/%d score, shows memory_hint
			_tap_memory_card(p0[0])
			_tap_memory_card(p0[1])
			_tap_memory_card(p1[0])
			_tap_memory_card(p1[1])
			await process_frame
			_check(int(game_state.get("memory_matched")) == 2, "Matching all 2 pairs must set memory_matched=2")
			for _w in range(36):
				await create_timer(0.05).timeout
				if str(main.get("_current_screen")) == "celebrate":
					break
			_check(str(main.get("_current_screen")) == "celebrate", "Winning 2-pair Memory board must transition to celebrate screen")
			_check(game_state.last_reward.is_empty(), "Winning 2-pair Memory board must NOT unlock a reward (last_reward must be empty)")
			var lbl_texts := _collect_label_texts(main)
			var keep_trying_zh: String = str(game_data.t("keep_trying_prize", "zh", game_state.zh_script)).replace("%d", str(game_state.unlock_min))
			var keep_trying_en: String = str(game_data.t("keep_trying_prize", "en", game_state.zh_script)).replace("%d", str(game_state.unlock_min))
			_check(not (keep_trying_zh in lbl_texts) and not (keep_trying_en in lbl_texts),
				"Memory celebrate screen must never show keep_trying_prize")

			# 4. Win-timer generation-token cancellation when navigating Home before 0.85s
			main.show_screen("memory", false)
			await process_frame
			cards = _find_memory_cards(main)
			pair_map.clear()
			for c in cards:
				var cid := _card_item_id(c)
				if not pair_map.has(cid):
					pair_map[cid] = []
				pair_map[cid].append(c)
			for k in pair_map:
				_tap_memory_card(pair_map[k][0])
				_tap_memory_card(pair_map[k][1])
			await process_frame
			main.show_screen("title", false)
			await create_timer(1.05).timeout
			_check(str(main.get("_current_screen")) == "title", "Leaving Memory before win timer fires must cancel transition to celebrate")

			# 5. Win 3-pair board -> unlocks a reward when prizes remain
			game_state.unlocked_stickers.clear()
			game_state.unlocked_music.clear()
			game_state.mode = "memory"
			game_state.set("memory_pairs", 3)
			main.show_screen("memory", false)
			await process_frame
			cards = _find_memory_cards(main)
			if _check(cards.size() == 6, "3-pair board should have 6 cards"):
				pair_map.clear()
				for c in cards:
					var cid := _card_item_id(c)
					if not pair_map.has(cid):
						pair_map[cid] = []
					pair_map[cid].append(c)
				for k in pair_map:
					_tap_memory_card(pair_map[k][0])
					_tap_memory_card(pair_map[k][1])
				for _w in range(36):
					await create_timer(0.05).timeout
					if str(main.get("_current_screen")) == "celebrate":
						break
				_check(str(main.get("_current_screen")) == "celebrate", "Winning 3-pair board must reach celebrate screen")
				_check(not game_state.last_reward.is_empty(), "Winning 3-pair Memory board must unlock a reward via unlock_any_reward()")

	# 6. Regression: Memory Match HUD formatting in lang="both", "en", and "zh" + _memory_lang_btn toggle
	game_state.set_lang("both")
	game_state.mode = "memory"
	game_state.set("memory_pairs", 2)
	main.show_screen("memory", false)
	await process_frame
	await process_frame
	var sub_lbl: Label = main.get("_memory_sub_lbl") as Label
	if _check(is_instance_valid(sub_lbl), "Memory screen missing _memory_sub_lbl"):
		_check(not ("%d" in sub_lbl.text), "Memory HUD subtitle in lang='both' must not contain literal '%%d', got: '%s'" % sub_lbl.text)
		_check("0/2" in sub_lbl.text, "Memory HUD subtitle in lang='both' must show '0/2', got: '%s'" % sub_lbl.text)
		_check("/" in sub_lbl.text and "Tap two cards" in sub_lbl.text,
			"Memory HUD subtitle in lang='both' should render both ZH and EN text, got: '%s'" % sub_lbl.text)

		var b_cards := _find_memory_cards(main)
		if _check(b_cards.size() == 4, "Expected 4 cards on 2-pair board for lang='both' HUD regression"):
			var b_pairs := {}
			for c in b_cards:
				var cid := _card_item_id(c)
				if not b_pairs.has(cid):
					b_pairs[cid] = []
				b_pairs[cid].append(c)
			var first_key: String = str(b_pairs.keys()[0])
			_tap_memory_card(b_pairs[first_key][0])
			_tap_memory_card(b_pairs[first_key][1])
			await process_frame
			_check(int(game_state.get("memory_matched")) == 1, "Matching 1 pair should set memory_matched=1")
			_check(not ("%d" in sub_lbl.text), "Updated Memory HUD subtitle in lang='both' must not contain literal '%%d', got: '%s'" % sub_lbl.text)
			_check("1/2" in sub_lbl.text and "Tap two cards to match! 1/2" in sub_lbl.text and "1/2" in sub_lbl.text.split(" / ")[0],
				"Updated Memory HUD subtitle in lang='both' must show '1/2' in both languages, got: '%s'" % sub_lbl.text)

			# Cycle languages via _memory_lang_btn and verify _update_memory_texts() produces clean text for zh, en, both
			var lang_btn: Button = main.get("_memory_lang_btn") as Button
			if _check(is_instance_valid(lang_btn), "Memory screen missing _memory_lang_btn"):
				for _step in range(3):
					lang_btn.emit_signal("pressed")
					await process_frame
					_check(not ("%d" in sub_lbl.text),
						"Memory HUD subtitle after lang switch (%s) must not contain literal '%%d', got: '%s'" % [game_state.lang, sub_lbl.text])
					_check("1/2" in sub_lbl.text,
						"Memory HUD subtitle after lang switch (%s) must contain '1/2', got: '%s'" % [game_state.lang, sub_lbl.text])

			if main.has_method("_update_memory_texts"):
				for test_lang in ["en", "zh", "both"]:
					game_state.set_lang(test_lang)
					main.call("_update_memory_texts")
					await process_frame
					_check(not ("%d" in sub_lbl.text),
						"_update_memory_texts() in lang='%s' must not contain literal '%%d', got: '%s'" % [test_lang, sub_lbl.text])
					_check("1/2" in sub_lbl.text,
						"_update_memory_texts() in lang='%s' must contain '1/2', got: '%s'" % [test_lang, sub_lbl.text])

	main.queue_free()
	await process_frame
	await process_frame

func _card_item_id(card: Control) -> String:
	var item_d: Variant = card.get("item_data")
	if item_d is Dictionary:
		return str((item_d as Dictionary).get("id", ""))
	return ""

func _tap_memory_card(card: Control) -> void:
	if card.has_signal("card_tapped"):
		card.emit_signal("card_tapped", int(card.get("card_index")))
	elif card.has_signal("tapped"):
		card.emit_signal("tapped")
	else:
		var btn := _find_first_button(card)
		if btn:
			btn.emit_signal("pressed")

func _find_first_button(n: Node) -> Button:
	if n is Button:
		return n as Button
	for ch in n.get_children():
		var b := _find_first_button(ch)
		if b:
			return b
	return null

func _find_memory_cards(n: Node) -> Array:
	var out: Array = []
	var tw_consts := _toy_widgets.get_script_constant_map()
	var fmc_cls: Variant = tw_consts.get("FeltMemoryCard", null)
	if fmc_cls != null and is_instance_of(n, fmc_cls):
		out.append(n)
	for ch in n.get_children():
		out.append_array(_find_memory_cards(ch))
	return out

func _find_nodes_by_prop_and_class(n: Node, prop: String, val: Variant, cls: Variant) -> Array:
	var out: Array = []
	if n.get(prop) == val and (cls == null or is_instance_of(n, cls)):
		out.append(n)
	for ch in n.get_children():
		out.append_array(_find_nodes_by_prop_and_class(ch, prop, val, cls))
	return out

func _collect_label_texts(n: Node) -> Array[String]:
	var out: Array[String] = []
	if n is Label:
		out.append((n as Label).text)
	for ch in n.get_children():
		out.append_array(_collect_label_texts(ch))
	return out

# ------------------------------------------------------------------------------
# R2: Find Things 9 Distinct Scenes & Semantic Anchors
# ------------------------------------------------------------------------------
func _test_r2_find_textures_and_anchors(game_data: Node) -> void:
	print("[R2] Checking all 9 Find Things scene textures and FIND_ITEM_ANCHORS...")
	_check(game_data.FIND_SCENES.size() == 9, "Expected 9 FIND_SCENES, got %d" % game_data.FIND_SCENES.size())

	var stage_consts := _felt_stage.get_script_constant_map()
	var scene_textures: Dictionary = stage_consts.get("SCENE_TEXTURES", {})

	var used_paths := {}
	for sc in game_data.FIND_SCENES:
		var sid: String = sc["id"]
		var skey := "room_" + sid
		_check(scene_textures.has(skey), "FeltStage.SCENE_TEXTURES missing key: %s" % skey)
		if scene_textures.has(skey):
			var p: String = scene_textures[skey]
			_check(p.begins_with("res://assets/felt/scenes/") and p.ends_with(".jpg"),
				"Find scene %s must map to a felt .jpg texture, got: %s" % [skey, p])
			_check(not used_paths.has(p), "Duplicate texture path '%s' reused for Find scene '%s' (already used by '%s')" % [p, sid, str(used_paths.get(p, ""))])
			used_paths[p] = sid
			_check(FileAccess.file_exists(p) or ResourceLoader.exists(p), "Find scene texture missing on disk: %s" % p)

	# Verify Main.FIND_ITEM_ANCHORS
	var main_script := load("res://scripts/main.gd") as GDScript
	if not _check(main_script != null, "Failed to load res://scripts/main.gd"):
		return
	var consts := main_script.get_script_constant_map()
	if not _check(consts.has("FIND_ITEM_ANCHORS"), "Main script missing const FIND_ITEM_ANCHORS"):
		return
	var all_anchors: Dictionary = consts["FIND_ITEM_ANCHORS"]

	for sc in game_data.FIND_SCENES:
		var sid: String = sc["id"]
		if not _check(all_anchors.has(sid), "FIND_ITEM_ANCHORS missing scene '%s'" % sid):
			continue
		var scene_anchors: Dictionary = all_anchors[sid]
		var props: Array = sc["props"]
		var pts: Array[Vector2] = []
		for pid in props:
			if not _check(scene_anchors.has(pid), "FIND_ITEM_ANCHORS['%s'] missing prop '%s'" % [sid, pid]):
				continue
			var pt: Variant = scene_anchors[pid]
			if not _check(pt is Vector2, "Anchor %s.%s must be Vector2" % [sid, pid]):
				continue
			var v: Vector2 = pt
			_check(v.x >= 0.06 and v.x <= 0.94 and v.y >= 0.10 and v.y <= 0.90,
				"Anchor %s.%s out of bounds [0.06..0.94, 0.10..0.90]: %s" % [sid, pid, str(v)])
			_check(not (v.x < 0.16 and v.y < 0.25),
				"Anchor %s.%s enters top-left buddy safe zone (nx<0.16 & ny<0.25): %s" % [sid, pid, str(v)])
			pts.append(v)

		for i in range(pts.size()):
			for j in range(i + 1, pts.size()):
				var d := pts[i].distance_to(pts[j])
				_check(d >= 0.14,
					"FIND_ITEM_ANCHORS['%s'] props '%s' and '%s' too close: dist=%.3f (< 0.14)" % [sid, props[i], props[j], d])

# ------------------------------------------------------------------------------
# R3: Per-Buddy Matching Backgrounds
# ------------------------------------------------------------------------------
func _test_r3_buddy_backgrounds(game_data: Node) -> void:
	print("[R3] Checking 7 per-buddy backgrounds...")
	_check(game_data.ANIMALS.size() == 7, "Expected 7 buddies in GameData.ANIMALS, got %d" % game_data.ANIMALS.size())
	var stage_consts := _felt_stage.get_script_constant_map()
	var scene_textures: Dictionary = stage_consts.get("SCENE_TEXTURES", {})
	var stage_probe: Node = _felt_stage.new()
	var has_getter := stage_probe.has_method("get_buddy_scene_key")
	_check(has_getter, "FeltStage missing get_buddy_scene_key()")

	var seen_keys := {}
	var seen_paths := {}
	for a in game_data.ANIMALS:
		var aid: String = a["id"]
		var skey: String = str(stage_probe.call("get_buddy_scene_key", aid)) if has_getter else ""
		_check(skey != "" and skey != "playroom", "FeltStage.get_buddy_scene_key('%s') missing or fell back to 'playroom': '%s'" % [aid, skey])
		_check(not seen_keys.has(skey), "Duplicate buddy scene key '%s' for '%s'" % [skey, aid])
		seen_keys[skey] = aid

		_check(scene_textures.has(skey), "FeltStage.SCENE_TEXTURES missing buddy key '%s'" % skey)
		if scene_textures.has(skey):
			var p: String = scene_textures[skey]
			_check(p.begins_with("res://assets/felt/scenes/") and p.ends_with(".jpg"),
				"Buddy scene '%s' must map to a felt .jpg texture, got: %s" % [skey, p])
			_check(not seen_paths.has(p), "Duplicate buddy scene texture '%s' for '%s'" % [p, aid])
			seen_paths[p] = aid
			_check(FileAccess.file_exists(p) or ResourceLoader.exists(p), "Buddy scene texture missing on disk: %s" % p)
	stage_probe.free()

# ------------------------------------------------------------------------------
# R4: Distinct Female Voices & Male-Voice Exclusion (Desktop)
# ------------------------------------------------------------------------------
func _test_r4_desktop_voices(game_data: Node, audio_mgr: Node) -> void:
	print("[R4] Checking 7 distinct female profiles & male-voice exclusion on AudioMgr...")
	_check(audio_mgr.has_method("get_buddy_voice_profile"), "AudioMgr missing get_buddy_voice_profile()")
	_check(audio_mgr.has_method("is_male_voice_name"), "AudioMgr missing is_male_voice_name()")
	_check(audio_mgr.has_method("select_female_voice_from_list"), "AudioMgr missing select_female_voice_from_list()")

	if audio_mgr.has_method("get_buddy_voice_profile"):
		var sigs := {}
		for a in game_data.ANIMALS:
			var aid: String = a["id"]
			var prof: Dictionary = audio_mgr.get_buddy_voice_profile(aid)
			for req_k in ["en_pitch", "en_rate", "zh_pitch", "zh_rate", "en_prefs", "zh_prefs"]:
				_check(prof.has(req_k), "Profile for '%s' missing key '%s'" % [aid, req_k])
			var sig := "%s|%s|%s|%s|%s|%s" % [
				str(prof.get("en_pitch", "")), str(prof.get("en_rate", "")),
				str(prof.get("zh_pitch", "")), str(prof.get("zh_rate", "")),
				str(prof.get("en_prefs", [])), str(prof.get("zh_prefs", []))
			]
			_check(not sigs.has(sig), "Buddy '%s' shares duplicate voice profile with '%s'" % [aid, str(sigs.get(sig, ""))])
			sigs[sig] = aid

	if audio_mgr.has_method("is_male_voice_name"):
		for mname in ["Microsoft David Desktop", "Daniel", "Mark", "Guy", "George", "Kangkang (zh-CN Male)"]:
			_check(audio_mgr.is_male_voice_name(mname), "is_male_voice_name('%s') must return true" % mname)
		for fname in ["Microsoft Zira Desktop", "Microsoft Tracy Desktop", "Samantha", "Female", "Google US English Female"]:
			_check(not audio_mgr.is_male_voice_name(fname), "is_male_voice_name('%s') must return false" % fname)

	if audio_mgr.has_method("select_female_voice_from_list"):
		var synth := [
			{"id": "david", "name": "Microsoft David Desktop", "language": "en-US"},
			{"id": "kangkang", "name": "Kangkang (zh-CN Male)", "language": "zh-CN"},
			{"id": "zira", "name": "Microsoft Zira Desktop", "language": "en-US"},
			{"id": "tracy", "name": "Microsoft Tracy Desktop (zh-HK)", "language": "zh-HK"},
		]
		var picked_en: String = audio_mgr.select_female_voice_from_list(synth, false, "mandarin", "bunny")
		_check(picked_en == "zira", "Expected 'zira' for EN synthetic list, got '%s'" % picked_en)
		var picked_zh_man: String = audio_mgr.select_female_voice_from_list(synth, true, "mandarin", "bunny")
		_check(picked_zh_man == "tracy", "Expected 'tracy' for ZH mandarin when Kangkang is male, got '%s'" % picked_zh_man)
		var picked_zh_can: String = audio_mgr.select_female_voice_from_list(synth, true, "cantonese", "cat")
		_check(picked_zh_can == "tracy", "Expected 'tracy' for ZH cantonese, got '%s'" % picked_zh_can)

		var male_only := [
			{"id": "david", "name": "Microsoft David Desktop", "language": "en-US"},
			{"id": "daniel", "name": "Daniel", "language": "en-GB"},
			{"id": "kangkang", "name": "Kangkang (zh-CN Male)", "language": "zh-CN"},
		]
		_check(audio_mgr.select_female_voice_from_list(male_only, false, "mandarin", "bunny") == "",
			"Male-only EN list must return ''")
		_check(audio_mgr.select_female_voice_from_list(male_only, true, "mandarin", "bunny") == "",
			"Male-only ZH list must return ''")

# ------------------------------------------------------------------------------
# R5: 3-Tier Difficulty Classification & Universal "Happy Buddy" Branding
# ------------------------------------------------------------------------------
func _test_r5_difficulty_tiers_and_branding(game_data: Node) -> void:
	print("[R5] Checking 3-tier difficulty separation, item integrity & universal branding...")
	# 1. Zero Chacha / 茶茶 in UI_STRINGS and ROUNDS
	for k in game_data.UI_STRINGS:
		var entry: Dictionary = game_data.UI_STRINGS[k]
		var en_s: String = str(entry.get("en", "")).to_lower()
		var zh_s: String = str(entry.get("zh", ""))
		_check(not ("chacha" in en_s) and not ("茶茶" in zh_s),
			"UI_STRINGS['%s'] must not reference Chacha/茶茶: %s" % [k, str(entry)])
	_check(game_data.UI_STRINGS["app_title"]["en"] == "Happy Buddy", "app_title en should be 'Happy Buddy'")
	_check(game_data.UI_STRINGS["app_title"]["zh"] == "快樂夥伴", "app_title zh should be '快樂夥伴'")
	for req_k in ["step1_pick_level", "step2_pick_topic", "step2_pick_room"]:
		_check(game_data.UI_STRINGS.has(req_k), "UI_STRINGS missing playboard step key: %s" % req_k)

	# 2. Every round has valid items, valid tier bounds, and zero Chacha/茶茶
	for r in game_data.ROUNDS:
		var rid: String = str(r.get("id", ""))
		var mn: int = int(r.get("min_level", 1))
		var mx: int = int(r.get("max_level", 3))
		_check(mn >= 1 and mn <= 3 and mx >= mn and mx <= 3, "Round '%s' has invalid tier bounds (%d..%d)" % [rid, mn, mx])
		for fld in ["prompt_en", "prompt_zh", "praise_en", "praise_zh"]:
			var s := str(r.get(fld, ""))
			_check(not ("chacha" in s.to_lower()) and not ("茶茶" in s), "Round '%s.%s' references Chacha/茶茶" % [rid, fld])
		var corr: Array = r.get("correct", [])
		var wrong: Array = r.get("wrong", [])
		_check(not corr.is_empty(), "Round '%s' has empty correct array" % rid)
		_check(wrong.size() >= 3, "Round '%s' needs >= 3 wrong items for 4-choice mode, got %d" % [rid, wrong.size()])
		for cid in corr:
			_check(game_data.ITEMS.has(cid), "Round '%s' correct item missing from ITEMS: %s" % [rid, str(cid)])
		for wid in wrong:
			_check(game_data.ITEMS.has(wid), "Round '%s' wrong item missing from ITEMS: %s" % [rid, str(wid)])
		var vis: Dictionary = r.get("visual", {})
		if vis.has("item_id"):
			_check(game_data.ITEMS.has(vis["item_id"]), "Round '%s' visual item missing: %s" % [rid, str(vis["item_id"])])
		if vis.has("seq"):
			for sid in vis["seq"]:
				_check(game_data.ITEMS.has(sid), "Round '%s' pattern item missing: %s" % [rid, str(sid)])

	# 3. Every category x animal x level (1, 2, 3) has dedicated exact-tier rounds with clean separation
	for cat in game_data.CATEGORIES:
		var cid: String = cat["id"]
		for lv in [1, 2, 3]:
			var p: Array = game_data.get_rounds_for(cid, "bunny", lv)
			_check(not p.is_empty(), "Category '%s' level %d returned empty pool" % [cid, lv])
			for r in p:
				var mn: int = int(r.get("min_level", 1))
				var mx: int = int(r.get("max_level", 3))
				_check(lv >= mn and lv <= mx, "Category '%s' level %d leaked out-of-tier round '%s' (%d..%d)" % [cid, lv, str(r.get("id", "")), mn, mx])
	for ani in game_data.ANIMALS:
		var aid: String = ani["id"]
		for lv in [1, 2, 3]:
			var tp: Array = game_data.get_rounds_for("treats", aid, lv)
			_check(tp.size() >= 2, "Treats for '%s' level %d should have >= 2 rounds, got %d" % [aid, lv, tp.size()])
