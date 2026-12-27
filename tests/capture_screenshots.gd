extends SceneTree

# Runtime Visual & Screenshot Capture Suite for Chacha's Happy Buddy
# Captures:
#   - Village Hub (title)
#   - Match Pair (2-pair, 3-pair with 2 cards flipped, 6-pair)
#   - All 9 Find Things rooms at Level 3 (8 props visible)
#   - All 7 Per-Buddy backgrounds in Play mode
# Run (non-headless so viewport renders):
#   Godot_v4.8-stable_win64_console.exe --path "<repo>" --script "res://tests/capture_screenshots.gd"

const OUT_DIR := "C:/Users/elvis/.gemini/antigravity/scratch/teamwork_tmp/a9833bf0-fbde-4e9b-9cc9-2148298c6c1c/screenshots"

var _toy_widgets: GDScript

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1024, 768))
	root.size = Vector2i(1024, 768)
	DirAccess.make_dir_recursive_absolute(OUT_DIR)

	await process_frame
	await process_frame

	var game_data: Node = root.get_node("GameData")
	var game_state: Node = root.get_node("GameState")
	_toy_widgets = load("res://scripts/toy_widgets.gd") as GDScript

	var save_existed := FileAccess.file_exists(game_state.SAVE_PATH)
	var save_bytes := PackedByteArray()
	if save_existed:
		var rf := FileAccess.open(game_state.SAVE_PATH, FileAccess.READ)
		if rf:
			save_bytes = rf.get_buffer(rf.get_length())
			rf.close()
	var state_snapshot: Dictionary = game_state.to_dict()

	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var main := main_scene.instantiate() as Control
	root.add_child(main)

	# 1. Village Hub
	await _wait_settle(0.60)
	await _snap("01_village_hub.png")

	# 2. Match Pair (2-pair, 3-pair with 2 flipped, 6-pair)
	game_state.mode = "memory"
	game_state.set_memory_pairs(2)
	main.show_screen("memory", false)
	await _wait_settle(0.60)
	await _snap("02_memory_2pairs.png")

	if main.has_method("_start_memory_board"):
		main.call("_start_memory_board", 3)
		await _wait_settle(0.55)
		var cards := _find_memory_cards(main)
		if cards.size() >= 2:
			_flip_card_visual(cards[0])
			_flip_card_visual(cards[1])
		await _wait_settle(0.45)
		await _snap("03_memory_3pairs_flipped.png")

		main.call("_start_memory_board", 6)
		await _wait_settle(0.55)
		await _snap("04_memory_6pairs.png")

	# 3. All 9 Find Things rooms at Level 3 (8 props visible)
	game_state.mode = "find"
	game_state.level = 3
	game_state.play_questions = 10
	game_state.question_index = 0
	game_state.results = ["", "", "", "", "", "", "", "", "", ""]
	for sc in game_data.FIND_SCENES:
		var sid: String = sc["id"]
		game_state.scene_id = sid
		main.set("_find_active_props", sc["props"].duplicate())
		main.set("_find_used_targets", [])
		main.show_screen("play", false)
		await _wait_settle(0.75)
		await _snap("05_find_%s.png" % sid)

	# 4. All 7 Per-Buddy backgrounds in Play mode
	game_state.mode = "play"
	game_state.level = 2
	game_state.category_id = "all"
	game_state.question_index = 0
	game_state.results = ["", "", "", "", "", "", "", "", "", ""]
	for a in game_data.ANIMALS:
		var aid: String = a["id"]
		game_state.animal_id = aid
		main.show_screen("play", false)
		await _wait_settle(0.75)
		await _snap("06_buddy_%s.png" % aid)

	main.queue_free()
	await process_frame

	game_state.apply_dict(state_snapshot)
	if save_existed:
		var wf := FileAccess.open(game_state.SAVE_PATH, FileAccess.WRITE)
		if wf:
			wf.store_buffer(save_bytes)
			wf.close()
	elif FileAccess.file_exists(game_state.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game_state.SAVE_PATH))

	print("SCREENSHOTS CAPTURED TO: ", OUT_DIR)
	quit(0)

func _wait_settle(secs: float) -> void:
	await create_timer(secs).timeout
	await process_frame
	await process_frame

func _snap(filename: String) -> void:
	var img: Image = root.get_viewport().get_texture().get_image()
	var path := OUT_DIR + "/" + filename
	var err := img.save_png(path)
	if err == OK:
		print("[SNAP] ", path)
	else:
		printerr("[SNAP FAIL] ", path, " err=", err)

func _flip_card_visual(card: Control) -> void:
	if card.has_method("set_flipped"):
		card.call("set_flipped", true, false)
	elif card.has_signal("card_tapped"):
		card.emit_signal("card_tapped", int(card.get("card_index")))

func _find_memory_cards(n: Node) -> Array:
	var out: Array = []
	var tw_consts := _toy_widgets.get_script_constant_map()
	var fmc_cls: Variant = tw_consts.get("FeltMemoryCard", null)
	if fmc_cls != null and is_instance_of(n, fmc_cls):
		out.append(n)
	for ch in n.get_children():
		out.append_array(_find_memory_cards(ch))
	return out
