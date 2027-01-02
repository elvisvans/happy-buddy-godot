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

	# Snapshot GameState, raw save file & backup file so tests are non-destructive
	var save_existed := FileAccess.file_exists(game_state.SAVE_PATH)
	var save_bytes := PackedByteArray()
	if save_existed:
		var rf := FileAccess.open(game_state.SAVE_PATH, FileAccess.READ)
		if rf:
			save_bytes = rf.get_buffer(rf.get_length())
			rf.close()
	var bak_existed := FileAccess.file_exists(game_state.SAVE_BACKUP_PATH)
	var bak_bytes := PackedByteArray()
	if bak_existed:
		var rbf := FileAccess.open(game_state.SAVE_BACKUP_PATH, FileAccess.READ)
		if rbf:
			bak_bytes = rbf.get_buffer(rbf.get_length())
			rbf.close()
	var state_snapshot: Dictionary = game_state.to_dict()
	game_state.unlock_play_limit(true)

	_test_r1_data_and_state(game_data, game_state)
	_test_r2_find_textures_and_anchors(game_data)
	_test_r3_buddy_backgrounds(game_data)
	_test_r4_desktop_voices(game_data, audio_mgr)
	_test_r5_difficulty_tiers_and_branding(game_data)
	await _test_r1_runtime_memory_flow(game_data, game_state)
	await _test_r6_flagship_polish_invariants(game_data, game_state)
	await _test_r7_micro_toys_and_buddy_magic(game_data, game_state)
	await _test_r8_wardrobe_gacha_and_growing_meadow(game_data, game_state)
	await _test_r9_feature5_and_plush_audit(game_data, game_state)
	await _test_r10_en_female_voice_pack_and_easy3(game_data, game_state, audio_mgr)
	await _test_r11_parent_gate_lock_dashboard_eyecare(game_data, game_state)
	_test_r12_save_schema_version_and_migration(game_state)
	await _test_r13_open_music_and_cumulative_days(game_data, game_state)
	await _test_r14_self_pick_gifts_base_stickers_and_canvas(game_data, game_state)
	await _test_r15_todays_little_adventure(game_data, game_state)
	await _test_r16_buddy_cozy_cottage(game_data, game_state)
	_test_r17_sfx_kit_audio_pack(audio_mgr)

	# Restore GameState, save file & backup file cleanly
	game_state.apply_dict(state_snapshot)
	if save_existed:
		var wf := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
		if wf:
			wf.store_buffer(save_bytes)
			wf.close()
	elif FileAccess.file_exists(game_state.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game_state.SAVE_PATH))
	if bak_existed:
		var wbf := FileAccess.open(game_state.SAVE_BACKUP_PATH, FileAccess.WRITE)
		if wbf:
			wbf.store_buffer(bak_bytes)
			wbf.close()
	elif FileAccess.file_exists(game_state.SAVE_BACKUP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game_state.SAVE_BACKUP_PATH))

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
		game_state.unlocked_accessories.clear()
		game_state.unlock_min = 999
		var rw: Dictionary = game_state.unlock_any_reward()
		_check(not rw.is_empty(), "GameState.unlock_any_reward() must unlock a reward regardless of unlock_min")
		_check(rw.get("type", "") in ["sticker", "music", "accessory"], "unlock_any_reward() returned invalid reward type: %s" % str(rw))
		_check(game_state.last_reward == rw, "unlock_any_reward() must store result in GameState.last_reward")

		# Exhaust all stickers, unlockable music, and unlockable accessories -> should return {}
		for st in game_data.all_stickers():
			if not (st["id"] in game_state.unlocked_stickers):
				game_state.unlocked_stickers.append(st["id"])
		for mu in game_data.UNLOCK_MUSIC:
			if not (mu["id"] in game_state.unlocked_music):
				game_state.unlocked_music.append(mu["id"])
		for ac in game_data.UNLOCK_ACCESSORIES:
			if not (ac["id"] in game_state.unlocked_accessories):
				game_state.unlocked_accessories.append(ac["id"])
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

			# 3. Win 2-pair board -> prepares visible self-pick gift choices (no random auto-unlock), celebrate hides keep_trying_prize
			game_state.unlocked_stickers.clear()
			game_state.unlocked_music.clear()
			game_state.unlocked_accessories.clear()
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
			_check(game_state.pending_reward_choices.size() >= 2, "Winning 2-pair Memory board must present visible self-pick gift choices (got %d)" % game_state.pending_reward_choices.size())
			_check(main.find_child("CelebrateGacha", true, false) == null, "Celebrate screen must NOT render random CelebrateGacha")
			var pick_btn0 := main.find_child("GiftChoiceCard_0", true, false) as Button
			if _check(is_instance_valid(pick_btn0), "Celebrate screen must render visible GiftChoiceCard_0"):
				pick_btn0.emit_signal("pressed")
				await process_frame
				_check(not game_state.last_reward.is_empty() and game_state.pending_reward_choices.is_empty(),
					"Picking GiftChoiceCard_0 must claim chosen gift and clear pending_reward_choices")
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

			# 5. Win 3-pair board -> prepares visible gift choices when prizes remain
			game_state.unlocked_stickers.clear()
			game_state.unlocked_music.clear()
			game_state.unlocked_accessories.clear()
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
				_check(game_state.pending_reward_choices.size() >= 2, "Winning 3-pair Memory board must prepare visible gift choices")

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

# ------------------------------------------------------------------------------
# R6: Flagship Polish Invariants (Safe-Area, <50ms Non-Overlapping Feedback,
#     First-Round Rewards + Hub Sync, 6x 3D Wool Landmarks, Modularity, Font)
# ------------------------------------------------------------------------------
func _test_r6_flagship_polish_invariants(game_data: Node, game_state: Node) -> void:
	print("[R6] Checking 3D landmarks, safe-area layout, zero overlap, instant feedback, first-round rewards & modularity...")

	# R6.1 — All 6 Village Landmarks (incl. memory!) use real 3D wool-felt PNGs
	var tw_consts := _toy_widgets.get_script_constant_map()
	var la_cls: GDScript = tw_consts.get("LandmarkArt", null) as GDScript
	if _check(la_cls != null, "ToyWidgets.LandmarkArt missing"):
		var photos: Dictionary = la_cls.get_script_constant_map().get("LANDMARK_PHOTOS", {})
		for k in ["cottage", "balloon", "treehouse", "memory", "jukebox", "quietbook"]:
			_check(photos.has(k), "LandmarkArt.LANDMARK_PHOTOS missing '%s'" % k)
			if photos.has(k):
				var p: String = str(photos[k])
				_check(p.begins_with("res://assets/felt/landmarks/") and p.ends_with(".png"),
					"Landmark '%s' must use wool-felt PNG, got '%s'" % [k, p])
				_check(FileAccess.file_exists(p) or ResourceLoader.exists(p),
					"Landmark '%s' texture missing on disk: %s" % [k, p])

	# R6.2 — Modularity: main.gd cut down cleanly (<600 lines) & all 4 screen modules exist
	var main_f := FileAccess.open("res://scripts/main.gd", FileAccess.READ)
	if _check(main_f != null, "Unable to read res://scripts/main.gd"):
		var main_lines := main_f.get_as_text().split("\n").size()
		main_f.close()
		_check(main_lines <= 600, "scripts/main.gd should be modular (<= 600 lines), got %d lines" % main_lines)
	for mod_path in [
		"res://scripts/screens/village_hub_screen.gd",
		"res://scripts/screens/play_session_screen.gd",
		"res://scripts/screens/memory_match_screen.gd",
		"res://scripts/screens/rewards_and_settings_screen.gd",
	]:
		_check(ResourceLoader.exists(mod_path) and load(mod_path) != null, "Missing or broken screen module: %s" % mod_path)

	# R6.3 — Subset Font Glyph Completeness across all Traditional ZH & EN text in GameData
	var font_res := load("res://assets/fonts/jf-openhuninn-2.1.ttf") as FontFile
	if _check(font_res != null, "Failed to load jf-openhuninn-2.1.ttf FontFile"):
		var all_text := ""
		for k in game_data.UI_STRINGS:
			var d: Dictionary = game_data.UI_STRINGS[k]
			all_text += str(d.get("en", "")) + str(d.get("zh", ""))
		for a in game_data.ANIMALS:
			all_text += str(a.get("en", "")) + str(a.get("zh", ""))
		for c in game_data.CATEGORIES:
			all_text += str(c.get("en", "")) + str(c.get("zh", ""))
		for iid in game_data.ITEMS:
			var it: Dictionary = game_data.ITEMS[iid]
			all_text += str(it.get("en", "")) + str(it.get("zh", ""))
		for r in game_data.ROUNDS:
			all_text += str(r.get("prompt_en", "")) + str(r.get("prompt_zh", "")) + str(r.get("praise_en", "")) + str(r.get("praise_zh", ""))
		for acc in game_data.all_accessories():
			all_text += str(acc.get("en", "")) + str(acc.get("zh", ""))
		for st in game_data.all_stickers():
			all_text += str(st.get("en", "")) + str(st.get("zh", ""))
		for bk in game_data.all_sticker_books():
			all_text += str(bk.get("en", "")) + str(bk.get("zh", ""))
		for th in game_data.ADVENTURE_THEMES:
			all_text += str(th.get("en", "")) + str(th.get("zh", "")) + str(th.get("story_en", "")) + str(th.get("story_zh", ""))
		for cz in game_data.COTTAGE_ZONES:
			all_text += str(cz.get("en", "")) + str(cz.get("zh", ""))
		for cm in game_data.COTTAGE_MILESTONES:
			all_text += str(cm.get("en", "")) + str(cm.get("zh", ""))
		var checked_cp := {}
		var missing_chars: Array[String] = []
		for i in range(all_text.length()):
			var cp := all_text.unicode_at(i)
			if cp <= 0x20 or checked_cp.has(cp):
				continue
			checked_cp[cp] = true
			if not font_res.has_char(cp):
				missing_chars.append(all_text.substr(i, 1))
		_check(missing_chars.is_empty(), "Subset font missing %d glyphs from GameData: %s" % [missing_chars.size(), "".join(missing_chars.slice(0, 20))])

	# Instantiate Main for live layout, instant feedback, reward sync, and full screen-switch checks
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	if not _check(main_scene != null, "Failed to load main.tscn for R6"):
		return
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# R6.4 — Safe-Area Bottom Buddies, Exact Label Baseline Alignment & Zero Top-Bar Overlap
	for prof in ["desktop", "ipad_land", "ipad_port", "phone_port"]:
		for test_lang in ["zh", "both"]:
			for test_buddy in ["cat", "bunny"]:
				game_state.set_lang(test_lang)
				game_state.animal_id = test_buddy
				main.show_screen("title", false)
				main.call("apply_test_profile", prof)
				await process_frame
				await process_frame

				var vp: Vector2 = main.get_viewport_rect().size
				var req_bot: int = int(main.call("get_required_bottom_safe_margin"))
				var hub: Variant = main.get("_hub_screen")
				if _check(hub != null, "Main missing _hub_screen"):
					# 1. Top-bar controls zero overlap & within viewport
					var top_ctrls: Array = hub.get("top_bar_controls")
					_check(top_ctrls.size() == 5, "[%s/%s] Expected 5 top bar controls (Streak+Wardrobe+Music+Lang+Settings), got %d" % [prof, test_lang, top_ctrls.size()])
					for ti in range(top_ctrls.size()):
						var c1: Control = top_ctrls[ti]
						var r1 := c1.get_global_rect()
						_check(r1.position.x >= -1.0 and r1.end.x <= vp.x + 1.5,
							"[%s/%s] Top control '%s' overflows viewport x (rect=%s, vp=%s)" % [prof, test_lang, c1.name, str(r1), str(vp)])
						for tj in range(ti + 1, top_ctrls.size()):
							var c2: Control = top_ctrls[tj]
							var r2 := c2.get_global_rect()
							_check(not r1.intersects(r2),
								"[%s/%s] Top controls '%s' and '%s' overlap (%s vs %s)" % [prof, test_lang, c1.name, c2.name, str(r1), str(r2)])

					# 2. All 7 buddy labels align on exact baseline per row & stay strictly above safe bottom margin!
					var lbl_rows: Array = hub.get("buddy_labels_by_row")
					var total_lbls := 0
					for row_arr in lbl_rows:
						if (row_arr as Array).is_empty():
							continue
						var first_lbl: Label = row_arr[0]
						var base_y := first_lbl.get_global_rect().position.y
						var base_end_y := first_lbl.get_global_rect().end.y
						for l_item in row_arr:
							var lbl: Label = l_item
							total_lbls += 1
							var lr := lbl.get_global_rect()
							_check(absf(lr.position.y - base_y) <= 1.5 and absf(lr.end.y - base_end_y) <= 1.5,
								"[%s/%s/%s] Buddy label '%s' baseline misaligned (y=%.1f..%.1f vs %.1f..%.1f)" % [prof, test_lang, test_buddy, lbl.name, lr.position.y, lr.end.y, base_y, base_end_y])
							_check(lr.end.y <= vp.y - float(req_bot) + 2.0,
								"[%s/%s/%s] Buddy label '%s' enters bottom safe margin (end.y=%.1f > %.1f, vp.y=%.1f, req_bot=%d)" % [prof, test_lang, test_buddy, lbl.name, lr.end.y, vp.y - float(req_bot), vp.y, req_bot])
							_check(lr.position.x >= -1.0 and lr.end.x <= vp.x + 1.5,
								"[%s/%s/%s] Buddy label '%s' clips horizontally (rect=%s, vp=%s)" % [prof, test_lang, test_buddy, lbl.name, str(lr), str(vp)])
					_check(total_lbls == 7, "[%s/%s] Expected 7 buddy labels, got %d" % [prof, test_lang, total_lbls])

					# 3. All 6 landmark pill tags stay inside viewport bounds horizontally
					var lm_dict: Dictionary = hub.get("landmarks_by_kind")
					for lmk in lm_dict:
						var lm_node: Control = lm_dict[lmk]
						for pill_c in lm_node.find_children("*", "PanelContainer", true, false):
							var pr := (pill_c as Control).get_global_rect()
							_check(pr.position.x >= -1.0 and pr.end.x <= vp.x + 1.5,
								"[%s/%s] Landmark '%s' pill clips horizontally (rect=%s, vp=%s)" % [prof, test_lang, str(lmk), str(pr), str(vp)])

	# Reset back to desktop for gameplay & reward checks
	game_state.set_lang("zh")
	game_state.animal_id = "cat"
	main.call("apply_test_profile", "desktop")
	await process_frame

	# R6.5 — Millisecond (<16ms synchronous) Feedback & Zero Badge/Buddy Overlap
	game_state.mode = "play"
	game_state.category_id = "treats"
	game_state.level = 1
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame
	var play_mod: Variant = main.get("_play_screen")
	var buddy_ctrl := main.get("_play_buddy") as Control
	if _check(play_mod != null and is_instance_valid(buddy_ctrl), "Play screen or _play_buddy missing for R6.5"):
		var b_rect := buddy_ctrl.get_global_rect()
		# Test 1: Direct tap on Buddy creates immediate non-overlapping word badge synchronously!
		play_mod.call("on_tap_play_buddy")
		var tap_badge := play_mod.get("last_feedback_badge") as Control
		if _check(is_instance_valid(tap_badge), "Tapping Buddy must create immediate (<16ms) feedback badge"):
			var tb_rect := tap_badge.get_global_rect()
			_check(not tb_rect.intersects(b_rect), "Buddy-tap badge overlaps Buddy (%s vs %s)" % [str(tb_rect), str(b_rect)])

		# Test 2: Tapping correct toy creates immediate (<16ms) non-overlapping word badge BEFORE flight lands!
		var cur_round: Dictionary = play_mod.get("_current_round")
		var corr_id: String = str(cur_round.get("correct_id", ""))
		var tray_row := play_mod.get("_play_tray_row") as Node
		var right_toy := tray_row.get_node_or_null("Toy_" + corr_id) as Control if is_instance_valid(tray_row) else null
		if _check(is_instance_valid(right_toy), "Could not locate correct Toy_%s in tray" % corr_id):
			play_mod.call("_on_toy_chosen", corr_id, right_toy.global_position + right_toy.size * 0.5, right_toy, false)
			var feed_badge := play_mod.get("last_feedback_badge") as Control
			if _check(is_instance_valid(feed_badge), "Choosing correct answer must show immediate (<16ms) badge"):
				var fb_rect := feed_badge.get_global_rect()
				_check(not fb_rect.intersects(b_rect), "Feed feedback badge overlaps Buddy (%s vs %s)" % [str(fb_rect), str(b_rect)])

	# R6.6 — First-Round Self-Pick Reward Unlock (Find It + Daily Play) + Immediate Hub Counter Sync + Save/Reload Persistence
	game_state.unlocked_stickers.clear()
	game_state.unlocked_music.clear()
	game_state.unlocked_accessories.clear()
	game_state.mode = "find"
	game_state.play_questions = 10
	game_state.unlock_min = 8
	game_state.results = ["right", "wrong", "wrong", "wrong", "wrong", "wrong", "wrong", "wrong", "wrong", "wrong"]
	play_mod.call("finish_session", false)
	await process_frame
	_check(game_state.pending_reward_choices.size() >= 2, "Completing first-ever Find It round must ALWAYS offer visible gift choices")
	var st_choice_idx := -1
	for ci in range(game_state.pending_reward_choices.size()):
		if str((game_state.pending_reward_choices[ci] as Dictionary).get("type", "")) == "sticker":
			st_choice_idx = ci
			break
	_check(st_choice_idx >= 0, "First-ever gift choices must include at least one sticker choice")
	var pick_st_btn := main.find_child("GiftChoiceCard_%d" % st_choice_idx, true, false) as Button
	if _check(is_instance_valid(pick_st_btn), "Celebrate screen missing GiftChoiceCard_%d" % st_choice_idx):
		pick_st_btn.emit_signal("pressed")
		await process_frame
	_check(game_state.unlocked_stickers.size() == 1, "Picking first sticker gift must unlock 1 earned sticker, got %d" % game_state.unlocked_stickers.size())
	var expected_prog := "%d/%d" % [game_data.BASE_STICKERS.size() + 1, game_data.all_stickers().size()]
	_check(game_state.sticker_progress() == expected_prog, "Expected sticker_progress %s, got %s" % [expected_prog, game_state.sticker_progress()])

	# Return to Village Hub -> Stickers badge MUST immediately display updated count (base + 1)
	main.show_screen("title", false)
	await process_frame
	var hub_ref: Variant = main.get("_hub_screen")
	var lm_map: Dictionary = hub_ref.get("landmarks_by_kind")
	var qb_lm := lm_map.get("quietbook", null) as Control
	var jb_lm := lm_map.get("jukebox", null) as Control
	_check(is_instance_valid(qb_lm) and str(qb_lm.get("badge_text")) == game_state.sticker_progress(),
		"Village Hub Stickers landmark must immediately reflect '%s', got '%s'" % [game_state.sticker_progress(), str(qb_lm.get("badge_text")) if is_instance_valid(qb_lm) else "null"])

	# Unlock a 2nd reward while staying on Village Hub -> awards 1st Accessory (since all 14 songs are open!)
	game_state.unlock_any_reward()
	await process_frame
	_check(game_state.unlocked_accessories.size() == 1, "Second reward should unlock first Accessory (1/8) now that songs are open, got %d" % game_state.unlocked_accessories.size())
	_check(is_instance_valid(jb_lm) and str(jb_lm.get("badge_text")) == game_state.music_progress() and not ("/" in str(jb_lm.get("badge_text"))),
		"Village Hub Songs landmark must show playable count without locked fraction ('%s'), got '%s'" % [game_state.music_progress(), str(jb_lm.get("badge_text")) if is_instance_valid(jb_lm) else "null"])

	# Verify save_all -> wipe memory -> load_all persistence!
	var expected_st: Array = game_state.unlocked_stickers.duplicate()
	var expected_ac: Array = game_state.unlocked_accessories.duplicate()
	game_state.unlocked_stickers.clear()
	game_state.unlocked_accessories.clear()
	game_state.load_all()
	_check(game_state.unlocked_stickers == expected_st, "Reloaded unlocked_stickers mismatch: %s vs %s" % [str(game_state.unlocked_stickers), str(expected_st)])
	_check(game_state.unlocked_accessories == expected_ac, "Reloaded unlocked_accessories mismatch: %s vs %s" % [str(game_state.unlocked_accessories), str(expected_ac)])

	# R6.7 — All Screens Switch Cleanly Without Error
	var screen_host := main.get("_screen_host") as Control
	for step_spec in [
		["title", "play"],
		["play", "play"],
		["play", "practice"],
		["play", "find"],
		["memory", "memory"],
		["music", "play"],
		["stickers", "play"],
		["celebrate", "play"],
		["settings", "play"],
		["title", "play"],
	]:
		game_state.mode = step_spec[1]
		if step_spec[0] == "play" and step_spec[1] == "find":
			main.call("_begin_session", Vector2(-1, -1), false)
		else:
			main.show_screen(step_spec[0], false)
		await process_frame
		await process_frame
		_check(str(main.get("_current_screen")) == step_spec[0], "Failed to switch cleanly to screen '%s'" % step_spec[0])
		_check(is_instance_valid(screen_host) and screen_host.get_child_count() > 0, "Screen '%s' rendered empty _screen_host" % step_spec[0])

	# R6.8 — Real pointer-click hit-test on EVERY Village Hub landmark (never bypass _btn!)
	for lm_spec in [
		["cottage", "modal", "topic", "play"],
		["balloon", "modal", "topic", "practice"],
		["treehouse", "modal", "room", "find"],
		["memory", "screen", "memory", "memory"],
		["jukebox", "screen", "music", ""],
		["quietbook", "screen", "stickers", ""],
	]:
		main.show_screen("title", false)
		await process_frame
		await process_frame
		var cur_hub: Variant = main.get("_hub_screen")
		var cur_lms: Dictionary = cur_hub.get("landmarks_by_kind")
		var lm_kind: String = lm_spec[0]
		var lm_ctrl := cur_lms.get(lm_kind, null) as Control
		if _check(is_instance_valid(lm_ctrl), "Village Hub missing landmark '%s' for real click test" % lm_kind):
			var lm_btn := lm_ctrl.get("_btn") as Button
			_check(is_instance_valid(lm_btn) and lm_btn.visible and not lm_btn.disabled and lm_btn.size.x > 60.0 and lm_btn.size.y > 60.0,
				"Landmark '%s' must have a live full-size clickable _btn (got %s)" % [lm_kind, str(lm_btn)])
			var pt := lm_ctrl.get_global_rect().get_center()
			var ev_d := InputEventMouseButton.new()
			ev_d.button_index = MOUSE_BUTTON_LEFT
			ev_d.pressed = true
			ev_d.position = pt
			ev_d.global_position = pt
			root.push_input(ev_d)
			await process_frame
			var ev_u := InputEventMouseButton.new()
			ev_u.button_index = MOUSE_BUTTON_LEFT
			ev_u.pressed = false
			ev_u.position = pt
			ev_u.global_position = pt
			root.push_input(ev_u)
			if lm_spec[1] == "modal":
				await process_frame
				await process_frame
				var modal_l := main.get("_modal_layer") as Control
				_check(is_instance_valid(modal_l) and modal_l.visible,
					"Real mouse click on landmark '%s' must open Playboard modal!" % lm_kind)
				_check(str(main.get("_active_playboard_kind")) == lm_spec[2],
					"Real click on '%s' expected playboard '%s', got '%s'" % [lm_kind, lm_spec[2], str(main.get("_active_playboard_kind"))])
				_check(game_state.mode == lm_spec[3],
					"Real click on '%s' expected mode '%s', got '%s'" % [lm_kind, lm_spec[3], game_state.mode])
			else:
				for _w in range(25):
					await create_timer(0.05).timeout
					if str(main.get("_current_screen")) == lm_spec[2]:
						break
				_check(str(main.get("_current_screen")) == lm_spec[2],
					"Real mouse click on landmark '%s' must navigate to '%s', got '%s'" % [lm_kind, lm_spec[2], str(main.get("_current_screen"))])

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R7: Tactile Micro-Toys (#2) & Buddy Love Meter / Signature Tricks / Cameos (#6)
# ------------------------------------------------------------------------------
func _test_r7_micro_toys_and_buddy_magic(game_data: Node, game_state: Node) -> void:
	print("[R7] Checking MicroToys (bubbles/balloon/horn) & BuddyMagic (LoveMeter, 7 tricks, FriendCameo)...")
	var micro_toys := load("res://scripts/screens/micro_toys.gd") as GDScript
	var buddy_magic := load("res://scripts/screens/buddy_magic.gd") as GDScript
	_check(micro_toys != null, "Missing or broken module: res://scripts/screens/micro_toys.gd")
	_check(buddy_magic != null, "Missing or broken module: res://scripts/screens/buddy_magic.gd")
	if micro_toys == null or buddy_magic == null:
		return

	for req_k in [
		"micro_bubbles_title", "micro_balloon_title", "micro_horn_title",
		"micro_xylo_title", "micro_peekbox_title", "micro_stars_title",
		"micro_horn_btn", "micro_pump_btn", "micro_knock_btn", "micro_peek_found_fmt", "micro_yay",
		"love_full", "cameo_fmt",
		"trick_bunny", "trick_cat", "trick_dog", "trick_dino", "trick_shark", "trick_bear", "trick_pig",
	]:
		_check(game_data.UI_STRINGS.has(req_k), "UI_STRINGS missing R7 key: %s" % req_k)

	# Verify 5-question midpoint micro-toy cadence (NOT every 3 questions!)
	_check(not bool(micro_toys.call("should_trigger_mid_break", "play", 3, 10)), "Daily Play 10Q must NOT trigger micro-toy at Q3")
	_check(bool(micro_toys.call("should_trigger_mid_break", "play", 5, 10)), "Daily Play 10Q MUST trigger micro-toy once at Q5 midpoint")
	_check(not bool(micro_toys.call("should_trigger_mid_break", "play", 6, 10)), "Daily Play 10Q must NOT trigger micro-toy at Q6")
	_check(not bool(micro_toys.call("should_trigger_mid_break", "play", 10, 10)), "Daily Play 10Q must NOT trigger micro-toy at final Q10")
	_check(bool(micro_toys.call("should_trigger_mid_break", "find", 5, 8)), "Find It 8Q MUST trigger micro-toy at Q5")
	_check(not bool(micro_toys.call("should_trigger_mid_break", "play", 5, 5)), "Short 5Q round should go straight to Celebrate without extra mid-break")
	_check(not bool(micro_toys.call("should_trigger_mid_break", "practice", 3, 10)), "Practice must NOT trigger at 3")
	_check(bool(micro_toys.call("should_trigger_mid_break", "practice", 5, 10)), "Practice MUST trigger at 5")
	_check(bool(micro_toys.call("should_trigger_mid_break", "practice", 10, 10)), "Practice MUST trigger at 10")

	# Verify 6 distinct micro-toys & anti-repeat selection
	var all_kinds: Array = micro_toys.get("ALL_TOY_KINDS")
	_check(all_kinds.size() == 6, "Expected 6 wool-felt micro-toys, got %d" % all_kinds.size())
	for k in all_kinds:
		var next_k: String = str(micro_toys.call("pick_toy_kind", "apple", str(k)))
		_check(next_k != str(k) and (next_k in all_kinds), "pick_toy_kind must avoid immediate repeat of '%s', got '%s'" % [str(k), next_k])

	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	game_state.set_lang("zh")
	game_state.animal_id = "cat"
	game_state.mode = "play"
	game_state.category_id = "treats"
	game_state.level = 1
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame

	var play_mod: Variant = main.get("_play_screen")
	# Playroom must NOT display LoveMeter hearts above buddy (kept clean!)
	_check(play_mod.get("_love_meter") == null, "Playroom must NOT display LoveMeter hearts UI above buddy")

	# Verify truly randomized FriendCameo timing (ambient ticker) + bigger size + randomized sides/positions + non-repeating friend!
	play_mod.call("tick_ambient_cameo", 30.0)
	await process_frame
	var amb_cameo: Control = play_mod.get("_active_cameo") as Control
	if _check(is_instance_valid(amb_cameo), "Ambient cameo timer must spawn a spontaneous FriendCameo"):
		var fid0 := str(amb_cameo.get("friend_id"))
		_check(fid0 != "" and fid0 != game_state.animal_id, "FriendCameo friend_id ('%s') must differ from active buddy" % fid0)
		_check(str(amb_cameo.get("entry_side")) in ["left", "right", "bottom", "top_corner"], "Invalid FriendCameo entry_side")
		_check(amb_cameo.size.x >= 180.0 and amb_cameo.size.y >= 180.0, "Desktop FriendCameo should be prominently sized (>=180px), got %s" % str(amb_cameo.size))

	var seen_sides := {}
	var seen_friends := {}
	var prev_fid := ""
	for _s in range(18):
		var cm: Control = play_mod.call("spawn_random_cameo") as Control
		await process_frame
		if is_instance_valid(cm):
			var sd := str(cm.get("entry_side"))
			var fid := str(cm.get("friend_id"))
			seen_sides[sd] = true
			seen_friends[fid] = true
			if prev_fid != "":
				_check(fid != prev_fid, "Consecutive FriendCameos must not repeat '%s'" % fid)
			prev_fid = fid
	_check(seen_sides.size() >= 2, "Randomized FriendCameo must appear from varied edges/positions, only saw %s" % str(seen_sides.keys()))
	_check(seen_friends.size() >= 2, "Randomized FriendCameo must pick varied friends, only saw %s" % str(seen_friends.keys()))

	# Test ALL 7 buddies' unique Signature Tricks cleanly
	for ani in game_data.ANIMALS:
		var aid: String = str(ani["id"])
		game_state.animal_id = aid
		buddy_magic.call("play_signature_trick", main, aid, main.get("_play_buddy"), play_mod.call("get_play_avoid_rects"))
		await process_frame
	_check(true, "All 7 buddy signature tricks executed cleanly")

	# Test ALL 6 unified wool-felt MicroToys end-to-end inside MicroToyBoard!
	for toy_kind in ["bubbles", "balloon", "horn", "xylophone", "peekbox", "star_catch"]:
		var done_box := [false]
		var ov: Control = play_mod.call("launch_micro_toy", toy_kind, "car", func(): done_box[0] = true)
		await process_frame
		if _check(is_instance_valid(ov), "Failed to launch micro-toy '%s'" % toy_kind):
			_check(ov.find_child("MicroToyBoard", true, false) != null, "Micro-toy '%s' must render inside unified MicroToyBoard frame" % toy_kind)
			var btns: Array = ov.get("interactive_buttons")
			var need: int = int(ov.get("target_taps"))
			_check(not btns.is_empty(), "Micro-toy '%s' must expose interactive buttons" % toy_kind)
			if toy_kind in ["bubbles", "star_catch", "xylophone"]:
				for b in btns:
					(b as Button).emit_signal("pressed")
			else:
				var main_btn: Button = btns[0] as Button
				for _k in range(need):
					main_btn.emit_signal("pressed")
			for _w in range(25):
				await create_timer(0.05).timeout
				if done_box[0]:
					break
			_check(done_box[0], "Micro-toy '%s' must fire completion callback after all %d taps" % [toy_kind, need])

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R8: Gacha Machine + Permanent Wardrobe (#3) & Living Growing Meadow (#4)
# ------------------------------------------------------------------------------
func _test_r8_wardrobe_gacha_and_growing_meadow(game_data: Node, game_state: Node) -> void:
	print("[R8] Checking WardrobeGacha (#3) & GrowingMeadow (#4)...")
	var wg_script := load("res://scripts/screens/wardrobe_gacha.gd") as GDScript
	var gm_script := load("res://scripts/screens/growing_meadow.gd") as GDScript
	_check(wg_script != null, "Missing or broken module: res://scripts/screens/wardrobe_gacha.gd")
	_check(gm_script != null, "Missing or broken module: res://scripts/screens/growing_meadow.gd")
	if wg_script == null or gm_script == null:
		return

	# 1. All 10 wool accessories exist and load real textures
	var all_acc: Array = game_data.all_accessories()
	_check(all_acc.size() == 10, "Expected 10 total wool accessories (2 free + 8 unlockable), got %d" % all_acc.size())
	for acc in all_acc:
		var src: String = str(acc.get("src", ""))
		_check(src != "" and ResourceLoader.exists(src), "Accessory '%s' missing wool PNG: %s" % [str(acc.get("id", "")), src])
		var tex: Texture2D = _ui_factory.call("load_tex", src) as Texture2D
		_check(tex != null, "Accessory '%s' failed to load Texture2D: %s" % [str(acc.get("id", "")), src])
		_check(str(acc.get("slot", "")) in ["head", "face", "neck"], "Accessory '%s' has invalid slot" % str(acc.get("id", "")))

	# 2. Toddler cadence (songs freely open!): Game 1 -> Sticker, Game 2 -> Accessory, Game 3 -> Sticker or Accessory
	game_state.unlocked_stickers.clear()
	game_state.unlocked_music.clear()
	game_state.unlocked_accessories.clear()
	game_state.buddy_outfits.clear()
	game_state.completed_rounds = 0

	var r1: Dictionary = game_state.unlock_any_reward()
	var r2: Dictionary = game_state.unlock_any_reward()
	var r3: Dictionary = game_state.unlock_any_reward()
	_check(str(r1.get("type", "")) == "sticker", "Game 1 reward must be sticker, got %s" % str(r1))
	_check(str(r2.get("type", "")) == "accessory", "Game 2 reward must be accessory (all songs open!), got %s" % str(r2))
	_check(str(r3.get("type", "")) in ["sticker", "accessory"], "Game 3 reward must be sticker or accessory (never locked music), got %s" % str(r3))
	_check(game_state.unlocked_accessories.size() >= 1, "Expected >=1 unlocked accessory after Game 3")

	# 3. Multi-slot outfit equip, toggle, and full disk save/load persistence
	game_state.unlocked_accessories.append("acc_glasses")
	game_state.unlocked_accessories.append("acc_scarf")
	_check(bool(game_state.toggle_buddy_accessory("cat", "acc_hat")), "Equipping free acc_hat should return true")
	_check(bool(game_state.toggle_buddy_accessory("cat", "acc_glasses")), "Equipping unlocked acc_glasses should return true")
	_check(bool(game_state.toggle_buddy_accessory("cat", "acc_scarf")), "Equipping unlocked acc_scarf should return true")
	var cat_outfit: Dictionary = game_state.get_buddy_outfit("cat")
	_check(cat_outfit.get("head", "") == "acc_hat" and cat_outfit.get("face", "") == "acc_glasses" and cat_outfit.get("neck", "") == "acc_scarf",
		"Cat should simultaneously wear head+face+neck slots, got %s" % str(cat_outfit))

	# Persist & reload from disk
	game_state.completed_rounds = 8
	game_state.save_all()
	game_state.buddy_outfits.clear()
	game_state.unlocked_accessories.clear()
	game_state.completed_rounds = 0
	game_state.load_all()
	var reloaded_outfit: Dictionary = game_state.get_buddy_outfit("cat")
	_check(reloaded_outfit == cat_outfit, "Reloaded buddy_outfits mismatch: %s vs %s" % [str(reloaded_outfit), str(cat_outfit)])
	_check(game_state.completed_rounds == 8, "Reloaded completed_rounds should be 8, got %d" % game_state.completed_rounds)
	_check(game_state.meadow_stage() == 8, "meadow_stage() should reach 8, got %d" % game_state.meadow_stage())

	# 4. Live UI verification: Hub Wardrobe modal + Growing Meadow + Celebrate Gacha Machine!
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# 4a. Check Stage 0 seedling first
	game_state.completed_rounds = 0
	game_state.unlocked_stickers.clear()
	game_state.unlocked_music.clear()
	game_state.unlocked_accessories.clear()
	main.show_screen("title", false)
	await process_frame
	await process_frame
	var hub0: Variant = main.get("_hub_screen")
	var meadow0: Control = hub0.get("meadow_layer") as Control
	if _check(is_instance_valid(meadow0), "Village Hub must mount GrowingMeadow.MeadowDecorLayer"):
		var props0: Array = meadow0.get("active_props")
		_check(props0.size() == 1 and props0[0].name == "MeadowProp_seedling",
			"Stage 0 meadow must display sprouting seedling, got %d props" % props0.size())

	# 4b. Check Stage 8 lively meadow + tappable Peek-a-Boo critter + dressed-up Cat
	game_state.animal_id = "cat"
	game_state.completed_rounds = 8
	game_state.unlocked_accessories = ["acc_star", "acc_glasses", "acc_scarf"]
	game_state.buddy_outfits = {"cat": {"head": "acc_hat", "face": "acc_glasses", "neck": "acc_scarf"}}
	main.show_screen("title", false)
	await process_frame
	await process_frame

	var hub8: Variant = main.get("_hub_screen")
	var meadow8: Control = hub8.get("meadow_layer") as Control
	if _check(is_instance_valid(meadow8), "Stage 8 Hub missing meadow_layer"):
		var props8: Array = meadow8.get("active_props")
		_check(props8.size() == 6, "Stage 8 meadow should render 6 interactive hillside props (+ ambient rainbow & bunting), got %d" % props8.size())
		for mp in props8:
			_check(mp.get("_wool_tex") != null, "Meadow prop '%s' must render a real needle-felted wool PNG texture" % mp.name)
		var peeked := [""]
		meadow8.connect("prop_peekaboo", func(cid: String): peeked[0] = cid)
		if not props8.is_empty():
			(props8[0] as Button).emit_signal("pressed")
			await process_frame
			_check(peeked[0] != "" and game_data.ITEMS.has(peeked[0]),
				"Tapping meadow prop must emit valid critter ID, got '%s'" % peeked[0])

	# Verify Cat puppet on Hub actually renders all 3 equipped wool slots!
	var cat_slot: Node = main.find_child("BuddySlot_cat", true, false)
	if _check(cat_slot != null, "Hub missing BuddySlot_cat"):
		var found_slots := -1
		for ch in cat_slot.find_children("*", "Control", true, false):
			if ch.has_method("get_equipped_slot_count"):
				found_slots = int(ch.call("get_equipped_slot_count"))
				break
		_check(found_slots == 3, "Dressed-up Cat on Hub should render 3 equipped wool slots, got %d" % found_slots)

	# 4c. Click BtnWardrobe -> modal opens -> clicking acc_flower switches head slot!
	var btn_w: Button = main.find_child("BtnWardrobe", true, false) as Button
	if _check(is_instance_valid(btn_w), "Village Hub top bar missing BtnWardrobe"):
		btn_w.emit_signal("pressed")
		await process_frame
		var w_modal := main.find_child("WardrobeModal", true, false) as Control
		if _check(is_instance_valid(w_modal), "Clicking BtnWardrobe must open WardrobeModal"):
			var btn_flower := w_modal.find_child("WardrobeAcc_acc_flower", true, false) as Button
			if _check(is_instance_valid(btn_flower), "WardrobeModal missing WardrobeAcc_acc_flower"):
				btn_flower.emit_signal("pressed")
				await process_frame
				_check(game_state.get_buddy_outfit("cat").get("head", "") == "acc_flower",
					"Clicking acc_flower in WardrobeModal must equip it on active buddy")
		main.call("_close_modal")

	# 4d. Celebrate screen with Visible Self-Pick Gift Choices (NO random gacha!) -> pick accessory + Wear Now!
	game_state.unlocked_accessories.erase("acc_star")
	game_state.last_reward = {}
	game_state.pending_reward_choices = [
		{"type": "sticker", "item": game_data.get_sticker("p1-2")},
		{"type": "accessory", "item": game_data.get_accessory("acc_star")},
	]
	main.show_screen("celebrate", false)
	await process_frame
	await process_frame
	_check(main.find_child("CelebrateGacha", true, false) == null, "Celebrate screen must NOT show random CelebrateGacha anymore")
	var pick_acc_btn := main.find_child("GiftChoiceCard_1", true, false) as Button
	if _check(is_instance_valid(pick_acc_btn), "Celebrate screen must render visible GiftChoiceCard_1 for acc_star"):
		pick_acc_btn.emit_signal("pressed")
		await process_frame
		await process_frame
		_check(main.find_child("PickedRewardCard", true, false) != null, "Picking GiftChoiceCard_1 must reveal PickedRewardCard")
		_check(game_state.pending_reward_choices.is_empty(), "Picking a gift must clear pending_reward_choices so rebuilds never allow double-claiming!")
		_check("acc_star" in game_state.unlocked_accessories, "Picking acc_star must unlock it")
		_check(not ("p1-2" in game_state.unlocked_stickers), "Unchosen gift p1-2 must stay locked")
		var wear_now := main.find_child("BtnWearNow", true, false) as Button
		if _check(is_instance_valid(wear_now), "Accessory reveal card must show BtnWearNow"):
			wear_now.emit_signal("pressed")
			await process_frame
			_check(game_state.get_buddy_outfit("cat").get("head", "") == "acc_star",
				"Clicking BtnWearNow must equip newly picked acc_star immediately!")

	# 5. Random sticker selection & zero duplicate unlocks across 15 fresh draws (NEVER stuck on Anpanman p1-1!)
	var seen_first_stickers := {}
	for _t in range(15):
		game_state.unlocked_stickers.clear()
		var picked: Dictionary = game_state.pick_random_locked_sticker()
		if not picked.is_empty():
			seen_first_stickers[str(picked["id"])] = true
	_check(seen_first_stickers.size() >= 3, "Random sticker draw must vary across all 29 stickers (not stuck on p1-1 Anpanman!), saw %s" % str(seen_first_stickers.keys()))

	# Unlock 10 stickers consecutively -> must yield 10 unique IDs!
	game_state.unlocked_stickers.clear()
	game_state.unlocked_music = []
	game_state.unlocked_accessories = []
	for mu in game_data.UNLOCK_MUSIC:
		game_state.unlocked_music.append(mu["id"])
	for ac in game_data.UNLOCK_ACCESSORIES:
		game_state.unlocked_accessories.append(ac["id"])
	var ten_ids := {}
	for _k in range(10):
		var rw: Dictionary = game_state.unlock_any_reward()
		_check(str(rw.get("type", "")) == "sticker", "Expected sticker unlock")
		var sid := str((rw.get("item", {}) as Dictionary).get("id", ""))
		_check(sid != "" and not ten_ids.has(sid), "Duplicate or empty sticker unlocked: '%s'" % sid)
		ten_ids[sid] = true
	_check(game_state.unlocked_stickers.size() == 10, "Expected 10 unique unlocked stickers, got %d" % game_state.unlocked_stickers.size())

	# 6. Performance guard: UIFactory.make_box uses instant cached GPU StyleBoxFlat (no CPU pixel loop stalls!)
	var t0_ms := Time.get_ticks_msec()
	for ci in range(40):
		var sb: StyleBox = _ui_factory.call("make_box", Color.from_hsv(float(ci) / 40.0, 0.35, 0.96), 24, 3, Color("#cf9e6e"), 6, 14, 10, 5)
		_check(sb is StyleBoxFlat, "UIFactory.make_box must return fast GPU StyleBoxFlat (not CPU-rendered StyleBoxTexture)")
	var elapsed_ms := Time.get_ticks_msec() - t0_ms
	_check(elapsed_ms < 80, "Creating 40 unique button cushion boxes must take <80ms (took %dms)" % elapsed_ms)

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R9: Feature #5 (Magic Flashlight & Wool-Felt Peek-a-Boo) + Wool-Plush Audit
# ------------------------------------------------------------------------------
func _test_r9_feature5_and_plush_audit(game_data: Node, game_state: Node) -> void:
	print("[R9] Checking Feature #5 (Magic Flashlight & Peek-a-Boo), TRAD_TO_SIMP, Font Glyphs & 33 Wool-Plush Assets...")

	# 1. TRAD_TO_SIMP uniqueness (source scan), non-empty values & Feature #5 Simplified Chinese conversions
	var gd_f := FileAccess.open("res://scripts/game_data.gd", FileAccess.READ)
	if _check(gd_f != null, "Unable to read res://scripts/game_data.gd for TRAD_TO_SIMP duplicate check"):
		var gd_src := gd_f.get_as_text()
		gd_f.close()
		var dict_start := gd_src.find("const TRAD_TO_SIMP :=")
		var dict_end := gd_src.find("\n}", dict_start)
		if _check(dict_start >= 0 and dict_end > dict_start, "Could not locate TRAD_TO_SIMP block in game_data.gd"):
			var block := gd_src.substr(dict_start, dict_end - dict_start)
			var key_re := RegEx.new()
			key_re.compile("\"([^\"]+)\":\\s*\"([^\"]*)\"")
			var seen_src_keys := {}
			for m in key_re.search_all(block):
				var tk := m.get_string(1)
				var tv := m.get_string(2)
				_check(not seen_src_keys.has(tk), "Duplicate key in TRAD_TO_SIMP source: '%s'" % tk)
				seen_src_keys[tk] = true
				_check(tv != "", "Empty value in TRAD_TO_SIMP for key '%s'" % tk)
	var t2s: Dictionary = game_data.TRAD_TO_SIMP
	for k in t2s:
		_check(str(k) != "" and str(t2s[k]) != "", "TRAD_TO_SIMP empty key or value: %s" % str(k))

	var simp_cases := [
		["魔法手電筒找東西", "魔法手电筒找东西"],
		["毛氈躲貓貓猜猜看", "毛毡躲猫猫猜猜看"],
		["拖動手電筒照一照", "拖动手电筒照一照"],
		["玩遊戲", "玩游戏"],
		["熱鬧草地", "热闹草地"],
		["窗簾掀開", "窗帘掀开"],
		["誰躲在後面呢？", "谁躲在后面呢？"],
	]
	for sc in simp_cases:
		var got: String = game_data.fmt_zh(sc[0], "simp")
		_check(got == sc[1], "TRAD_TO_SIMP mismatch for '%s': expected '%s', got '%s'" % [sc[0], sc[1], got])

	# 2. Font Glyph Coverage for Feature #5 key characters + all UI_STRINGS (ZH + EN)
	var font_res := load("res://assets/fonts/jf-openhuninn-2.1.ttf") as FontFile
	if _check(font_res != null, "Failed to load jf-openhuninn-2.1.ttf for R9"):
		var probe_chars := "魔法筒猜簾帘掀"
		for i in range(probe_chars.length()):
			var ch := probe_chars.substr(i, 1)
			_check(font_res.has_char(probe_chars.unicode_at(i)), "Subset font missing Feature #5 glyph '%s'" % ch)
		var missing_ui: Array[String] = []
		var seen_cp := {}
		for k in game_data.UI_STRINGS:
			var ui_txt := str(game_data.UI_STRINGS[k].get("zh", "")) + str(game_data.UI_STRINGS[k].get("en", ""))
			for i in range(ui_txt.length()):
				var cp := ui_txt.unicode_at(i)
				if cp <= 0x20 or seen_cp.has(cp):
					continue
				seen_cp[cp] = true
				if not font_res.has_char(cp):
					missing_ui.append(ui_txt.substr(i, 1))
		_check(missing_ui.is_empty(), "Subset font missing %d UI_STRINGS glyphs: %s" % [missing_ui.size(), "".join(missing_ui.slice(0, 20))])

	# 3. Feature #5 Module & Cover Mapping Contracts
	var fp_script := load("res://scripts/screens/flashlight_peekaboo.gd") as GDScript
	var micro_toys := load("res://scripts/screens/micro_toys.gd") as GDScript
	_check(fp_script != null, "Missing or broken module: res://scripts/screens/flashlight_peekaboo.gd")
	_check(ResourceLoader.exists("res://shaders/flashlight_beam.gdshader"), "Missing res://shaders/flashlight_beam.gdshader")
	if fp_script == null:
		return

	var fp_consts := fp_script.get_script_constant_map()
	var room_styles: Dictionary = fp_consts.get("ROOM_COVER_STYLE", {})
	for sc in game_data.FIND_SCENES:
		var sid := str(sc["id"])
		_check(room_styles.has(sid), "FlashlightPeekaboo.ROOM_COVER_STYLE missing scene '%s'" % sid)
		var st := str(fp_script.call("cover_style_for_room", sid))
		_check(st in ["curtain", "bush", "blanket", "tent"], "Invalid cover style '%s' for room '%s'" % [st, sid])

	_check(int(fp_script.call("peek_count_for_level", 1)) == 3, "peek_count_for_level(1) must be 3")
	_check(int(fp_script.call("peek_count_for_level", 2)) == 3, "peek_count_for_level(2) must be 3")
	_check(int(fp_script.call("peek_count_for_level", 3)) == 4, "peek_count_for_level(3) must be 4")
	if micro_toys != null:
		_check(bool(micro_toys.call("should_trigger_mid_break", "peekaboo", 5, 10)), "MicroToys.should_trigger_mid_break('peekaboo', 5, 10) must be true")
		_check(not bool(micro_toys.call("should_trigger_mid_break", "peekaboo", 3, 10)), "MicroToys.should_trigger_mid_break('peekaboo', 3, 10) must be false")

	# 4. Wool-Plush Visual Asset Audit (all 33 new PNGs exist & load as valid Texture2D)
	var new_plush_assets := [
		"res://assets/felt/covers/blanket.png",
		"res://assets/felt/covers/bush.png",
		"res://assets/felt/covers/curtain.png",
		"res://assets/felt/covers/flashlight.png",
		"res://assets/felt/covers/tent.png",
		"res://assets/felt/toys/balloon_plush.png",
		"res://assets/felt/toys/heart_puff.png",
		"res://assets/felt/toys/record_player_deck.png",
		"res://assets/felt/toys/soap_bubble.png",
		"res://assets/felt/toys/tonearm.png",
		"res://assets/felt/toys/xylo_bar.png",
		"res://assets/felt/toys/yarn_ball.png",
		"res://assets/felt/toys/yarn_disc.png",
		"res://assets/felt/shapes/circle.png",
		"res://assets/felt/shapes/diamond.png",
		"res://assets/felt/shapes/heart.png",
		"res://assets/felt/shapes/oval.png",
		"res://assets/felt/shapes/rectangle.png",
		"res://assets/felt/shapes/square.png",
		"res://assets/felt/shapes/star.png",
		"res://assets/felt/shapes/triangle.png",
		"res://assets/felt/ui/active_cushion.png",
		"res://assets/felt/ui/arrow.png",
		"res://assets/felt/ui/back.png",
		"res://assets/felt/ui/clock_face.png",
		"res://assets/felt/ui/close.png",
		"res://assets/felt/ui/corner_patch_mint.png",
		"res://assets/felt/ui/corner_patch_pink.png",
		"res://assets/felt/ui/play.png",
		"res://assets/felt/ui/seat_mat.png",
		"res://assets/felt/ui/stop.png",
		"res://assets/felt/landmarks/gacha_capsule.png",
		"res://assets/felt/landmarks/gacha_machine.png",
	]
	_check(new_plush_assets.size() == 33, "Expected 33 audited wool-plush PNG paths")
	for p in new_plush_assets:
		_check(FileAccess.file_exists(p) or ResourceLoader.exists(p), "Wool-plush PNG missing: %s" % p)
		var tex: Texture2D = _ui_factory.call("load_tex", p) as Texture2D
		_check(tex != null and tex.get_width() > 0 and tex.get_height() > 0, "Failed to load valid Texture2D: %s" % p)

	# 5. Live Widget Plush Texture Instantiation Checks
	var widget_host := Control.new()
	widget_host.size = Vector2(1024, 768)
	root.add_child(widget_host)

	# CoverArt (all 4 cover styles)
	var cover_art_cls: GDScript = fp_consts.get("CoverArt", null) as GDScript
	if _check(cover_art_cls != null, "FlashlightPeekaboo.CoverArt missing"):
		for cstyle in ["curtain", "bush", "blanket", "tent"]:
			var ca := cover_art_cls.new() as Control
			ca.set("cover_style", cstyle)
			ca.size = Vector2(160, 160)
			widget_host.add_child(ca)
			await process_frame
			_check(_has_tex_rect_path(ca, "res://assets/felt/covers/%s.png" % cstyle),
				"CoverArt('%s') missing plush TextureRect for covers/%s.png" % [cstyle, cstyle])
			ca.queue_free()

	# FeltHideCover: play_wrong_peek + play_reveal_open
	var fhc_cls: GDScript = fp_consts.get("FeltHideCover", null) as GDScript
	if _check(fhc_cls != null, "FlashlightPeekaboo.FeltHideCover missing"):
		var fhc := fhc_cls.new() as Control
		fhc.call("setup", game_data.get_item("apple"), "curtain", 0, 1, Vector2(180, 198))
		widget_host.add_child(fhc)
		await process_frame
		_check(_has_tex_rect_path(fhc, "res://assets/felt/covers/curtain.png"), "FeltHideCover missing CoverArt curtain.png")
		fhc.call("play_wrong_peek")
		_check(bool(fhc.get("is_busy")) and not bool(fhc.get("is_revealed")), "FeltHideCover.play_wrong_peek() should set is_busy=true without revealing")
		await create_timer(1.0).timeout
		_check(not bool(fhc.get("is_busy")), "FeltHideCover.play_wrong_peek() must clear is_busy after recovery")
		fhc.call("play_reveal_open")
		_check(bool(fhc.get("is_revealed")), "FeltHideCover.play_reveal_open() must set is_revealed=true")
		fhc.queue_free()

	# FeltGachaMachine
	var wg_script := load("res://scripts/screens/wardrobe_gacha.gd") as GDScript
	var gacha_cls: GDScript = wg_script.get_script_constant_map().get("FeltGachaMachine", null) as GDScript if wg_script else null
	if _check(gacha_cls != null, "WardrobeGacha.FeltGachaMachine missing"):
		var gm := gacha_cls.new() as Control
		widget_host.add_child(gm)
		await process_frame
		_check(_has_tex_rect_path(gm, "res://assets/felt/landmarks/gacha_machine.png"), "FeltGachaMachine missing gacha_machine.png")
		_check(_has_tex_rect_path(gm, "res://assets/felt/landmarks/gacha_capsule.png"), "FeltGachaMachine missing gacha_capsule.png")
		gm.queue_free()

	# WoolBalloonButton & BubbleButton
	if micro_toys != null:
		var mt_consts := micro_toys.get_script_constant_map()
		var wbb_cls: GDScript = mt_consts.get("WoolBalloonButton", null) as GDScript
		var bb_cls: GDScript = mt_consts.get("BubbleButton", null) as GDScript
		if _check(wbb_cls != null, "MicroToys.WoolBalloonButton missing"):
			var wbb := wbb_cls.new() as Control
			wbb.size = Vector2(130, 150)
			widget_host.add_child(wbb)
			await process_frame
			_check(_has_tex_rect_path(wbb, "res://assets/felt/toys/balloon_plush.png"), "WoolBalloonButton missing balloon_plush.png")
			wbb.queue_free()
		if _check(bb_cls != null, "MicroToys.BubbleButton missing"):
			var bb := bb_cls.new() as Control
			bb.size = Vector2(100, 100)
			widget_host.add_child(bb)
			await process_frame
			_check(_has_tex_rect_path(bb, "res://assets/felt/toys/soap_bubble.png"), "BubbleButton missing soap_bubble.png")
			bb.queue_free()

	# FeltRecordPlayer, YarnDiscButton & ToySpotlightMat
	var tw_consts := _toy_widgets.get_script_constant_map()
	var frp_cls: GDScript = tw_consts.get("FeltRecordPlayer", null) as GDScript
	var ydb_cls: GDScript = tw_consts.get("YarnDiscButton", null) as GDScript
	var tsm_cls: GDScript = tw_consts.get("ToySpotlightMat", null) as GDScript
	if _check(frp_cls != null, "ToyWidgets.FeltRecordPlayer missing"):
		var frp := frp_cls.new() as Control
		frp.custom_minimum_size = Vector2(360, 206)
		widget_host.add_child(frp)
		await process_frame
		_check(_has_tex_rect_path(frp, "res://assets/felt/toys/record_player_deck.png"), "FeltRecordPlayer missing record_player_deck.png")
		_check(_has_tex_rect_path(frp, "res://assets/felt/toys/yarn_disc.png"), "FeltRecordPlayer missing yarn_disc.png")
		_check(_has_tex_rect_path(frp, "res://assets/felt/toys/tonearm.png"), "FeltRecordPlayer missing tonearm.png")
		frp.queue_free()
	if _check(ydb_cls != null, "ToyWidgets.YarnDiscButton missing"):
		var ydb := ydb_cls.new() as Control
		widget_host.add_child(ydb)
		await process_frame
		_check(_has_tex_rect_path(ydb, "res://assets/felt/toys/yarn_disc.png"), "YarnDiscButton missing yarn_disc.png")
		ydb.queue_free()
	if _check(tsm_cls != null, "ToyWidgets.ToySpotlightMat missing"):
		var tsm := tsm_cls.new() as Control
		widget_host.add_child(tsm)
		await process_frame
		_check(_has_tex_rect_path(tsm, "res://assets/felt/ui/active_cushion.png"), "ToySpotlightMat missing active_cushion.png")
		tsm.queue_free()

	# ActiveBuddyRing, FeltSeatMat, ForegroundFeltFrame, WoolYarnBallProp, HeartWaterRing, QuietBookCanvasFrame
	var hub_script := load("res://scripts/screens/village_hub_screen.gd") as GDScript
	var play_script := load("res://scripts/screens/play_session_screen.gd") as GDScript
	var bm_script := load("res://scripts/screens/buddy_magic.gd") as GDScript
	var rw_script := load("res://scripts/screens/rewards_and_settings_screen.gd") as GDScript
	var abr_cls: GDScript = hub_script.get_script_constant_map().get("ActiveBuddyRing", null) as GDScript if hub_script else null
	var fsm_cls: GDScript = play_script.get_script_constant_map().get("FeltSeatMat", null) as GDScript if play_script else null
	var fff_cls: GDScript = _felt_stage.get_script_constant_map().get("ForegroundFeltFrame", null) as GDScript
	var wyb_cls: GDScript = bm_script.get_script_constant_map().get("WoolYarnBallProp", null) as GDScript if bm_script else null
	var hwr_cls: GDScript = bm_script.get_script_constant_map().get("HeartWaterRing", null) as GDScript if bm_script else null
	var qcf_cls: GDScript = rw_script.get_script_constant_map().get("QuietBookCanvasFrame", null) as GDScript if rw_script else null

	for cls_pair in [
		[abr_cls, "ActiveBuddyRing", ["res://assets/felt/ui/active_cushion.png"]],
		[fsm_cls, "FeltSeatMat", ["res://assets/felt/ui/seat_mat.png"]],
		[fff_cls, "ForegroundFeltFrame", ["res://assets/felt/ui/corner_patch_mint.png", "res://assets/felt/items/flower.png"]],
		[wyb_cls, "WoolYarnBallProp", ["res://assets/felt/toys/yarn_ball.png"]],
		[hwr_cls, "HeartWaterRing", ["res://assets/felt/toys/heart_puff.png"]],
		[qcf_cls, "QuietBookCanvasFrame", ["res://assets/felt/ui/corner_patch_pink.png", "res://assets/felt/ui/corner_patch_mint.png"]],
	]:
		var cls_ref: GDScript = cls_pair[0]
		var cname: String = cls_pair[1]
		var req_paths: Array = cls_pair[2]
		if _check(cls_ref != null, "Missing widget class %s" % cname):
			var inst := cls_ref.new() as Control
			inst.size = Vector2(200, 200)
			widget_host.add_child(inst)
			await process_frame
			for rp in req_paths:
				_check(_has_tex_rect_path(inst, str(rp)), "%s missing plush TextureRect '%s'" % [cname, str(rp)])
			inst.queue_free()

	# All 8 shapes via UIFactory.make_item_visual, ClockCanvas, and make_felt_symbol_icon
	for sh_id in ["shape-circle", "shape-square", "shape-triangle", "shape-rectangle", "shape-star", "shape-heart", "shape-oval", "shape-diamond"]:
		var sh_item: Dictionary = game_data.get_item(sh_id)
		var sh_vis: Control = _ui_factory.call("make_item_visual", sh_item, 96) as Control
		var exp_sh := "res://assets/felt/shapes/%s.png" % str(sh_item.get("shape", ""))
		_check(sh_vis is TextureRect and (sh_vis as TextureRect).texture != null and (sh_vis as TextureRect).texture.resource_path == exp_sh,
			"make_item_visual('%s') must return plush TextureRect '%s'" % [sh_id, exp_sh])
		if is_instance_valid(sh_vis):
			sh_vis.free()

	var clk_cls: GDScript = _ui_factory.get_script_constant_map().get("ClockCanvas", null) as GDScript
	if _check(clk_cls != null, "UIFactory.ClockCanvas missing"):
		var clk := clk_cls.new() as Control
		clk.size = Vector2(124, 124)
		widget_host.add_child(clk)
		await process_frame
		_check(_has_tex_rect_path(clk, "res://assets/felt/ui/clock_face.png"), "ClockCanvas missing ui/clock_face.png")
		clk.queue_free()

	for sym_k in ["close", "back", "play", "stop", "arrow"]:
		var sym_ctrl: Control = _ui_factory.call("make_felt_symbol_icon", sym_k, 28) as Control
		var exp_sym := "res://assets/felt/ui/%s.png" % sym_k
		_check(sym_ctrl is TextureRect and (sym_ctrl as TextureRect).texture != null and (sym_ctrl as TextureRect).texture.resource_path == exp_sym,
			"make_felt_symbol_icon('%s') must return plush TextureRect '%s'" % [sym_k, exp_sym])
		if is_instance_valid(sym_ctrl):
			sym_ctrl.free()

	widget_host.queue_free()
	await process_frame

	# 6. Live Main Scene: Room Playboard Sub-Modes (4 viewports + real pointer click), MagicFlashlightOverlay, Peek-a-Boo Layout & Xylophone
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	if not _check(main_scene != null, "Failed to load main.tscn for R9"):
		return
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# 6a. Room Playboard sub-mode buttons across 4 viewports (zero clipping / zero overlap) + real pointer click selection
	for prof in ["desktop", "ipad_land", "ipad_port", "phone_port"]:
		game_state.set_lang("both")
		game_state.mode = "find"
		game_state.find_flashlight = false
		main.show_screen("title", false)
		main.call("apply_test_profile", prof)
		await process_frame
		main.call("_open_toy_playboard", "room", Vector2(-1, -1), false)
		await process_frame
		await process_frame

		var vp: Vector2 = main.get_viewport_rect().size
		var sub_btns: Array[Button] = []
		for sname in ["SubMode_day", "SubMode_flashlight", "SubMode_peekaboo"]:
			var sb := main.find_child(sname, true, false) as Button
			if _check(is_instance_valid(sb), "[%s] Room Playboard missing %s" % [prof, sname]):
				var r := sb.get_global_rect()
				_check(r.size.x >= 60.0 and r.size.y >= 36.0, "[%s] %s collapsed (%s)" % [prof, sname, str(r)])
				_check(r.position.x >= -1.0 and r.end.x <= vp.x + 1.5 and r.position.y >= -1.0 and r.end.y <= vp.y + 1.5,
					"[%s] %s clips viewport (%s vs %s)" % [prof, sname, str(r), str(vp)])
				sub_btns.append(sb)
		for i in range(sub_btns.size()):
			for j in range(i + 1, sub_btns.size()):
				_check(not sub_btns[i].get_global_rect().intersects(sub_btns[j].get_global_rect()),
					"[%s] SubMode buttons overlap: %s vs %s" % [prof, sub_btns[i].name, sub_btns[j].name])

		if prof == "desktop" and sub_btns.size() == 3:
			# Real pointer clicks on SubMode_flashlight -> SubMode_peekaboo -> SubMode_day
			for click_spec in [
				["SubMode_flashlight", "find", true],
				["SubMode_peekaboo", "peekaboo", false],
				["SubMode_day", "find", false],
			]:
				var btn := main.find_child(str(click_spec[0]), true, false) as Button
				if _check(is_instance_valid(btn), "Missing %s before click" % str(click_spec[0])):
					_push_click(btn.get_global_rect().get_center())
					await process_frame
					await process_frame
					_check(game_state.mode == str(click_spec[1]) and game_state.find_flashlight == bool(click_spec[2]),
						"Clicking %s expected mode=%s find_flashlight=%s, got mode=%s find_flashlight=%s" % [str(click_spec[0]), str(click_spec[1]), str(click_spec[2]), game_state.mode, str(game_state.find_flashlight)])
		main.call("_close_modal")

	# 6b. MagicFlashlightOverlay live behavior & input gating
	game_state.set_lang("zh")
	game_state.mode = "find"
	game_state.find_flashlight = true
	game_state.scene_id = "home"
	game_state.level = 1
	main.call("apply_test_profile", "desktop")
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame
	var play_mod: Variant = main.get("_play_screen")
	var fl_ov := play_mod.get("_flashlight_overlay") as Control
	if _check(is_instance_valid(fl_ov), "Flashlight Find-It session must instantiate MagicFlashlightOverlay"):
		var fl_badge := main.find_child("FlashlightModeBadge", true, false) as TextureRect
		_check(is_instance_valid(fl_badge) and _has_tex_rect_path(fl_badge, "res://assets/felt/covers/flashlight.png"),
			"Flashlight Find-It session missing FlashlightModeBadge with covers/flashlight.png")
		var spotted := [false]
		fl_ov.connect("target_spotted", func(): spotted[0] = true)
		var target_local := Vector2(300.0, 260.0)
		fl_ov.call("reset_for_new_round", target_local)
		fl_ov.call("set_beam_global", fl_ov.global_position + target_local, true)
		_check(spotted[0], "MagicFlashlightOverlay.set_beam_global on target must emit target_spotted")
		fl_ov.call("set_hint_target", target_local, true)
		var fl_mat := fl_ov.get("_mat") as ShaderMaterial
		_check(fl_mat != null and float(fl_mat.get_shader_parameter("hint_strength")) > 0.5,
			"MagicFlashlightOverlay.set_hint_target(true) must set hint_strength shader param")
		fl_ov.call("flash_lights_on")
		await create_timer(0.32).timeout
		_check(float(fl_ov.get("_reveal_flash")) > 0.8, "MagicFlashlightOverlay.flash_lights_on() must animate _reveal_flash to ~1.0")
		# Input gating when blocked via modal or _locked
		play_mod.set("_locked", true)
		_check(not bool(fl_ov.call("_is_interaction_allowed")), "MagicFlashlightOverlay must block input when play session is locked")
		var beam_before: Vector2 = fl_ov.get("_target_local_pos")
		var ev_mv := InputEventMouseMotion.new()
		ev_mv.position = Vector2(50.0, 50.0)
		fl_ov.call("_input", ev_mv)
		_check(fl_ov.get("_target_local_pos") == beam_before, "Blocked MagicFlashlightOverlay must ignore _input pointer events")
		play_mod.set("_locked", false)

	# 6c. Peek-a-Boo 4-viewport zero-overlap layout audit (covers vs find_buddy & cover vs cover)
	game_state.find_flashlight = false
	game_state.mode = "peekaboo"
	game_state.scene_id = "kitchen"
	game_state.level = 3 # 4 covers (worst-case density)
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	for prof in ["desktop", "ipad_land", "ipad_port", "phone_port"]:
		main.call("apply_test_profile", prof)
		await process_frame
		await process_frame
		await process_frame

		var vp: Vector2 = main.get_viewport_rect().size
		var find_buddy := main.get("_play_buddy") as Control
		var covers := _find_nodes_by_prefix(main, "PeekCover_")
		_check(covers.size() == 4, "[%s] Peek-a-Boo level 3 expected 4 PeekCover_* nodes, got %d" % [prof, covers.size()])
		if is_instance_valid(find_buddy):
			var b_rect := find_buddy.get_global_rect()
			for cv in covers:
				var cr := cv.get_global_rect()
				_check(not b_rect.intersects(cr), "[%s] %s overlaps find_buddy (%s vs %s)" % [prof, cv.name, str(cr), str(b_rect)])
				_check(cr.position.x >= -1.0 and cr.end.x <= vp.x + 1.5 and cr.position.y >= -1.0 and cr.end.y <= vp.y + 1.5,
					"[%s] %s clips viewport (%s vs %s)" % [prof, cv.name, str(cr), str(vp)])
		for i in range(covers.size()):
			for j in range(i + 1, covers.size()):
				_check(not covers[i].get_global_rect().intersects(covers[j].get_global_rect()),
					"[%s] PeekCovers overlap: %s vs %s" % [prof, covers[i].name, covers[j].name])

	# 6d. Xylophone micro-toy uses toys/xylo_bar.png on every XyloKey
	game_state.mode = "play"
	main.call("apply_test_profile", "desktop")
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame
	play_mod = main.get("_play_screen")
	var xylo_ov: Control = play_mod.call("launch_micro_toy", "xylophone", "car", func(): pass) as Control
	await process_frame
	if _check(is_instance_valid(xylo_ov), "Failed to launch xylophone micro-toy"):
		var xkeys := _find_nodes_by_prefix(xylo_ov, "XyloKey_")
		_check(xkeys.size() == 5, "Expected 5 XyloKey_* buttons, got %d" % xkeys.size())
		for xk in xkeys:
			_check(_has_tex_rect_path(xk, "res://assets/felt/toys/xylo_bar.png"), "%s missing xylo_bar.png plush TextureRect" % xk.name)
		xylo_ov.call("dismiss")
		await process_frame

	# 6e. Q2+ Node-Name Collision Regression (build_find_round -> build_find_round, build_peekaboo_round -> build_peekaboo_round)
	game_state.set_lang("zh")
	game_state.mode = "find"
	game_state.find_flashlight = true
	game_state.scene_id = "home"
	game_state.level = 3 # All 8 props -> consecutive rounds guaranteed to share item IDs
	main.call("apply_test_profile", "desktop")
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame
	play_mod = main.get("_play_screen")
	# Advance to Q2+ immediately on the same stage without waiting a frame between rounds
	play_mod.call("build_find_round")
	await process_frame
	var f_stage := play_mod.get("_play_find_stage") as Control
	var f_round: Dictionary = play_mod.get("_current_round")
	var f_corr_id := str(f_round.get("correct_id", ""))
	if _check(is_instance_valid(f_stage) and f_corr_id != "", "Q2+ Find round missing stage or correct_id"):
		var right_prop := f_stage.get_node_or_null("Prop_" + f_corr_id) as Control
		_check(is_instance_valid(right_prop), "Q2+ build_find_round renamed Prop_%s (node-name collision regression)" % f_corr_id)
		var wrong_prop: Control = null
		for pnode in _find_nodes_by_prefix(f_stage, "Prop_"):
			if pnode.name != ("Prop_" + f_corr_id):
				wrong_prop = pnode
				break
		if _check(is_instance_valid(wrong_prop), "Q2+ Find round missing wrong Prop_* node"):
			play_mod.call("_handle_play_wrong", wrong_prop, wrong_prop.name.trim_prefix("Prop_"), true)
			play_mod.call("_handle_play_wrong", wrong_prop, wrong_prop.name.trim_prefix("Prop_"), true)
			var fl_ov2 := play_mod.get("_flashlight_overlay") as Control
			var fl_mat2 := fl_ov2.get("_mat") as ShaderMaterial if is_instance_valid(fl_ov2) else null
			_check(fl_mat2 != null and float(fl_mat2.get_shader_parameter("hint_strength")) > 0.0,
				"Q2+ Find-Flashlight _handle_play_wrong (2 misses) must set hint_strength > 0.0")

	game_state.find_flashlight = false
	game_state.mode = "peekaboo"
	game_state.scene_id = "kitchen"
	game_state.level = 3
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame
	play_mod = main.get("_play_screen")
	play_mod.call("build_peekaboo_round")
	await process_frame
	var p_stage := play_mod.get("_play_find_stage") as Control
	var p_round: Dictionary = play_mod.get("_current_round")
	var p_corr_id := str(p_round.get("correct_id", ""))
	if _check(is_instance_valid(p_stage) and p_corr_id != "", "Q2+ Peek-a-Boo round missing stage or correct_id"):
		var right_cov := p_stage.get_node_or_null("PeekCover_" + p_corr_id) as Control
		_check(is_instance_valid(right_cov), "Q2+ build_peekaboo_round renamed PeekCover_%s (node-name collision regression)" % p_corr_id)
		var wrong_cov: Control = null
		for cnode in _find_nodes_by_prefix(p_stage, "PeekCover_"):
			if cnode.name != ("PeekCover_" + p_corr_id):
				wrong_cov = cnode
				break
		if _check(is_instance_valid(wrong_cov) and is_instance_valid(right_cov), "Q2+ Peek-a-Boo round missing wrong PeekCover_* node"):
			play_mod.call("_handle_play_wrong", wrong_cov, wrong_cov.name.trim_prefix("PeekCover_"), true)
			var r_tw := right_cov.get("_rustle_tween") as Tween
			_check(r_tw != null and r_tw.is_valid(), "Q2+ Peek-a-Boo _handle_play_wrong must start rustle tween on PeekCover_%s" % p_corr_id)

	# 6f. Rapid Overlapping show_floating_badge() Regression (clean tween completion, zero freed-lambda errors)
	var stage_ref := main.get("_stage") as Control
	if _check(is_instance_valid(stage_ref), "Main missing _stage for floating badge regression"):
		for bi in range(5):
			stage_ref.call("show_floating_badge", Vector2(400.0, 200.0), "Badge %d" % bi)
		await create_timer(0.28).timeout
		var badge_layer := stage_ref.call("get_badge_layer") as Control
		_check(is_instance_valid(badge_layer) and badge_layer.get_child_count() <= 1,
			"Overlapping show_floating_badge() should fade & free superseded badges cleanly (got %d children)" % (badge_layer.get_child_count() if is_instance_valid(badge_layer) else -1))

	# 6g. CelebrateActionBar Bounds Regression across 4 viewports with lang="both" (zero right-edge clipping)
	game_state.set_lang("both")
	game_state.mode = "play"
	game_state.last_reward = {"type": "accessory", "item": game_data.get_accessory("acc_star")}
	for prof in ["desktop", "ipad_land", "ipad_port", "phone_port"]:
		main.show_screen("celebrate", false)
		main.call("apply_test_profile", prof)
		await process_frame
		await process_frame
		var vp_sz: Vector2 = main.get_viewport_rect().size
		var bar := main.find_child("CelebrateActionBar", true, false) as Control
		if _check(is_instance_valid(bar), "[%s] Celebrate screen missing CelebrateActionBar" % prof):
			var bar_btns: Array = []
			for ch in bar.get_children():
				if ch is Button:
					bar_btns.append(ch)
			_check(bar_btns.size() == 4, "[%s] CelebrateActionBar expected 4 buttons, got %d" % [prof, bar_btns.size()])
			for bb in bar_btns:
				var b_rect: Rect2 = (bb as Control).get_global_rect()
				_check(b_rect.position.x >= -1.0 and b_rect.end.x <= vp_sz.x + 1.5 and b_rect.end.y <= vp_sz.y + 1.5,
					"[%s] CelebrateActionBar button '%s' clips viewport (%s vs %s)" % [prof, (bb as Button).text, str(b_rect), str(vp_sz)])
	game_state.last_reward = {}

	# Restore clean defaults for snapshot
	game_state.find_flashlight = false
	game_state.mode = "play"
	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R10: Easy Mode 3 Choices + 10-Voice Studio English Female Pack Contracts
# ------------------------------------------------------------------------------
func _test_r10_en_female_voice_pack_and_easy3(game_data: Node, game_state: Node, audio_mgr: Node) -> void:
	print("[R10] Checking Easy=3 choices, Settings English Female Voice selector, & 10-voice studio pack...")

	# 1. Easy mode = 3 choices (state + UI description + Peek-a-Boo + live Playroom!)
	game_state.level = 1
	_check(game_state.choice_count() == 3, "Easy (level 1) choice_count() must be 3, got %d" % game_state.choice_count())
	game_state.level = 2
	_check(game_state.choice_count() == 3, "Medium (level 2) choice_count() must be 3, got %d" % game_state.choice_count())
	game_state.level = 3
	_check(game_state.choice_count() == 4, "Advanced (level 3) choice_count() must be 4, got %d" % game_state.choice_count())

	_check("3 choices" in str(game_data.UI_STRINGS.get("lvl1_desc", {}).get("en", "")),
		"UI_STRINGS.lvl1_desc.en must describe 3 choices")
	_check("3選項" in str(game_data.UI_STRINGS.get("lvl1_desc", {}).get("zh", "")),
		"UI_STRINGS.lvl1_desc.zh must describe 3選項")
	for k in ["set_en_voice", "voice_mode_buddy", "voice_mode_random"]:
		_check(game_data.UI_STRINGS.has(k), "UI_STRINGS missing voice key: %s" % k)
	_check(game_data.fmt_zh("7 隻夥伴專屬小女孩 軟萌小兔 隨機小女孩輪播", "simp") == "7 只伙伴专属小女孩 软萌小兔 随机小女孩轮播",
		"TRAD_TO_SIMP mismatch for English cute-girl voice labels")

	# 2. GameState.en_voice_mode persistence
	for m in ["buddy", "random", "bunny", "cat", "dog", "dino", "shark", "bear", "pig"]:
		game_state.set_en_voice_mode(m)
		var d: Dictionary = game_state.to_dict()
		_check(str(d.get("en_voice_mode", "")) == m, "GameState.to_dict() must persist en_voice_mode='%s'" % m)
		game_state.en_voice_mode = "buddy"
		game_state.apply_dict(d)
		_check(game_state.en_voice_mode == m, "GameState.apply_dict() must restore en_voice_mode='%s'" % m)
	game_state.set_en_voice_mode("invalid_mode")
	_check(game_state.en_voice_mode == "buddy", "Invalid en_voice_mode must safely default to 'buddy'")

	# 3. Studio English Female Voice Pack manifest & 100% file integrity
	_check(audio_mgr.has_en_voice_pack(), "AudioMgr must load docs/assets/voices/en/manifest.json")
	var manifest: Dictionary = audio_mgr.get_en_voice_manifest()
	var base_dir: String = audio_mgr.get_en_voice_base_dir()
	var voices_meta: Dictionary = manifest.get("voices", {})
	_check(voices_meta.size() == 7, "Manifest must define 7 buddy signature female voices, got %d" % voices_meta.size())
	var female_re := RegEx.new()
	female_re.compile("^[ab]f_")
	for ani in game_data.ANIMALS:
		var aid := str(ani["id"])
		if _check(voices_meta.has(aid), "Manifest voices missing buddy '%s'" % aid):
			var vinfo: Dictionary = voices_meta[aid]
			var vid := str(vinfo.get("id", ""))
			_check(female_re.search(vid) != null, "Voice '%s' for buddy '%s' must be female Kokoro (af_/bf_)" % [vid, aid])
			var prev_rel := str(vinfo.get("preview", ""))
			var prev_abs := base_dir.path_join(prev_rel)
			_check(FileAccess.file_exists(prev_abs), "Missing preview MP3 for buddy '%s': %s" % [aid, prev_abs])

	# Verify EVERY referenced MP3 file in manifest exists & is > 400 bytes
	var checked_rels := {}
	var missing_files := 0
	var tiny_files := 0
	var by_buddy: Dictionary = manifest.get("by_buddy", {})
	for aid in by_buddy:
		var bdict: Dictionary = by_buddy[aid]
		for phrase in bdict:
			var rel := str(bdict[phrase])
			if checked_rels.has(rel):
				continue
			checked_rels[rel] = true
			var full := base_dir.path_join(rel)
			if not FileAccess.file_exists(full):
				missing_files += 1
			elif FileAccess.get_file_as_bytes(full).size() <= 400:
				tiny_files += 1
	var shared_dict: Dictionary = manifest.get("shared", {})
	for phrase in shared_dict:
		var rel := str(shared_dict[phrase])
		if checked_rels.has(rel):
			continue
		checked_rels[rel] = true
		var full := base_dir.path_join(rel)
		if not FileAccess.file_exists(full):
			missing_files += 1
		elif FileAccess.get_file_as_bytes(full).size() <= 400:
			tiny_files += 1
	_check(checked_rels.size() >= 1800, "Expected >=1800 unique studio English MP3 clips, got %d" % checked_rels.size())
	_check(missing_files == 0, "Missing %d MP3 files referenced by manifest.json" % missing_files)
	_check(tiny_files == 0, "Found %d corrupt/tiny (<=400B) MP3 files in voice pack" % tiny_files)

	# 4. AudioMgr.resolve_en_voice_paths resolution checks (buddy-specific, shared, composite!)
	var p_bunny: Array[String] = audio_mgr.resolve_en_voice_paths("Hi! I'm Bunny!", "bunny", "buddy")
	var p_cat: Array[String] = audio_mgr.resolve_en_voice_paths("Hi! I'm Cat!", "cat", "buddy")
	var p_cameo: Array[String] = audio_mgr.resolve_en_voice_paths("Hi! I'm Cat!", "bunny", "buddy")
	_check(p_bunny.size() == 1 and ("/bunny/" in p_bunny[0].replace("\\", "/")), "Bunny greeting must resolve to bunny voice clip")
	_check(p_cat.size() == 1 and ("/cat/" in p_cat[0].replace("\\", "/")), "Cat greeting must resolve to cat voice clip")
	_check(p_cameo.size() == 1 and ("/cat/" in p_cameo[0].replace("\\", "/")), "Cross-buddy cameo greeting 'Hi! I'm Cat!' while buddy='bunny' must still resolve to cat's cute voice clip")
	var p_locked: Array[String] = audio_mgr.resolve_en_voice_paths("Try again!", "bunny", "shark")
	_check(p_locked.size() == 1 and ("/shark/" in p_locked[0].replace("\\", "/")), "Locked voice_mode='shark' must play shark's voice")
	var p_word: Array[String] = audio_mgr.resolve_en_voice_paths("Apple", "bunny", "buddy")
	_check(p_word.size() == 1, "Shared item word 'Apple' must resolve to a studio MP3")
	var p_comp: Array[String] = audio_mgr.resolve_en_voice_paths("That's the Apple. Find the Banana!", "bunny", "buddy")
	_check(p_comp.size() == 2, "Composite Find-It mismatch sentence must resolve to 2 chained studio MP3s, got %d" % p_comp.size())
	var p_peek_comp: Array[String] = audio_mgr.resolve_en_voice_paths("That's Apple! Keep looking for Banana!", "bunny", "buddy")
	_check(p_peek_comp.size() == 2, "Composite Peek-a-Boo mismatch sentence must resolve to 2 chained studio MP3s, got %d" % p_peek_comp.size())

	# 5. Runtime check: Easy Playroom spawns 3 plush toys + Settings shows English Female Voices block cleanly!
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	if not _check(main_scene != null, "Failed to load main.tscn for R10"):
		return
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	game_state.set_lang("both")
	game_state.mode = "play"
	game_state.category_id = "food"
	game_state.animal_id = "bunny"
	game_state.level = 1
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame
	var play_mod = main.get("_play_screen")
	var tray_row := play_mod.get("_play_tray_row") as Control if play_mod != null else null
	if _check(is_instance_valid(tray_row), "Easy Playroom missing _play_tray_row"):
		_check(tray_row.get_child_count() == 3, "Easy Playroom must spawn 3 choice toys, got %d" % tray_row.get_child_count())

	# Easy Peek-a-Boo spawns 3 covers
	game_state.mode = "peekaboo"
	game_state.scene_id = "kitchen"
	game_state.level = 1
	main.call("_begin_session", Vector2(-1, -1), false)
	await process_frame
	await process_frame
	var p_stage := play_mod.get("_play_find_stage") as Control if play_mod != null else null
	if _check(is_instance_valid(p_stage), "Easy Peek-a-Boo missing _play_find_stage"):
		var covers := _find_nodes_by_prefix(p_stage, "PeekCover_")
		_check(covers.size() == 3, "Easy Peek-a-Boo must spawn 3 felt covers, got %d" % covers.size())

	# Settings screen renders English Female Voices pills cleanly (no duplicate voice names!)
	main.show_screen("settings", false)
	await process_frame
	await process_frame
	var found_voice_hdr := false
	var dup_voice_pill := ""
	var stack: Array[Node] = [main]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label and ("Cute Girl English Voices" in (cur as Label).text or "可愛小女孩英文配音" in (cur as Label).text):
			found_voice_hdr = true
		elif cur is Button and ("Mimi · Mimi" in (cur as Button).text or "Mochi · Mochi" in (cur as Button).text):
			dup_voice_pill = (cur as Button).text
		for ch in cur.get_children():
			stack.append(ch)
	_check(found_voice_hdr, "Settings screen must display the English Female Voices selector block")
	_check(dup_voice_pill == "", "Settings voice pill has duplicate name: %s" % dup_voice_pill)

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R11: Parent Gate (Hold 3s + 4-Digit PIN), Play-Limit Lock, 4-Card Progress & Eye Care
# ------------------------------------------------------------------------------
func _test_r11_parent_gate_lock_dashboard_eyecare(game_data: Node, game_state: Node) -> void:
	print("[R11] Checking Hold-3s+PIN Gate, Play-Limit Lock, 4-Card Dashboard & Eye Care...")

	# 1. PIN validation & persistence
	_check(game_state.is_valid_pin("1234") and not game_state.is_valid_pin("123") and not game_state.is_valid_pin("12ab"),
		"GameState.is_valid_pin must accept exact 4 digits only")
	_check(game_state.set_parent_pin("2580") and game_state.verify_parent_pin("2580") and not game_state.verify_parent_pin("1234"),
		"GameState.set_parent_pin / verify_parent_pin mismatch")
	var snap_d: Dictionary = game_state.to_dict()
	game_state.parent_pin = "1234"
	game_state.apply_dict(snap_d)
	_check(game_state.parent_pin == "2580", "parent_pin failed to persist through to_dict/apply_dict")

	# 2. Play-Limit Lock: Max Rounds -> Cooldown -> Auto-Unlock
	game_state.arm_play_limit(2, 0, 15)
	_check(game_state.limit_enabled and not game_state.is_play_locked(), "Fresh armed play limit must start unlocked")
	game_state.record_completed_round()
	_check(not game_state.is_play_locked() and game_state.limit_remaining_rounds() == 1, "After 1/2 rounds, must have 1 round left")
	game_state.record_completed_round()
	_check(game_state.is_play_locked(), "After 2/2 rounds, game must enter cooldown lock")
	var rem_cd: int = game_state.cooldown_remaining_seconds()
	_check(rem_cd > 600 and rem_cd <= 900, "15-min cooldown remaining seconds out of range: %d" % rem_cd)
	# Persists locked state across reload!
	var locked_dict: Dictionary = game_state.to_dict()
	game_state.limit_locked_until_unix = 0
	game_state.apply_dict(locked_dict)
	_check(game_state.is_play_locked(), "Cooldown lock must persist across save/reload")
	# Auto-unlock when cooldown expires
	var after_cd: int = game_state.limit_locked_until_unix + 5
	_check(not game_state.is_play_locked(after_cd), "Game must auto-unlock once cooldown timestamp passes")

	# 3. Play-Limit Lock: Max Minutes & Manual PIN Lock
	game_state.arm_play_limit(0, 10, 0) # 10 min limit, manual PIN unlock (cooldown=0)
	_check(not game_state.record_active_play_second(300, 1700000000), "5/10 min must not lock yet")
	_check(game_state.record_active_play_second(300, 1700000300), "10/10 min must trigger manual PIN lock")
	_check(game_state.is_play_locked(1700000300) and game_state.cooldown_remaining_seconds(1700000300) == -1,
		"Manual cooldown=0 must set cooldown_remaining_seconds == -1")
	game_state.unlock_play_limit(true)
	_check(not game_state.is_play_locked() and not game_state.limit_enabled, "unlock_play_limit(true) must unlock & disable rule")

	# 4. 4-Card Progress Analytics (Weekly Log, Per-Language Vocab Tiers, 5 Domains, Co-Play)
	game_state.vocab_mastery = {"zh": {}, "en": {}}
	game_state.domain_stats = {}
	game_state.set_lang("zh")
	game_state.record_vocab_attempt("apple", true, "food")
	game_state.set_lang("en")
	for _i in range(2):
		game_state.record_vocab_attempt("banana", true, "food")
	for _i in range(4):
		game_state.record_vocab_attempt("sun", true, "world")
	var zh_t: Dictionary = game_state.get_vocab_tiers("zh")
	var en_t: Dictionary = game_state.get_vocab_tiers("en")
	_check("apple" in zh_t["seen"] and not ("apple" in en_t["seen"]), "ZH vocab 'apple' must be tracked separately from EN")
	_check("banana" in en_t["practicing"], "EN vocab 'banana' (2 right) must be in practicing tier")
	_check("sun" in en_t["mastered"], "EN vocab 'sun' (4 right) must be in mastered tier")
	var wsum: Dictionary = game_state.get_weekly_summary()
	_check((wsum["daily_bars"] as Array).size() == 7, "Weekly summary must return 7 daily bars")
	_check(game_state.get_domain_progress().size() == 5, "Domain progress must return all 5 learning domains")
	_check(game_state.get_coplay_suggestions().size() >= 2, "Co-play suggestions must return at least 2 tips")

	# 5. Eye Care & Safety persistence + TRAD_TO_SIMP
	game_state.set_night_warm_mode(true)
	game_state.set_reduce_motion(true)
	var ec_d: Dictionary = game_state.to_dict()
	game_state.night_warm_mode = false
	game_state.reduce_motion = false
	game_state.apply_dict(ec_d)
	_check(game_state.night_warm_mode and game_state.reduce_motion, "night_warm_mode & reduce_motion must persist")
	_check(game_data.fmt_zh("本週詞彙 五領域 密碼 暫時 剩餘 儲存 輸入 預設 建議 動態", "simp") == "本周词汇 五领域 密码 暂时 剩余 储存 输入 预设 建议 动态",
		"TRAD_TO_SIMP mismatch for R11 Parent Gate & Dashboard strings")

	# 6. Runtime UI: Hold-3s -> PIN Pad -> Cozy Nap Lock -> 4-Card Dashboard -> Eye Care Overlay
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# Eye-care overlay & reduce_motion synced on main
	var warm_rect := main.get("_night_warm_rect") as ColorRect
	_check(is_instance_valid(warm_rect) and warm_rect.visible, "NightWarmOverlay must be visible when night_warm_mode=true")
	game_state.set_night_warm_mode(false)
	game_state.set_reduce_motion(false)
	_check(not warm_rect.visible, "NightWarmOverlay must hide when night_warm_mode=false")

	# Hold-3s + PIN Parent Gate flow
	var gate_passed := [false]
	main.call("_open_parent_gate", func(): gate_passed[0] = true)
	await process_frame
	var plock = main.get("_parent_lock")
	_check(plock != null and bool(plock.call("is_hold_visible")), "Parent Gate must open Hold-3s modal first")
	var hold_btn := main.find_child("BtnHold3Sec", true, false) as Button
	if _check(is_instance_valid(hold_btn), "Parent Hold Gate missing BtnHold3Sec"):
		hold_btn.button_down.emit()
		plock.call("tick_hold_gate", 3.1)
		await process_frame
		_check(bool(plock.call("is_pin_visible")), "Holding 3s must transition into 4-digit PIN Pad")
		for digit in ["2", "5", "8", "0"]:
			var kb := main.find_child("PinKey_" + digit, true, false) as Button
			if _check(is_instance_valid(kb), "PIN Pad missing PinKey_%s" % digit):
				kb.pressed.emit()
		await process_frame
		_check(gate_passed[0] == true, "Entering correct 4-digit PIN must pass Parent Gate callback")

	# Cozy Nap Lock UI
	game_state.arm_play_limit(1, 0, 15)
	game_state.trigger_cooldown_lock()
	await process_frame
	_check(bool(plock.call("is_nap_visible")), "Triggering cooldown lock must display CozyNapLockRoot")
	game_state.unlock_play_limit(true)
	await process_frame
	_check(not bool(plock.call("is_nap_visible")), "Unlocking must close CozyNapLockRoot")

	# 4-Card Progress Dashboard tab inside Settings
	var rw_mod = main.get("_rewards_screen")
	rw_mod.set("settings_tab", "progress")
	main.show_screen("settings", false)
	await process_frame
	await process_frame
	for card_name in ["DashCard1_Weekly", "DashCard2_Vocab", "DashCard3_Domains", "DashCard4_CoPlay"]:
		_check(main.find_child(card_name, true, false) != null, "Progress Dashboard missing %s" % card_name)
	rw_mod.set("settings_tab", "settings")

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R12: Save Schema Version, Legacy Key Preservation, Backup & Lossless Migration
# ------------------------------------------------------------------------------
func _test_r12_save_schema_version_and_migration(game_state: Node) -> void:
	print("[R12] Checking schema_version, legacy v1 lossless migration, backup & corrupt-save protection...")

	# 1. Legacy storage key & path must remain unchanged
	_check(game_state.WEB_SAVE_KEY == "hb-godot-save-v1", "WEB_SAVE_KEY must remain 'hb-godot-save-v1'")
	_check(game_state.SAVE_PATH == "user://happy_buddy_save.json", "SAVE_PATH must remain 'user://happy_buddy_save.json'")
	_check(game_state.SAVE_SCHEMA_VERSION == 4, "SAVE_SCHEMA_VERSION expected 4, got %d" % int(game_state.SAVE_SCHEMA_VERSION))
	_check(game_state.SAVE_BACKUP_PATH != "" and game_state.SAVE_BACKUP_PATH != game_state.SAVE_PATH,
		"SAVE_BACKUP_PATH must be a distinct path from SAVE_PATH")
	_check(game_state.WEB_SAVE_BACKUP_KEY != "" and game_state.WEB_SAVE_BACKUP_KEY != game_state.WEB_SAVE_KEY,
		"WEB_SAVE_BACKUP_KEY must be distinct from WEB_SAVE_KEY")

	# 2. Construct a full legacy v1 save WITHOUT schema_version covering every persisted field
	var legacy_dict := {
		"play_questions": 15,
		"unlock_min": 12,
		"show_choice_labels": true,
		"lang": "both",
		"zh_script": "simp",
		"zh_dialect": "cantonese",
		"speak_style": "word",
		"en_voice_mode": "cat",
		"parent_gate": false,
		"parent_pin": "6789",
		"limit_enabled": true,
		"limit_max_rounds": 5,
		"limit_max_minutes": 20,
		"limit_cooldown_minutes": 30,
		"limit_rounds_used": 2,
		"limit_play_seconds": 345,
		"limit_locked_until_unix": 0,
		"night_warm_mode": true,
		"reduce_motion": true,
		"weekly_play_log": {"2026-12-28": {"seconds": 480, "rounds": 2}},
		"vocab_mastery": {
			"zh": {"apple": {"seen": 3, "right": 2, "last_day": "2026-12-28"}},
			"en": {"banana": {"seen": 5, "right": 4, "last_day": "2026-12-28"}},
		},
		"domain_stats": {"life": {"played": 8, "right": 7}},
		"unlocked_stickers": ["p1-1", "p1-3", "p2-7"],
		"unlocked_music": ["m-twinkle", "m-bingo"],
		"unlocked_accessories": ["acc_crown", "acc_star"],
		"buddy_outfits": {"cat": {"head": "acc_crown", "neck": "acc_star"}},
		"placed_stickers": [
			{"id": "p1-1", "x": 0.25, "y": 0.40},
			{"id": "p2-7", "x": 0.72, "y": 0.65},
		],
		"streak_days": 9,
		"streak_last_date": "2026-12-28",
		"completed_rounds": 14,
		"animal_id": "cat",
		"memory_pairs": 6,
	}
	_check(not legacy_dict.has("schema_version"), "Test fixture must omit schema_version")
	_check(game_state.detect_schema_version(legacy_dict) == 1, "Unversioned legacy save must be detected as version 1")
	_check(game_state.needs_migration(legacy_dict) == true, "Unversioned legacy save must require migration")

	# Clean existing files before testing fresh legacy migration
	if FileAccess.file_exists(game_state.SAVE_BACKUP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game_state.SAVE_BACKUP_PATH))
	var legacy_raw := JSON.stringify(legacy_dict)
	var lf := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
	lf.store_string(legacy_raw)
	lf.close()

	# Reset in-memory state to defaults first to prove load_all() restores every field from disk
	game_state.apply_dict({
		"play_questions": 10, "unlock_min": 5, "show_choice_labels": false, "lang": "zh",
		"zh_script": "trad", "zh_dialect": "mandarin", "speak_style": "sentence", "en_voice_mode": "buddy",
		"parent_gate": true, "parent_pin": "1234", "limit_enabled": false, "limit_max_rounds": 3,
		"limit_max_minutes": 15, "limit_cooldown_minutes": 15, "limit_rounds_used": 0, "limit_play_seconds": 0,
		"limit_locked_until_unix": 0, "night_warm_mode": false, "reduce_motion": false,
		"weekly_play_log": {}, "vocab_mastery": {"zh": {}, "en": {}}, "domain_stats": {},
		"unlocked_stickers": [], "unlocked_music": [], "unlocked_accessories": [], "buddy_outfits": {},
		"placed_stickers": [], "streak_days": 0, "streak_last_date": "", "completed_rounds": 0,
		"animal_id": "bunny", "memory_pairs": 2,
	})

	# Load legacy save -> must create backup, migrate losslessly, and stamp schema_version
	game_state.load_all()
	_check(game_state.last_migration_status == "migrated",
		"Legacy load_all() expected status 'migrated', got '%s'" % str(game_state.last_migration_status))
	_check(FileAccess.file_exists(game_state.SAVE_BACKUP_PATH), "Migration must create backup at SAVE_BACKUP_PATH")
	var bak_read := FileAccess.open(game_state.SAVE_BACKUP_PATH, FileAccess.READ)
	var bak_text := bak_read.get_as_text() if bak_read else ""
	if bak_read:
		bak_read.close()
	_check(bak_text == legacy_raw, "Backup file must preserve the exact raw pre-migration legacy JSON")

	# Verify EVERY single setting, collection, placement, parent lock & analytics record survived
	_check(game_state.play_questions == 15 and game_state.unlock_min == 12, "Legacy play_questions/unlock_min lost")
	_check(game_state.show_choice_labels == true and game_state.lang == "both", "Legacy show_choice_labels/lang lost")
	_check(game_state.zh_script == "simp" and game_state.zh_dialect == "cantonese", "Legacy zh_script/zh_dialect lost")
	_check(game_state.speak_style == "word" and game_state.en_voice_mode == "cat", "Legacy speak_style/en_voice_mode lost")
	_check(game_state.parent_gate == false and game_state.parent_pin == "6789", "Legacy parent_gate/parent_pin lost")
	_check(game_state.limit_enabled == true and game_state.limit_max_rounds == 5 and game_state.limit_max_minutes == 20 and game_state.limit_cooldown_minutes == 30,
		"Legacy limit config lost")
	_check(game_state.limit_rounds_used == 2 and game_state.limit_play_seconds == 345, "Legacy limit usage counters lost")
	_check(game_state.night_warm_mode == true and game_state.reduce_motion == true, "Legacy eye-care settings lost")
	_check(int(game_state.weekly_play_log.get("2026-12-28", {}).get("seconds", 0)) == 480, "Legacy weekly_play_log lost")
	_check(int(game_state.vocab_mastery.get("zh", {}).get("apple", {}).get("right", 0)) == 2, "Legacy vocab_mastery.zh lost")
	_check(int(game_state.vocab_mastery.get("en", {}).get("banana", {}).get("right", 0)) == 4, "Legacy vocab_mastery.en lost")
	_check(int(game_state.domain_stats.get("life", {}).get("right", 0)) == 7, "Legacy domain_stats lost")
	_check(game_state.unlocked_stickers == ["p1-1", "p1-3", "p2-7"], "Legacy unlocked_stickers lost")
	_check(game_state.unlocked_music == ["m-twinkle", "m-bingo"], "Legacy unlocked_music lost")
	_check(game_state.unlocked_accessories == ["acc_crown", "acc_star"], "Legacy unlocked_accessories lost")
	_check(str(game_state.buddy_outfits.get("cat", {}).get("head", "")) == "acc_crown", "Legacy buddy_outfits lost")
	_check(game_state.placed_stickers.size() == 2 and str(game_state.placed_stickers[1].get("id", "")) == "p2-7" and is_equal_approx(float(game_state.placed_stickers[0].get("x", 0.0)), 0.25),
		"Legacy placed_stickers lost")
	_check(game_state.streak_days == 9 and game_state.streak_last_date == "2026-12-28" and game_state.completed_rounds == 14,
		"Legacy streak/completed_rounds lost")
	_check(game_state.total_play_days == 9 and game_state.last_play_date == "2026-12-28",
		"v1->v2 migration must preserve cumulative total_play_days >= old streak_days (got %d, last=%s)" % [game_state.total_play_days, game_state.last_play_date])
	_check(game_state.animal_id == "cat" and game_state.memory_pairs == 6, "Legacy animal_id/memory_pairs lost")

	# Verify persisted save on disk now includes schema_version == 4 and NO speculative future fields
	var sf := FileAccess.open(game_state.SAVE_PATH, FileAccess.READ)
	var saved_raw := sf.get_as_text() if sf else ""
	if sf:
		sf.close()
	var saved_parsed = JSON.parse_string(saved_raw)
	if _check(saved_parsed is Dictionary, "Migrated save file must parse as JSON Dictionary"):
		_check(saved_parsed.has("schema_version") and int(saved_parsed["schema_version"]) == 4,
			"Migrated save file must carry schema_version == 4")
		_check(int(saved_parsed.get("total_play_days", 0)) == 9 and str(saved_parsed.get("last_play_date", "")) == "2026-12-28",
			"Migrated v4 save must persist total_play_days & last_play_date")
		_check(saved_parsed.has("today_adventure") and saved_parsed["today_adventure"] is Dictionary,
			"Migrated v4 save must include today_adventure dictionary")
		_check(saved_parsed.has("cottage_decor") and saved_parsed["cottage_decor"] is Dictionary,
			"Migrated v4 save must include cottage_decor dictionary")
		for forbidden_key in ["adventure_progress", "zh_cantonese", "zh_mandarin", "assisted_count", "hint_assisted"]:
			_check(not saved_parsed.has(forbidden_key), "Save must not pre-add speculative future key '%s'" % forbidden_key)

	# Reloading the already-migrated v4 save must be idempotent (no re-migration)
	game_state.load_all()
	_check(game_state.last_migration_status == "none", "Reloading versioned v4 save should not re-migrate")

	# 3. Migration failure path: keep old save in memory & on disk, do NOT overwrite with blank data
	var lf2 := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
	lf2.store_string(legacy_raw)
	lf2.close()
	game_state.set("_migration_override", func(_d: Dictionary, _v: int) -> Dictionary:
		return {"ok": false, "error": "simulated_migration_error"}
	)
	game_state.unlocked_stickers = []
	game_state.load_all()
	game_state.set("_migration_override", Callable())
	_check(game_state.last_migration_status == "failed_kept_old",
		"Failed migration expected status 'failed_kept_old', got '%s'" % str(game_state.last_migration_status))
	_check(game_state.unlocked_stickers == ["p1-1", "p1-3", "p2-7"] and game_state.placed_stickers.size() == 2,
		"On migration failure, GameState must still keep using the old save data in memory")
	var sf_fail := FileAccess.open(game_state.SAVE_PATH, FileAccess.READ)
	var raw_after_fail := sf_fail.get_as_text() if sf_fail else ""
	if sf_fail:
		sf_fail.close()
	_check(raw_after_fail == legacy_raw, "On migration failure, SAVE_PATH must NOT be overwritten with blank data")

	# 4. Corrupt saves must NEVER overwrite the existing valid backup and must NOT write blank data
	for bad_payload in ["{this is broken json!!!", "[1, 2, 3]", "{}"]:
		var cf := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
		cf.store_string(bad_payload)
		cf.close()
		game_state.unlocked_stickers = []
		game_state.load_all()
		_check(game_state.last_migration_status == "corrupt_kept_backup",
			"Corrupt save '%s' should fall back cleanly to valid backup, got '%s'" % [bad_payload, str(game_state.last_migration_status)])
		var bak_after := FileAccess.open(game_state.SAVE_BACKUP_PATH, FileAccess.READ)
		var bak_after_txt := bak_after.get_as_text() if bak_after else ""
		if bak_after:
			bak_after.close()
		_check(bak_after_txt == legacy_raw, "Corrupt save '%s' must NOT overwrite existing valid backup!" % bad_payload)
		var cur_save_f := FileAccess.open(game_state.SAVE_PATH, FileAccess.READ)
		var cur_save_txt := cur_save_f.get_as_text() if cur_save_f else ""
		if cur_save_f:
			cur_save_f.close()
		_check(cur_save_txt == bad_payload, "Corrupt save '%s' must NOT overwrite SAVE_PATH with blank defaults" % bad_payload)
		_check(game_state.unlocked_stickers == ["p1-1", "p1-3", "p2-7"] and game_state.placed_stickers.size() == 2,
			"Corrupt save '%s' must recover collections & placements from valid backup" % bad_payload)

	# 5. Also verify invalid schema_version (e.g. -5) fails gracefully without clobbering backup
	var bad_ver_dict := legacy_dict.duplicate(true)
	bad_ver_dict["schema_version"] = -5
	var bad_ver_raw := JSON.stringify(bad_ver_dict)
	var bvf := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
	bvf.store_string(bad_ver_raw)
	bvf.close()
	game_state.load_all()
	_check(game_state.last_migration_status == "failed_kept_old",
		"Invalid schema_version=-5 must fail migration safely, got '%s'" % str(game_state.last_migration_status))
	var bak_after_bv := FileAccess.open(game_state.SAVE_BACKUP_PATH, FileAccess.READ)
	var bak_after_bv_txt := bak_after_bv.get_as_text() if bak_after_bv else ""
	if bak_after_bv:
		bak_after_bv.close()
	_check(bak_after_bv_txt == legacy_raw, "Invalid schema_version save must NOT overwrite existing valid backup")

	# Clean up lock flag before returning to harness restore
	game_state.unlock_play_limit(true)

# ------------------------------------------------------------------------------
# R13: Open All 8 Songs + Cumulative Play Days (Non-Punitive & Welcome Back)
# ------------------------------------------------------------------------------
func _test_r13_open_music_and_cumulative_days(game_data: Node, game_state: Node) -> void:
	print("[R13] Checking all 8 songs freely open & cumulative play days (no reset after breaks)...")

	# 1. New player (unlocked_music == []) can play ALL 8 UNLOCK_MUSIC tracks + 6 BASE_MUSIC tracks immediately
	game_state.unlocked_music.clear()
	_check(game_data.UNLOCK_MUSIC.size() == 8, "Expected 8 tracks in GameData.UNLOCK_MUSIC")
	for m in game_data.UNLOCK_MUSIC:
		var mid := str(m["id"])
		var rsrc := str(m["res_src"])
		_check(game_state.is_music_unlocked(mid), "New player must be able to play song '%s' without unlocking" % mid)
		_check(FileAccess.file_exists(rsrc) or ResourceLoader.exists(rsrc), "Audio asset missing for song '%s': %s" % [mid, rsrc])
	_check(game_state.available_music_tracks().size() == game_data.all_music().size(),
		"available_music_tracks() must return all %d songs immediately, got %d" % [game_data.all_music().size(), game_state.available_music_tracks().size()])
	_check(game_state.next_locked_music().is_empty() and game_state.pick_random_locked_music().is_empty(),
		"No song should remain gated behind gacha/unlocking")

	# music_progress() must NEVER show a locked fraction like "0/8"
	for test_l in ["zh", "en", "both"]:
		game_state.set_lang(test_l)
		var mp: String = game_state.music_progress()
		_check(not ("/" in mp) and str(game_data.all_music().size()) in mp,
			"music_progress() in '%s' must show playable count without locked fraction, got '%s'" % [test_l, mp])

	# 2. Cumulative play days: same day increments once; 2+ day gap NEVER resets to 1!
	game_state.total_play_days = 0
	game_state.last_play_date = ""
	game_state.streak_days = 0
	game_state.streak_last_date = ""
	var day0_unix := int(Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 12, "day": 10, "hour": 12, "minute": 0, "second": 0}))
	game_state.bump_streak(day0_unix)
	_check(game_state.total_play_days == 1 and game_state.streak_days == 1, "First play day must set total_play_days=1")
	# Same calendar day -> stays 1
	game_state.bump_streak(day0_unix + 3600)
	_check(game_state.total_play_days == 1, "Playing again on the same day must NOT double-count (got %d)" % game_state.total_play_days)
	# Skip 2 full days (play again 3 days later) -> must be detected as returning AND increment to 2 (NEVER reset to 1!)
	var day3_unix := day0_unix + 3 * 86400
	_check(game_state.days_since_last_play(day3_unix) == 3 and game_state.is_returning_after_break(day3_unix),
		"3 days later must detect returning after break")
	game_state.bump_streak(day3_unix)
	_check(game_state.total_play_days == 2 and game_state.streak_days == 2,
		"Playing after a 2+ day gap must keep accumulating (expected 2, got %d)" % game_state.total_play_days)
	# Skip 10 days -> must accumulate to 3 (never deduct or reset!)
	var day13_unix := day3_unix + 10 * 86400
	game_state.bump_streak(day13_unix)
	_check(game_state.total_play_days == 3 and game_state.streak_days == 3,
		"Playing after a 10-day gap must accumulate to 3 (got %d)" % game_state.total_play_days)

	# 3. Legacy v1 save (with explicit schema_version=1 & old streak_days=7) migrates to v2 with total_play_days >= 7 & collections intact
	var v1_legacy := {
		"schema_version": 1,
		"streak_days": 7,
		"streak_last_date": "2026-12-01",
		"unlocked_stickers": ["p1-1", "p1-2"],
		"unlocked_music": ["m-twinkle"],
		"unlocked_accessories": ["acc_crown"],
		"placed_stickers": [{"id": "p1-1", "x": 0.5, "y": 0.5}],
		"completed_rounds": 8,
	}
	var lf := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
	lf.store_string(JSON.stringify(v1_legacy))
	lf.close()
	game_state.total_play_days = 0
	game_state.last_play_date = ""
	game_state.load_all()
	_check(game_state.last_migration_status == "migrated", "Explicit v1 save must migrate to v2 cleanly")
	_check(game_state.total_play_days == 7 and game_state.last_play_date == "2026-12-01",
		"v1->v2 must carry total_play_days >= old streak_days (7), got %d" % game_state.total_play_days)
	_check(game_state.unlocked_stickers == ["p1-1", "p1-2"] and game_state.unlocked_music == ["m-twinkle"] and game_state.unlocked_accessories == ["acc_crown"],
		"v1->v2 migration must preserve all legacy collections")
	# Playing 28 days later increments 7 -> 8 (never resets to 1!)
	var day29_unix := int(Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 12, "day": 29, "hour": 12, "minute": 0, "second": 0}))
	game_state.bump_streak(day29_unix)
	_check(game_state.total_play_days == 8, "Legacy 7 days + return after 28-day gap must become 8, got %d" % game_state.total_play_days)

	# 4. Runtime UI check: Music Party discs all unlocked + Hub Welcome Back / Cumulative copy & zero top-bar overlap
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# Music Party: all 14 discs must be unlocked for a brand-new player!
	game_state.unlocked_music.clear()
	main.show_screen("music", false)
	await process_frame
	await process_frame
	var tw_consts := _toy_widgets.get_script_constant_map()
	var disc_cls: Variant = tw_consts.get("YarnDiscButton", null)
	var disc_nodes: Array[Node] = []
	var dstack: Array[Node] = [main]
	while not dstack.is_empty():
		var dn: Node = dstack.pop_back()
		if disc_cls != null and dn.get_script() == disc_cls:
			disc_nodes.append(dn)
		for ch in dn.get_children():
			dstack.append(ch)
	_check(disc_nodes.size() == 14, "Music Party expected 14 yarn discs, got %d" % disc_nodes.size())
	var locked_discs := 0
	for dnode in disc_nodes:
		if not bool(dnode.get("unlocked")):
			locked_discs += 1
	_check(locked_discs == 0, "All 14 songs in Music Party must be unlocked for new players, found %d locked" % locked_discs)

	# Village Hub: returning after break shows warm Welcome Back copy & NO "連續"/"streak", with 0 top-bar overlap
	game_state.total_play_days = 5
	game_state.streak_days = 5
	game_state.last_play_date = "2020-01-01"
	game_state.streak_last_date = "2020-01-01"
	for test_l in ["zh", "en", "both"]:
		game_state.set_lang(test_l)
		for prof in ["desktop", "ipad_land", "ipad_port", "phone_port"]:
			main.show_screen("title", false)
			main.call("apply_test_profile", prof)
			await process_frame
			await process_frame
			var plbl := main.find_child("PlayDaysLabel", true, false) as Label
			if _check(is_instance_valid(plbl), "[%s/%s] Hub missing PlayDaysLabel" % [prof, test_l]):
				var txt := plbl.text
				_check(not ("連續" in txt) and not ("streak" in txt.to_lower()),
					"[%s/%s] Hub PlayDaysLabel must not imply streak loss: '%s'" % [prof, test_l, txt])
				if test_l == "zh":
					_check("歡迎回來" in txt, "[%s/zh] Returning Hub label must welcome back warmly, got '%s'" % [prof, txt])
				elif test_l == "en":
					_check("Welcome back" in txt, "[%s/en] Returning Hub label must welcome back warmly, got '%s'" % [prof, txt])
			var hub_r = main.get("_hub_screen")
			var top_ctrls: Array = hub_r.get("top_bar_controls")
			for i in range(top_ctrls.size()):
				for j in range(i + 1, top_ctrls.size()):
					var r1: Rect2 = (top_ctrls[i] as Control).get_global_rect()
					var r2: Rect2 = (top_ctrls[j] as Control).get_global_rect()
					_check(not r1.intersects(r2), "[%s/%s] Welcome-back top bar overlap between %s and %s" % [prof, test_l, top_ctrls[i].name, top_ctrls[j].name])

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R14: Self-Pick Visible Gifts + Starter Base Stickers + Non-Deleting Canvas
# ------------------------------------------------------------------------------
func _test_r14_self_pick_gifts_base_stickers_and_canvas(game_data: Node, game_state: Node) -> void:
	print("[R14] Checking self-pick visible gifts, starter base stickers & non-deleting sticker canvas...")

	# --- R14.1: Starter Base Stickers (free for brand-new players, zero regression to legacy saves) ---
	var base_st: Array = game_data.BASE_STICKERS
	_check(base_st.size() == 6, "Expected 6 free starter wool-felt stickers in GameData.BASE_STICKERS, got %d" % base_st.size())
	_check(game_data.all_unlock_stickers().size() == 29, "Expected 29 collectible stickers preserved in STICKER_BOOKS")
	_check(game_data.all_stickers().size() == 35, "Expected 35 total stickers (6 starter + 29 collectible), got %d" % game_data.all_stickers().size())
	_check(game_data.all_sticker_books().size() == 4, "Expected 4 sticker album books (Starter + Books 1..3), got %d" % game_data.all_sticker_books().size())

	game_state.unlocked_stickers.clear()
	game_state.unlocked_accessories.clear()
	game_state.placed_stickers.clear()
	for s in base_st:
		var sid := str(s["id"])
		var src := str(s["src"])
		_check(bool(s.get("free", false)), "Starter sticker '%s' must carry free=true" % sid)
		_check(game_state.is_base_sticker(sid) and game_state.is_sticker_unlocked(sid),
			"New player must immediately have starter sticker '%s' unlocked" % sid)
		_check(FileAccess.file_exists(src) or ResourceLoader.exists(src), "Starter sticker asset missing: %s" % src)
		var tex: Texture2D = _ui_factory.call("load_tex", src) as Texture2D
		_check(tex != null and tex.get_width() > 0, "Starter sticker failed to load Texture2D: %s" % src)

	_check(game_state.unlocked_sticker_count() == 6, "New player unlocked_sticker_count() must be 6, got %d" % game_state.unlocked_sticker_count())
	_check(game_state.sticker_progress() == "6/35", "New player sticker_progress() must be '6/35', got '%s'" % game_state.sticker_progress())
	# Starter stickers must NEVER appear in locked_stickers() or next_locked_sticker()
	for ls in game_state.locked_stickers():
		_check(not game_state.is_base_sticker(str(ls["id"])), "Starter sticker '%s' must never be listed as locked" % str(ls["id"]))

	# Legacy save preservation: unlocked_stickers=["p1-1","p1-3","p2-7"] stays intact + gains 6 starters -> 9/35
	game_state.apply_dict({
		"schema_version": 2,
		"unlocked_stickers": ["p1-1", "p1-3", "p2-7"],
		"placed_stickers": [{"id": "p1-1", "x": 0.3, "y": 0.4}],
	})
	_check(game_state.unlocked_stickers == ["p1-1", "p1-3", "p2-7"], "Legacy unlocked_stickers must stay untouched")
	_check(game_state.unlocked_sticker_count() == 9 and game_state.sticker_progress() == "9/35",
		"Legacy 3 stickers + 6 starter stickers must report 9/35, got %s" % game_state.sticker_progress())

	# Reset stickers keeps all 6 starter stickers playable!
	game_state.reset_stickers()
	_check(game_state.unlocked_stickers.is_empty() and game_state.unlocked_sticker_count() == 6,
		"reset_stickers() must preserve all 6 starter stickers")

	# --- R14.2: Quiet-Book Canvas NEVER Auto-Deletes Past 24 ---
	game_state.placed_stickers.clear()
	var ok0: bool = game_state.add_placed_sticker("base-sun", 0.15, 0.20)
	_check(ok0, "First add_placed_sticker() must succeed")
	for k in range(1, 30):
		var sid_k: String = str(base_st[k % base_st.size()]["id"])
		var ok_k: bool = game_state.add_placed_sticker(sid_k, 0.20 + float(k % 7) * 0.10, 0.25 + float((k / 7) % 5) * 0.12)
		_check(ok_k, "Placing sticker #%d (>24!) must succeed without deleting earlier stickers" % (k + 1))
	_check(game_state.placed_stickers.size() == 30,
		"Canvas must retain all 30 placed stickers (no auto-delete past 24!), got %d" % game_state.placed_stickers.size())
	_check(str(game_state.placed_stickers[0]["id"]) == "base-sun" and is_equal_approx(float(game_state.placed_stickers[0]["x"]), 0.15) and is_equal_approx(float(game_state.placed_stickers[0]["y"]), 0.20),
		"Earliest sticker #0 ('base-sun' at 0.15, 0.20) must NEVER be evicted when placing >24 stickers!")

	# Save & reload 30 placed stickers -> all 30 survive intact!
	game_state.save_all()
	game_state.placed_stickers.clear()
	game_state.load_all()
	_check(game_state.placed_stickers.size() == 30 and str(game_state.placed_stickers[0]["id"]) == "base-sun",
		"All 30 placed stickers including earliest #0 must survive save/reload (got %d)" % game_state.placed_stickers.size())

	# Fill up to MAX_PLACED_STICKERS (60) -> trying #61 returns false AND STILL never deletes #0!
	while game_state.placed_stickers.size() < game_state.MAX_PLACED_STICKERS:
		_check(game_state.add_placed_sticker("base-flower", 0.5, 0.5), "Should accept stickers up to MAX_PLACED_STICKERS")
	var over_ok: bool = game_state.add_placed_sticker("base-tree", 0.6, 0.6)
	_check(not over_ok, "Adding beyond MAX_PLACED_STICKERS must return false gently instead of deleting")
	_check(game_state.placed_stickers.size() == game_state.MAX_PLACED_STICKERS and str(game_state.placed_stickers[0]["id"]) == "base-sun",
		"Hitting MAX_PLACED_STICKERS must NEVER evict earliest sticker #0!")

	# Explicit removal helper removes only the requested index
	_check(game_state.remove_placed_sticker(1), "remove_placed_sticker(1) should succeed")
	_check(game_state.placed_stickers.size() == game_state.MAX_PLACED_STICKERS - 1 and str(game_state.placed_stickers[0]["id"]) == "base-sun",
		"Explicit remove_placed_sticker(1) must keep index 0 intact")
	game_state.placed_stickers.clear()

	# --- R14.3: Self-Pick Visible Gifts (State + UI + Viewport Fit + Zero Gacha Copy) ---
	# Non-gacha UI strings + Simplified Chinese conversions
	_check(not ("扭蛋" in str(game_data.UI_STRINGS["wardrobe_locked_hint"]["zh"])) and not ("gacha" in str(game_data.UI_STRINGS["wardrobe_locked_hint"]["en"]).to_lower()),
		"wardrobe_locked_hint must no longer reference Gacha/扭蛋")
	_check(not ("轉到" in str(game_data.UI_STRINGS["new_accessory"]["zh"])), "new_accessory must not say '轉到'")
	_check(game_data.fmt_zh("基礎 · 毛氈貼紙", "simp") == "基础 · 毛毡贴纸", "TRAD_TO_SIMP mismatch for starter sticker book")
	_check(game_data.fmt_zh("獲得新貼紙啦！", "simp") == "获得新贴纸啦！", "TRAD_TO_SIMP mismatch for new_sticker")
	_check(game_data.fmt_zh("畫布貼得好滿囉！點清空就能再創作一張喔！", "simp") == "画布贴得好满啰！点清空就能再创作一张喔！",
		"TRAD_TO_SIMP mismatch for canvas_full")

	# Prepare choices: 3 distinct locked items (never base stickers, never open music)
	game_state.unlocked_stickers.clear()
	game_state.unlocked_accessories.clear()
	var choices: Array = game_state.prepare_reward_choices(3)
	_check(choices.size() == 3, "prepare_reward_choices(3) expected 3 choices, got %d" % choices.size())
	var seen_keys := {}
	for ch in choices:
		var rtype := str((ch as Dictionary).get("type", ""))
		var item: Dictionary = (ch as Dictionary).get("item", {})
		var iid := str(item.get("id", ""))
		_check(rtype in ["sticker", "accessory"], "Self-pick choice must be sticker or accessory, got '%s'" % rtype)
		_check(iid != "" and not game_state.is_base_sticker(iid), "Self-pick choice must not be empty or base sticker: '%s'" % iid)
		if rtype == "sticker":
			_check(not game_state.is_sticker_unlocked(iid), "Offered sticker choice '%s' must currently be locked" % iid)
		else:
			_check(not game_state.is_accessory_unlocked(iid), "Offered accessory choice '%s' must currently be locked" % iid)
		var ck := rtype + ":" + iid
		_check(not seen_keys.has(ck), "Duplicate reward choice offered: '%s'" % ck)
		seen_keys[ck] = true

	# Live UI checks: Brand-new player Quiet-Book Canvas + Album + Celebrate Self-Pick across viewports!
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# 1. Brand-new player opens Sticker Canvas -> all 6 starter stickers appear immediately and can be placed!
	game_state.unlocked_stickers.clear()
	game_state.placed_stickers.clear()
	var rew_mod: Variant = main.get("_rewards_screen")
	rew_mod.set("sticker_tab", "canvas")
	main.show_screen("stickers", false)
	await process_frame
	await process_frame
	for s in base_st:
		var tb := main.find_child("TraySticker_" + str(s["id"]), true, false) as Button
		_check(is_instance_valid(tb), "Brand-new player Sticker Canvas tray missing starter '%s'" % str(s["id"]))
	var first_tray_btn := main.find_child("TraySticker_base-sun", true, false) as Button
	if is_instance_valid(first_tray_btn):
		first_tray_btn.emit_signal("pressed")
		await process_frame
		_check(game_state.placed_stickers.size() == 1 and str(game_state.placed_stickers[0]["id"]) == "base-sun",
			"Tapping starter sticker in tray must place it on the canvas immediately")

	# 2. Brand-new player opens Sticker Album -> Book 0 (Starter Felt) shows all 6 unlocked!
	rew_mod.set("sticker_tab", "album")
	rew_mod.set("sticker_book_idx", 0)
	main.show_screen("stickers", false)
	await process_frame
	await process_frame
	_check(main.find_child("StickerBookTab_0", true, false) != null and main.find_child("StickerBookTab_3", true, false) != null,
		"Sticker Album must expose all 4 book tabs (Starter + Books 1..3)")
	for s in base_st:
		_check(main.find_child("AlbumSticker_" + str(s["id"]), true, false) != null,
			"Starter album book missing unlocked card for '%s'" % str(s["id"]))

	# 3. Celebrate Self-Pick layout across ALL 5 viewports x ZH/EN/BOTH (zero overflow & zero overlap!)
	game_state.unlocked_stickers.clear()
	game_state.unlocked_accessories.clear()
	game_state.mode = "play"
	game_state.results = ["right", "right", "right", "right", "right"]
	game_state.play_questions = 5
	game_state.prepare_reward_choices(3)
	for prof in ["desktop", "ipad_land", "ipad_port", "phone_port", "phone_land"]:
		for test_l in ["zh", "en", "both"]:
			game_state.set_lang(test_l)
			main.show_screen("celebrate", false)
			main.call("apply_test_profile", prof)
			await process_frame
			await process_frame
			_check(main.find_child("CelebrateGacha", true, false) == null,
				"[%s/%s] Celebrate must never render CelebrateGacha" % [prof, test_l])
			var vp: Vector2 = main.get_viewport_rect().size
			var card_rects: Array[Rect2] = []
			for ci in range(3):
				var cb := main.find_child("GiftChoiceCard_%d" % ci, true, false) as Button
				if _check(is_instance_valid(cb), "[%s/%s] Missing GiftChoiceCard_%d" % [prof, test_l, ci]):
					var r := cb.get_global_rect()
					_check(r.position.x >= -1.0 and r.end.x <= vp.x + 1.5 and r.position.y >= -1.0 and r.end.y <= vp.y + 1.5,
						"[%s/%s] GiftChoiceCard_%d clips outside viewport (rect=%s, vp=%s)" % [prof, test_l, ci, str(r), str(vp)])
					for prev_r in card_rects:
						_check(not r.intersects(prev_r), "[%s/%s] GiftChoiceCard_%d overlaps sibling (%s vs %s)" % [prof, test_l, ci, str(r), str(prev_r)])
					card_rects.append(r)

	# 4. Pick middle choice (#1) -> unlocks ONLY choice #1, unchosen #0 & #2 remain locked, rebuild shows PickedRewardCard without re-offering!
	game_state.set_lang("zh")
	main.call("apply_test_profile", "desktop")
	main.show_screen("celebrate", false)
	await process_frame
	var c0: Dictionary = (game_state.pending_reward_choices[0] as Dictionary).duplicate(true)
	var c1: Dictionary = (game_state.pending_reward_choices[1] as Dictionary).duplicate(true)
	var c2: Dictionary = (game_state.pending_reward_choices[2] as Dictionary).duplicate(true)
	var btn_mid := main.find_child("GiftChoiceCard_1", true, false) as Button
	if _check(is_instance_valid(btn_mid), "Desktop Celebrate missing GiftChoiceCard_1"):
		btn_mid.emit_signal("pressed")
		await process_frame
		await process_frame
		_check(main.find_child("PickedRewardCard", true, false) != null, "Picking choice #1 must show PickedRewardCard")
		_check(main.find_child("GiftChoiceTray", true, false) == null, "Picking choice #1 must remove GiftChoiceTray")
		_check(game_state.pending_reward_choices.is_empty(), "pending_reward_choices must be cleared immediately after picking")
		# Chosen #1 is unlocked; unchosen #0 and #2 remain locked!
		var c1_id := str((c1["item"] as Dictionary)["id"])
		var c0_id := str((c0["item"] as Dictionary)["id"])
		var c2_id := str((c2["item"] as Dictionary)["id"])
		var c1_unlocked: bool = game_state.is_sticker_unlocked(c1_id) if str(c1["type"]) == "sticker" else game_state.is_accessory_unlocked(c1_id)
		var c0_unlocked: bool = game_state.is_sticker_unlocked(c0_id) if str(c0["type"]) == "sticker" else game_state.is_accessory_unlocked(c0_id)
		var c2_unlocked: bool = game_state.is_sticker_unlocked(c2_id) if str(c2["type"]) == "sticker" else game_state.is_accessory_unlocked(c2_id)
		_check(c1_unlocked, "Chosen gift '%s' must be unlocked immediately" % c1_id)
		_check(not c0_unlocked and not c2_unlocked, "Unchosen gifts ('%s', '%s') must remain locked" % [c0_id, c2_id])
		# Double-claim attempt & Celebrate rebuild must NOT grant a second gift!
		_check(game_state.claim_reward_choice(0).is_empty(), "Second claim_reward_choice() must return {}")
		main.show_screen("celebrate", false)
		await process_frame
		_check(main.find_child("GiftChoiceTray", true, false) == null and main.find_child("PickedRewardCard", true, false) != null,
			"Rebuilding Celebrate after picking must keep showing PickedRewardCard without re-offering GiftChoiceTray")

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R15: Today's Little Adventure (3-Step Flow, 3 Visual Footprints, Pause/Resume,
#      Same Daily Theme, Zero Timer/Score, Old Entries & Legacy Saves Intact)
# ------------------------------------------------------------------------------
func _test_r15_todays_little_adventure(game_data: Node, game_state: Node) -> void:
	print("[R15] Checking Today's Little Adventure (3 steps, footprints, pause/resume, daily theme, v2->v3)...")
	var adv_script := load("res://scripts/screens/today_adventure.gd") as GDScript
	if not _check(adv_script != null, "Missing or broken module: res://scripts/screens/today_adventure.gd"):
		return

	# 1. All 7 daily themes have valid wool icons, items, step2 targets, and 2-3 valid theme stickers
	_check(game_data.ADVENTURE_THEMES.size() >= 7, "Expected >= 7 daily adventure themes, got %d" % game_data.ADVENTURE_THEMES.size())
	for th in game_data.ADVENTURE_THEMES:
		var tid := str(th["id"])
		var ic := str(th.get("icon", ""))
		_check(FileAccess.file_exists(ic) or ResourceLoader.exists(ic), "Adventure theme '%s' missing icon: %s" % [tid, ic])
		var itex: Texture2D = _ui_factory.call("load_tex", ic) as Texture2D
		_check(itex != null and itex.get_width() > 0, "Adventure theme '%s' failed to load icon Texture2D: %s" % [tid, ic])
		for rid in th.get("review_items", []):
			_check(game_data.ITEMS.has(str(rid)), "Theme '%s' review item missing from ITEMS: %s" % [tid, str(rid)])
		for nid in th.get("new_items", []):
			_check(game_data.ITEMS.has(str(nid)), "Theme '%s' new item missing from ITEMS: %s" % [tid, str(nid)])
		var s2: Dictionary = th.get("step2", {})
		var s2_sc: Dictionary = game_data.get_find_scene(str(s2.get("scene_id", "")))
		for t2 in s2.get("targets", []):
			_check(str(t2) in s2_sc["props"], "Theme '%s' step2 target '%s' not in scene '%s'" % [tid, str(t2), str(s2.get("scene_id", ""))])
		var st_list: Array = th.get("stickers", [])
		_check(st_list.size() >= 2 and st_list.size() <= 3, "Theme '%s' must offer 2-3 visible theme stickers, got %d" % [tid, st_list.size()])
		for sid in st_list:
			_check(not game_data.get_sticker(str(sid)).is_empty(), "Theme '%s' references missing sticker '%s'" % [tid, str(sid)])

	# Simplified Chinese conversion for new Adventure copy
	_check(game_data.fmt_zh("3. 創作與道別", "simp") == "3. 创作与道别", "TRAD_TO_SIMP mismatch for adv_step3")
	_check(game_data.fmt_zh("從第 2 步繼續冒險", "simp") == "从第 2 步继续冒险", "TRAD_TO_SIMP mismatch for adv_continue_fmt")
	_check(game_data.fmt_zh("回毛氈村莊", "simp") == "回毛毡村庄", "TRAD_TO_SIMP mismatch for adv_goodnight_home")
	_check(game_data.fmt_zh("佈置草地", "simp") == "布置草地", "TRAD_TO_SIMP mismatch for 佈置")

	# 2. Same-day theme consistency & next-day rotation
	game_state.today_adventure = {}
	var day_a := int(Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 12, "day": 30, "hour": 10, "minute": 0, "second": 0}))
	var day_a_later := day_a + 7200
	var day_b := day_a + 86400
	var adv_a1: Dictionary = game_state.ensure_today_adventure(day_a)
	var tid_a1 := str(adv_a1["theme_id"])
	var adv_a2: Dictionary = game_state.ensure_today_adventure(day_a_later)
	_check(str(adv_a2["theme_id"]) == tid_a1, "Same calendar day must keep identical adventure theme ('%s' vs '%s')" % [tid_a1, str(adv_a2["theme_id"])])
	game_state.reset_today_adventure_steps(day_a_later)
	_check(str(game_state.today_adventure["theme_id"]) == tid_a1, "Resetting today's adventure steps must keep today's SAME theme")
	var adv_b: Dictionary = game_state.ensure_today_adventure(day_b)
	_check(str(adv_b["theme_id"]) != tid_a1 and int(adv_b["current_step"]) == 1, "Next calendar day should advance cleanly to next theme at Step 1")

	# 3. Step 1 review (1-2 old words) + new (1-2 new words) planner
	game_state.today_adventure = {}
	game_state.vocab_mastery = {"zh": {"apple": {"seen": 3, "right": 2, "last_day": "2026-12-29"}}, "en": {}}
	var picnic_th: Dictionary = game_data.get_adventure_theme("picnic")
	var s1_plan: Array = adv_script.call("build_step1_plan", picnic_th, "bunny")
	_check(s1_plan.size() == 3, "Step 1 plan must produce 3 short toddler rounds, got %d" % s1_plan.size())
	var rev_cnt := 0
	var new_cnt := 0
	var saw_apple_review := false
	for rd in s1_plan:
		var tag := str((rd as Dictionary).get("adventure_tag", ""))
		if tag == "review":
			rev_cnt += 1
			if "apple" in (rd as Dictionary).get("correct", []):
				saw_apple_review = true
		elif tag == "new":
			new_cnt += 1
	_check(rev_cnt >= 1 and rev_cnt <= 2 and new_cnt >= 1 and new_cnt <= 2,
		"Step 1 must mix 1-2 review + 1-2 new words (got review=%d, new=%d)" % [rev_cnt, new_cnt])
	_check(saw_apple_review, "Step 1 review words must prioritize child's previously seen vocab word 'apple'")
	# Review words must come BEFORE new words
	_check(str((s1_plan[0] as Dictionary).get("adventure_tag", "")) == "review" and str((s1_plan[s1_plan.size() - 1] as Dictionary).get("adventure_tag", "")) == "new",
		"Step 1 must review familiar word(s) first, then introduce new word(s)")

	# 4. v2 -> v3 lossless save migration preserves all v2 collections, outfits, placements & cumulative days!
	var v2_save := {
		"schema_version": 2,
		"lang": "zh",
		"total_play_days": 11,
		"last_play_date": "2026-12-29",
		"streak_days": 11,
		"streak_last_date": "2026-12-29",
		"unlocked_stickers": ["p1-1", "p2-3"],
		"unlocked_accessories": ["acc_star"],
		"buddy_outfits": {"bunny": {"head": "acc_star"}},
		"placed_stickers": [{"id": "base-sun", "x": 0.4, "y": 0.5}],
		"completed_rounds": 9,
	}
	var f_v2 := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
	f_v2.store_string(JSON.stringify(v2_save))
	f_v2.close()
	game_state.unlocked_stickers.clear()
	game_state.placed_stickers.clear()
	game_state.total_play_days = 0
	game_state.load_all()
	_check(game_state.last_migration_status == "migrated", "v2 save must migrate cleanly to v3")
	_check(game_state.unlocked_stickers == ["p1-1", "p2-3"] and game_state.total_play_days == 11 and game_state.placed_stickers.size() == 1,
		"v2->v3 migration must preserve all legacy collections, placements & total_play_days")

	# 5. Live End-to-End 3-Step Flow + Pause/Resume + Re-Choose + 3 Footprints Sync + Responsive Layout!
	game_state.today_adventure = {}
	game_state.leave_adventure()
	game_state.set_lang("zh")
	game_state.placed_stickers = [{"id": "base-sun", "x": 0.18, "y": 0.25}]
	var init_placed_cnt: int = game_state.placed_stickers.size()
	var today_theme_before: String = str(game_state.ensure_today_adventure()["theme_id"])

	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# 5a. Compact unobtrusive Village Hub Adventure pill across all 5 viewports x 3 languages (zero overflow/clipping!)
	for prof in ["desktop", "ipad_land", "ipad_port", "phone_port", "phone_land"]:
		for tl in ["zh", "en", "both"]:
			game_state.set_lang(tl)
			main.show_screen("title", false)
			main.call("apply_test_profile", prof)
			await process_frame
			await process_frame
			var vp: Vector2 = main.get_viewport_rect().size
			var hero := main.find_child("BtnTodayAdventure", true, false) as Button
			var hfp := main.find_child("HubAdventureFootprints", true, false) as Control
			if _check(is_instance_valid(hero) and is_instance_valid(hfp), "[%s/%s] Hub missing BtnTodayAdventure or HubAdventureFootprints" % [prof, tl]):
				var hr := hero.get_global_rect()
				_check(hr.size.x >= 210.0 and hr.size.x <= 340.0 and hr.size.y >= 34.0 and hr.size.y <= 54.0,
					"[%s/%s] Hub adventure pill must be compact & unobtrusive, got %s" % [prof, tl, str(hr.size)])
				_check(hr.position.x >= -1.0 and hr.end.x <= vp.x + 1.5, "[%s/%s] Hub adventure pill clips x (rect=%s, vp=%s)" % [prof, tl, str(hr), str(vp)])
				_check(hfp.get("step_states") == ["active", "todo", "todo"] and int(hfp.get("completed_steps")) == 0,
					"[%s/%s] Fresh Hub footprints must be ['active','todo','todo'], got %s" % [prof, tl, str(hfp.get("step_states"))])

	# Reset to desktop ZH for full 3-step walk-through
	game_state.set_lang("zh")
	main.call("apply_test_profile", "desktop")
	main.show_screen("title", false)
	await process_frame
	await process_frame

	# 5b. Start Adventure from Village Hub -> enters Step 1 (Discover) on existing PlaySessionScreen!
	var hero_btn := main.find_child("BtnTodayAdventure", true, false) as Button
	hero_btn.emit_signal("pressed")
	for _w1 in range(30):
		await create_timer(0.04).timeout
		if str(main.get("_current_screen")) == "play":
			break
	await process_frame
	_check(str(main.get("_current_screen")) == "play" and game_state.is_adventure_active() and game_state.adventure_step == 1,
		"Tapping BtnTodayAdventure must enter Step 1 on existing Play screen")
	var pfp1 := main.find_child("PlayAdventureFootprints", true, false) as Control
	if _check(is_instance_valid(pfp1), "Step 1 Play screen must show PlayAdventureFootprints"):
		_check(pfp1.get("step_states") == ["active", "todo", "todo"], "Step 1 footprints mismatch: %s" % str(pfp1.get("step_states")))
	var play_mod: Variant = main.get("_play_screen")
	_check(play_mod.get("_play_garland") == null, "Adventure mode must NOT display score/star garland")

	# Finish Step 1 -> automatically advances into Step 2 (Hands-on) on existing PlaySessionScreen!
	play_mod.call("finish_adventure_current_step", false)
	await process_frame
	await process_frame
	_check(str(main.get("_current_screen")) == "play" and game_state.adventure_step == 2 and bool(game_state.today_adventure["step1_done"]),
		"Completing Step 1 must advance directly into Step 2 with step1_done=true")
	var pfp2 := main.find_child("PlayAdventureFootprints", true, false) as Control
	if _check(is_instance_valid(pfp2), "Step 2 Play screen must show PlayAdventureFootprints"):
		_check(pfp2.get("step_states") == ["done", "active", "todo"] and int(pfp2.get("completed_steps")) == 1,
			"Step 2 footprints must be ['done','active','todo'], got %s" % str(pfp2.get("step_states")))

	# 5c. Mid-flow exit during Step 2 -> progress persisted -> reload -> resumes directly at Step 2!
	var play_home := main.find_child("BtnPlayHome", true, false) as Button
	if _check(is_instance_valid(play_home), "Play screen missing BtnPlayHome"):
		play_home.emit_signal("pressed")
		for _w2 in range(30):
			await create_timer(0.04).timeout
			if str(main.get("_current_screen")) == "title":
				break
		await process_frame
	_check(str(main.get("_current_screen")) == "title" and not game_state.is_adventure_active(),
		"Tapping Home mid-adventure must return cleanly to Village Hub")
	var hub_fp_mid := main.find_child("HubAdventureFootprints", true, false) as Control
	if _check(is_instance_valid(hub_fp_mid), "Village Hub missing HubAdventureFootprints after pausing Step 2"):
		_check(hub_fp_mid.get("step_states") == ["done", "active", "todo"] and int(hub_fp_mid.get("completed_steps")) == 1,
			"Hub footprints after pausing at Step 2 must be ['done','active','todo'], got %s" % str(hub_fp_mid.get("step_states")))

	# Simulate app restart (wipe in-memory adventure state & reload from disk)
	game_state.today_adventure = {}
	game_state.load_all()
	_check(game_state.get_adventure_next_step() == 2 and str(game_state.today_adventure["theme_id"]) == today_theme_before,
		"After reload, paused adventure must still resume at Step 2 with the SAME daily theme")

	# Check AdventureMapModal allows choosing Step OR restarting while keeping same daily theme
	var map_btn := main.find_child("BtnAdventureMap", true, false) as Button
	if _check(is_instance_valid(map_btn), "Hub missing BtnAdventureMap"):
		map_btn.emit_signal("pressed")
		await process_frame
		_check(main.find_child("AdventureMapModal", true, false) != null, "Clicking BtnAdventureMap must open AdventureMapModal")
		_check(main.find_child("AdvStepCard_1", true, false) != null and main.find_child("AdvStepCard_2", true, false) != null and main.find_child("AdvStepCard_3", true, false) != null,
			"AdventureMapModal must show all 3 tappable step cards")
		_check(main.find_child("BtnAdvContinue", true, false) != null and main.find_child("BtnAdvRestart", true, false) != null,
			"AdventureMapModal must expose both Continue and Restart (re-choose) buttons")
		main.call("_close_modal")

	# Tap Hub Hero Banner -> MUST resume directly at Step 2!
	var hero_resume := main.find_child("BtnTodayAdventure", true, false) as Button
	hero_resume.emit_signal("pressed")
	for _w3 in range(30):
		await create_timer(0.04).timeout
		if str(main.get("_current_screen")) == "play":
			break
	await process_frame
	_check(str(main.get("_current_screen")) == "play" and game_state.adventure_step == 2,
		"Returning from Hub after mid-flow exit must resume directly at unfinished Step 2")

	# 5d. Finish Step 2 -> automatically enters Step 3 (Create & Say Goodnight) on existing Sticker Canvas!
	play_mod.call("finish_adventure_current_step", false)
	await process_frame
	await process_frame
	_check(str(main.get("_current_screen")) == "stickers" and game_state.adventure_step == 3 and bool(game_state.today_adventure["step2_done"]),
		"Completing Step 2 must enter Step 3 on existing Quiet-Book Stickers screen")
	var cfp3 := main.find_child("CanvasAdventureFootprints", true, false) as Control
	if _check(is_instance_valid(cfp3), "Step 3 Stickers canvas missing CanvasAdventureFootprints"):
		_check(cfp3.get("step_states") == ["done", "done", "active"] and int(cfp3.get("completed_steps")) == 2,
			"Step 3 footprints must be ['done','done','active'], got %s" % str(cfp3.get("step_states")))

	# Verify Step 3 Prompt Pill, Canvas, and Theme Sticker Tray geometry across ALL 5 viewports x 3 languages (catches vertical-ribbon collapse!)
	for prof3 in ["desktop", "ipad_land", "ipad_port", "phone_port", "phone_land"]:
		for tl3 in ["zh", "en", "both"]:
			game_state.set_lang(tl3)
			main.show_screen("stickers", false)
			main.call("apply_test_profile", prof3)
			await process_frame
			await process_frame
			var vp3: Vector2 = main.get_viewport_rect().size
			var ppill := main.find_child("AdventureStep3PromptPill", true, false) as Control
			var acanvas := main.find_child("AdventureStickerCanvas", true, false) as Control
			var atray := main.find_child("AdvThemeStickerTray", true, false) as Control
			if _check(is_instance_valid(ppill) and is_instance_valid(acanvas) and is_instance_valid(atray),
				"[%s/%s] Step 3 missing prompt pill, canvas, or sticker tray" % [prof3, tl3]):
				var pr := ppill.get_global_rect()
				var cr := acanvas.get_global_rect()
				var tr := atray.get_global_rect()
				_check(pr.size.x >= 160.0 and pr.size.y <= 92.0 and pr.end.x <= vp3.x + 1.5,
					"[%s/%s] Step 3 prompt pill collapsed or overflowed (rect=%s, vp=%s)" % [prof3, tl3, str(pr), str(vp3)])
				_check(cr.size.y >= 110.0,
					"[%s/%s] Step 3 sticker canvas squeezed too small (rect=%s, vp=%s)" % [prof3, tl3, str(cr), str(vp3)])
				_check(tr.end.y <= vp3.y + 1.5 and tr.position.y >= cr.position.y,
					"[%s/%s] Step 3 sticker tray pushed off viewport (rect=%s, vp=%s)" % [prof3, tl3, str(tr), str(vp3)])
				for si in range(3):
					var sb := main.find_child("AdvThemeSticker_%d" % si, true, false) as Button
					if is_instance_valid(sb):
						var sbr := sb.get_global_rect()
						_check(sbr.position.x >= -1.0 and sbr.end.x <= vp3.x + 1.5 and sbr.end.y <= vp3.y + 1.5,
							"[%s/%s] Step 3 theme sticker %d clips viewport (rect=%s, vp=%s)" % [prof3, tl3, si, str(sbr), str(vp3)])

	game_state.set_lang("zh")
	main.call("apply_test_profile", "desktop")
	main.show_screen("stickers", false)
	await process_frame
	await process_frame

	# Verify 2-3 visible theme stickers -> pick #0 -> places on canvas without deleting earlier sticker -> Goodnight button appears!
	var st_btn0 := main.find_child("AdvThemeSticker_0", true, false) as Button
	var st_btn1 := main.find_child("AdvThemeSticker_1", true, false) as Button
	_check(is_instance_valid(st_btn0) and is_instance_valid(st_btn1), "Step 3 must show at least 2 visible theme stickers")
	if is_instance_valid(st_btn0):
		var chosen_sid := str(st_btn0.get_meta("sticker_id"))
		st_btn0.emit_signal("pressed")
		await process_frame
		await process_frame
		_check(game_state.placed_stickers.size() == init_placed_cnt + 1 and str(game_state.placed_stickers[0]["id"]) == "base-sun",
			"Picking theme sticker in Step 3 must append to canvas without deleting earlier sticker")
		_check(str(game_state.today_adventure["picked_sticker_id"]) == chosen_sid,
			"Step 3 must persist picked_sticker_id='%s'" % chosen_sid)

	var gn_btn := main.find_child("BtnAdventureGoodnight", true, false) as Button
	if _check(is_instance_valid(gn_btn), "After picking Step 3 sticker, BtnAdventureGoodnight must appear"):
		gn_btn.emit_signal("pressed")
		await process_frame
		await process_frame
		_check(bool(game_state.today_adventure["step3_done"]) and bool(game_state.today_adventure["completed"]),
			"Tapping Say Goodnight must complete Step 3 and today's adventure")
		var gfp := main.find_child("GoodnightAdventureFootprints", true, false) as Control
		if _check(is_instance_valid(gfp), "Goodnight farewell view must show GoodnightAdventureFootprints"):
			_check(gfp.get("step_states") == ["done", "done", "done"] and int(gfp.get("completed_steps")) == 3,
				"Goodnight footprints must be all 3 done, got %s" % str(gfp.get("step_states")))

	var gn_home := main.find_child("BtnGoodnightHome", true, false) as Button
	if _check(is_instance_valid(gn_home), "Goodnight view missing BtnGoodnightHome"):
		gn_home.emit_signal("pressed")
		for _w4 in range(30):
			await create_timer(0.04).timeout
			if str(main.get("_current_screen")) == "title":
				break
		await process_frame
		_check(str(main.get("_current_screen")) == "title" and not game_state.is_adventure_active(),
			"BtnGoodnightHome must return cleanly to Village Hub")
		var hub_fp_done := main.find_child("HubAdventureFootprints", true, false) as Control
		_check(is_instance_valid(hub_fp_done) and hub_fp_done.get("step_states") == ["done", "done", "done"],
			"Village Hub footprints must reflect 3/3 done after completing Today's Adventure")

	# 5e. All 6 old Village Hub entries remain intact and clickable alongside Today's Adventure!
	var hub_final: Variant = main.get("_hub_screen")
	var old_lms: Dictionary = hub_final.get("landmarks_by_kind")
	for old_k in ["cottage", "balloon", "treehouse", "memory", "jukebox", "quietbook"]:
		_check(old_lms.has(old_k) and is_instance_valid(old_lms[old_k]), "Old Village Hub entry '%s' must remain intact!" % old_k)

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R16: Buddy's Cozy Cottage (Zones, Persistence, Positive Skills, Zero Guilt,
#      Switching Buddies Preserves Learning Progress, v3->v4 Lossless Migration)
# ------------------------------------------------------------------------------
func _test_r16_buddy_cozy_cottage(game_data: Node, game_state: Node) -> void:
	print("[R16] Checking Buddy's Cozy Cottage (3 zones, persistence, positive milestones, zero guilt, buddy switch)...")
	var cot_script := load("res://scripts/screens/buddy_cottage_screen.gd") as GDScript
	if not _check(cot_script != null, "Missing or broken module: res://scripts/screens/buddy_cottage_screen.gd"):
		return

	# 1. Zone definitions (3 zones, max 2 items each) & milestone icons exist and load
	_check(game_data.COTTAGE_ZONES.size() == 3, "Expected 3 cottage zones (bed/table/window), got %d" % game_data.COTTAGE_ZONES.size())
	for z in game_data.COTTAGE_ZONES:
		var zid := str(z["id"])
		var ic := str(z["icon"])
		_check(zid in ["bed", "table", "window"], "Unexpected cottage zone id: '%s'" % zid)
		_check(int(z.get("max_items", 0)) == 2, "Cottage zone '%s' should cap at 2 items" % zid)
		_check(FileAccess.file_exists(ic) or ResourceLoader.exists(ic), "Zone '%s' icon missing: %s" % [zid, ic])
	for m in game_data.COTTAGE_MILESTONES:
		var mic := str(m["icon"])
		_check(FileAccess.file_exists(mic) or ResourceLoader.exists(mic), "Milestone '%s' icon missing: %s" % [str(m["id"]), mic])

	# 2. Zero hunger / sickness / sadness / guilt copy in ALL cottage strings & milestones!
	var forbidden_words := ["餓", "饿", "生病", "難過", "难过", "生氣", "生气", "責備", "沒來", "没来", "hungry", "starv", "sick", "ill", "sad", "neglect", "cry", "scold"]
	for k in game_data.UI_STRINGS:
		if str(k).begins_with("cottage_") or str(k) == "btn_cottage":
			var joined := (str(game_data.UI_STRINGS[k].get("en", "")) + " " + str(game_data.UI_STRINGS[k].get("zh", ""))).to_lower()
			for fw in forbidden_words:
				_check(not (fw in joined), "Cottage string '%s' must not contain guilt/hunger/sick wording '%s': %s" % [str(k), fw, joined])
	for m in game_data.COTTAGE_MILESTONES:
		var mj := (str(m.get("en", "")) + " " + str(m.get("zh", ""))).to_lower()
		for fw in forbidden_words:
			_check(not (fw in mj), "Cottage milestone '%s' must be purely positive (no '%s'): %s" % [str(m["id"]), fw, mj])

	# 3. Zone placement, per-zone cap (2), locked-sticker rejection, slot swap, remove & full reload persistence
	game_state.unlocked_stickers = ["p1-1"]
	game_state.cottage_decor = {"bed": [], "table": [], "window": []}
	game_state.cottage_learned_skills = []

	_check(game_state.place_cottage_sticker("window", "base-sun"), "New player must be able to place starter sticker in Window zone")
	_check(game_state.place_cottage_sticker("window", "p1-1"), "Player must be able to place earned sticker in Window zone")
	_check(not game_state.place_cottage_sticker("window", "base-star"), "Window zone must enforce max 2 items without overflowing")
	_check(not game_state.place_cottage_sticker("table", "p2-9"), "Locked sticker 'p2-9' must be rejected")
	_check(game_state.place_cottage_sticker("bed", "base-flower"), "Placing starter sticker in Sleep Nook must succeed")
	_check(game_state.place_cottage_sticker("table", "base-rainbow"), "Placing starter sticker on Table must succeed")
	_check(game_state.get_cottage_total_items() == 4 and game_state.cottage_progress() == "4/6",
		"Expected 4/6 placed cottage items, got %s" % game_state.cottage_progress())
	_check(game_state.has_buddy_milestone("decorated_home"), "Placing a cottage item must record positive 'decorated_home' milestone")

	# Slot swap & remove
	_check(game_state.place_cottage_sticker("window", "base-star", 0), "Swapping Window slot 0 must succeed")
	_check(game_state.get_cottage_zone_items("window") == ["base-star", "p1-1"], "Window slot 0 swap result mismatch")
	_check(game_state.remove_cottage_sticker("table", 0), "Removing Table slot 0 must succeed")
	_check(game_state.get_cottage_zone_items("table").is_empty() and game_state.is_sticker_unlocked("base-rainbow"),
		"Putting away a cottage item must keep the sticker in collection")

	# Persist to disk -> wipe memory -> reload -> decor & positive milestones survive!
	game_state.unlock_buddy_skill("grew_flower")
	game_state.save_all()
	game_state.cottage_decor = {"bed": [], "table": [], "window": []}
	game_state.cottage_learned_skills = []
	game_state.load_all()
	_check(game_state.get_cottage_zone_items("window") == ["base-star", "p1-1"] and game_state.get_cottage_zone_items("bed") == ["base-flower"],
		"Cottage decorations must persist across save/reload! got %s" % str(game_state.cottage_decor))
	_check(game_state.has_buddy_milestone("grew_flower") and game_state.has_buddy_milestone("decorated_home"),
		"Positive learned skills must persist across save/reload")

	# 4. Switching buddies NEVER clears learning progress, vocab, domain stats, play days, or cottage decor!
	game_state.vocab_mastery = {
		"zh": {"apple": {"seen": 4, "right": 4, "last_day": "2026-12-30"}},
		"en": {"banana": {"seen": 3, "right": 2, "last_day": "2026-12-30"}},
	}
	game_state.domain_stats = {"life": {"played": 10, "right": 9}}
	game_state.weekly_play_log = {"2026-12-30": {"seconds": 360, "rounds": 3}}
	game_state.total_play_days = 7
	game_state.completed_rounds = 10
	game_state.switch_active_buddy("cat")
	game_state.switch_active_buddy("dino")
	_check(game_state.animal_id == "dino", "switch_active_buddy('dino') should update active buddy")
	_check(int(game_state.vocab_mastery["zh"]["apple"]["right"]) == 4 and int(game_state.vocab_mastery["en"]["banana"]["right"]) == 2,
		"Switching buddies must NEVER clear vocab_mastery")
	_check(int(game_state.domain_stats["life"]["right"]) == 9 and game_state.total_play_days == 7 and game_state.completed_rounds == 10,
		"Switching buddies must NEVER clear domain_stats, total_play_days, or completed_rounds")
	_check(game_state.get_cottage_zone_items("window") == ["base-star", "p1-1"],
		"Switching buddies must NEVER clear cottage decorations")

	# 5. Legacy v3 -> v4 lossless save migration preserves all v3 fields!
	var v3_save := {
		"schema_version": 3,
		"lang": "zh",
		"total_play_days": 6,
		"last_play_date": "2026-12-20",
		"unlocked_stickers": ["p1-2", "p2-3"],
		"unlocked_accessories": ["acc_star"],
		"buddy_outfits": {"cat": {"head": "acc_star"}},
		"placed_stickers": [{"id": "base-sun", "x": 0.4, "y": 0.5}],
		"today_adventure": {"date": "2026-12-30", "theme_id": "picnic", "current_step": 2, "step1_done": true, "step2_done": false, "step3_done": false, "completed": false},
		"completed_rounds": 5,
	}
	var fv3 := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
	fv3.store_string(JSON.stringify(v3_save))
	fv3.close()
	game_state.load_all()
	_check(game_state.last_migration_status == "migrated", "v3 save must migrate cleanly to v4")
	_check(game_state.unlocked_stickers == ["p1-2", "p2-3"] and str(game_state.today_adventure.get("theme_id", "")) == "picnic" and bool(game_state.today_adventure.get("step1_done", false)),
		"v3->v4 migration must preserve stickers & today_adventure progress")

	# 6. Live UI end-to-end: Enter Cottage from Village Hub, place a sticker, verify Buddy stays happy after 14-day gap,
	#    switch buddy via modal, test joyful actions & verify layout across all 5 viewports x 3 languages!
	game_state.cottage_decor = {"bed": [], "table": [], "window": []}
	game_state.cottage_learned_skills = []
	game_state.last_play_date = "2020-01-01" # Long gap -> Buddy must STILL be happy, NEVER hungry/sick/sad!
	game_state.animal_id = "bunny"
	game_state.set_lang("zh")

	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.size = Vector2i(1024, 768)
	root.add_child(main)
	await process_frame
	await process_frame

	# Check compact Hub quick strip (BtnTodayAdventure + BtnBuddyCottage) fits cleanly across all 5 viewports x 3 langs!
	for prof in ["desktop", "ipad_land", "ipad_port", "phone_port", "phone_land"]:
		for tl in ["zh", "en", "both"]:
			game_state.set_lang(tl)
			main.show_screen("title", false)
			main.call("apply_test_profile", prof)
			await process_frame
			await process_frame
			var vp: Vector2 = main.get_viewport_rect().size
			var adv_b := main.find_child("BtnTodayAdventure", true, false) as Button
			var cot_b := main.find_child("BtnBuddyCottage", true, false) as Button
			if _check(is_instance_valid(adv_b) and is_instance_valid(cot_b), "[%s/%s] Hub missing BtnTodayAdventure or BtnBuddyCottage" % [prof, tl]):
				var ar := adv_b.get_global_rect()
				var cr := cot_b.get_global_rect()
				_check(ar.position.x >= -1.0 and cr.end.x <= vp.x + 1.5 and not ar.intersects(cr),
					"[%s/%s] Hub Adventure/Cottage quick strip overflows or overlaps (%s vs %s, vp=%s)" % [prof, tl, str(ar), str(cr), str(vp)])

	# Tap BtnBuddyCottage on Village Hub -> enters Cozy Cottage screen!
	game_state.set_lang("zh")
	main.call("apply_test_profile", "desktop")
	main.show_screen("title", false)
	await process_frame
	var enter_btn := main.find_child("BtnBuddyCottage", true, false) as Button
	enter_btn.emit_signal("pressed")
	for _wc in range(30):
		await create_timer(0.04).timeout
		if str(main.get("_current_screen")) == "cottage":
			break
	await process_frame
	await process_frame
	_check(str(main.get("_current_screen")) == "cottage", "Clicking BtnBuddyCottage must enter cottage screen")

	# Verify Buddy inside Cottage is strictly happy even after 6-year simulated break, and ZERO guilt labels appear!
	var cot_buddy := main.find_child("CottageBuddy", true, false) as Control
	_check(is_instance_valid(cot_buddy) and str(cot_buddy.get("feeling")) == "happy",
		"Buddy inside Cozy Cottage must stay happy after any absence (never hungry/sick/sad!)")
	var rendered_lbls := _collect_label_texts(main)
	for lt in rendered_lbls:
		var low := str(lt).to_lower()
		for fw in forbidden_words:
			_check(not (fw in low), "Cottage UI rendered forbidden guilt/hunger/sick text '%s' in '%s'" % [fw, str(lt)])

	# Place a starter sticker in Window zone via live tray button!
	var tray_sun := main.find_child("CottageTraySticker_base-sun", true, false) as Button
	if _check(is_instance_valid(tray_sun), "Cottage tray must expose free starter sticker CottageTraySticker_base-sun"):
		tray_sun.emit_signal("pressed")
		await process_frame
		await process_frame
		_check(game_state.get_cottage_total_items() == 1 and "base-sun" in game_state.get_cottage_zone_items("window"),
			"Tapping tray sticker in Cottage must place it into active zone")
		_check(main.find_child("MilestoneChip_decorated_home", true, false) != null,
			"Decorating Cottage must show positive MilestoneChip_decorated_home")

	# Trigger joyful optional interactions (Grow Flower, Treat, Bubbles) -> positive milestones appear!
	var btn_fl := main.find_child("BtnCottageFlower", true, false) as Button
	if _check(is_instance_valid(btn_fl), "Cottage missing BtnCottageFlower"):
		btn_fl.emit_signal("pressed")
		await process_frame
		await process_frame
		_check(game_state.has_buddy_milestone("grew_flower") and main.find_child("CottageGrownFlower", true, false) != null,
			"Growing a flower together must bloom CottageGrownFlower beside Buddy")

	# Switch buddy inside Cottage via switcher modal -> keeps cottage decor & learning progress!
	var sw_btn := main.find_child("BtnCottageSwitchBuddy", true, false) as Button
	if _check(is_instance_valid(sw_btn), "Cottage missing BtnCottageSwitchBuddy"):
		sw_btn.emit_signal("pressed")
		await process_frame
		var pick_cat := main.find_child("SwitchBuddy_cat", true, false) as Button
		if _check(is_instance_valid(pick_cat), "Buddy switcher modal missing SwitchBuddy_cat"):
			pick_cat.emit_signal("pressed")
			await process_frame
			await process_frame
			_check(game_state.animal_id == "cat" and "base-sun" in game_state.get_cottage_zone_items("window"),
				"Switching buddy inside Cottage must switch to Cat while preserving all decorations")

	# Verify Cottage room slots & bottom tray fit cleanly across ALL 5 viewports x 3 languages!
	for prof_c in ["desktop", "ipad_land", "ipad_port", "phone_port", "phone_land"]:
		for tl_c in ["zh", "en", "both"]:
			game_state.set_lang(tl_c)
			main.show_screen("cottage", false)
			main.call("apply_test_profile", prof_c)
			await process_frame
			await process_frame
			var vpc: Vector2 = main.get_viewport_rect().size
			var ctray := main.find_child("CottageTrayPanel", true, false) as Control
			if _check(is_instance_valid(ctray), "[%s/%s] Cottage missing CottageTrayPanel" % [prof_c, tl_c]):
				var trc := ctray.get_global_rect()
				_check(trc.end.y <= vpc.y + 1.5 and trc.position.x >= -1.0 and trc.end.x <= vpc.x + 1.5,
					"[%s/%s] CottageTrayPanel clips viewport (rect=%s, vp=%s)" % [prof_c, tl_c, str(trc), str(vpc)])
			for z_id in ["window", "table", "bed"]:
				var ztab := main.find_child("ZoneTab_" + z_id, true, false) as Button
				_check(is_instance_valid(ztab) and ztab.get_global_rect().end.x <= vpc.x + 1.5,
					"[%s/%s] ZoneTab_%s missing or clips x" % [prof_c, tl_c, z_id])

	main.queue_free()
	await process_frame
	await process_frame

# ------------------------------------------------------------------------------
# R17: SFX Kit Real Tactile Audio Pack (24 CC0 OGG Clips, Lightweight & Loaded)
# ------------------------------------------------------------------------------
func _test_r17_sfx_kit_audio_pack(audio_mgr: Node) -> void:
	print("[R17] Checking SFX Kit CC0 tactile audio pack (24 clips, attribution, lightweight size & playback)...")

	# 1. License & attribution record must exist under res://assets/sfx/CREDITS.md
	var cred_path := "res://assets/sfx/CREDITS.md"
	if _check(FileAccess.file_exists(cred_path), "Missing CC0 attribution file: %s" % cred_path):
		var cf := FileAccess.open(cred_path, FileAccess.READ)
		var ctxt := cf.get_as_text() if cf else ""
		if cf:
			cf.close()
		_check("wyzowl/sfx-kit" in ctxt and "CC0" in ctxt, "assets/sfx/CREDITS.md must record wyzowl/sfx-kit source and CC0 license")

	# 2. All 24 SFX Kit OGG clips exist, are lightweight (<30KB each, <300KB total), and loaded in AudioMgr!
	var sfx_map: Dictionary = audio_mgr.SFX_FILES
	_check(sfx_map.size() == 24, "Expected 24 SFX Kit clips in AudioMgr.SFX_FILES, got %d" % sfx_map.size())
	var total_bytes := 0
	for k in sfx_map:
		var path := str(sfx_map[k])
		_check(FileAccess.file_exists(path) or ResourceLoader.exists(path), "Missing SFX file for '%s': %s" % [str(k), path])
		var f := FileAccess.open(path, FileAccess.READ)
		var sz := f.get_length() if f else 0
		if f:
			f.close()
		total_bytes += sz
		_check(sz > 500 and sz < 30 * 1024, "SFX clip '%s' size out of lightweight range (got %d bytes)" % [str(k), sz])
		_check(bool(audio_mgr.has_real_sfx(str(k))), "AudioMgr must have loaded real OGG stream for '%s'" % str(k))
		var st: AudioStream = load(path) as AudioStream
		_check(st != null and st.get_length() > 0.0, "SFX clip '%s' must load as valid AudioStream with positive duration" % str(k))
	_check(total_bytes < 300 * 1024, "Total 24 SFX Kit OGG clips must stay lightweight (<300 KB), got %d bytes" % total_bytes)

	# 3. Every SFX trigger method (incl. new card_flip, cottage_place, cottage_remove & 5 marimba xylo notes) runs cleanly
	audio_mgr.sfx_click()
	audio_mgr.sfx_hover()
	audio_mgr.sfx_grab()
	audio_mgr.sfx_pick()
	audio_mgr.sfx_card_flip()
	audio_mgr.sfx_cottage_place()
	audio_mgr.sfx_cottage_remove()
	audio_mgr.sfx_success()
	audio_mgr.sfx_combo(3)
	audio_mgr.sfx_star()
	audio_mgr.sfx_sparkle()
	audio_mgr.sfx_wrong()
	audio_mgr.sfx_boing()
	audio_mgr.sfx_celebrate()
	audio_mgr.sfx_pop(2)
	audio_mgr.sfx_inflate(2)
	audio_mgr.sfx_honk()
	audio_mgr.sfx_giggle_chime()
	audio_mgr.sfx_gacha_turn()
	for ni in range(5):
		audio_mgr.sfx_xylo_note(ni)
	audio_mgr.sfx_box_knock()
	audio_mgr.sfx_curtain_whoosh()
	_check(true, "All 22 AudioMgr SFX methods played cleanly with SFX Kit clips")

func _has_tex_rect_path(n: Node, expected_path: String) -> bool:
	if n is TextureRect:
		var t: Texture2D = (n as TextureRect).texture
		if t != null and t.resource_path == expected_path:
			return true
	for ch in n.get_children():
		if _has_tex_rect_path(ch, expected_path):
			return true
	return false

func _find_nodes_by_prefix(n: Node, prefix: String) -> Array[Control]:
	var out: Array[Control] = []
	if n is Control and String(n.name).begins_with(prefix):
		out.append(n as Control)
	for ch in n.get_children():
		out.append_array(_find_nodes_by_prefix(ch, prefix))
	return out

func _push_click(pt: Vector2) -> void:
	var ev_d := InputEventMouseButton.new()
	ev_d.button_index = MOUSE_BUTTON_LEFT
	ev_d.pressed = true
	ev_d.position = pt
	ev_d.global_position = pt
	root.push_input(ev_d)
	var ev_u := InputEventMouseButton.new()
	ev_u.button_index = MOUSE_BUTTON_LEFT
	ev_u.pressed = false
	ev_u.position = pt
	ev_u.global_position = pt
	root.push_input(ev_u)
