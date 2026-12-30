extends Control

# Happy Buddy — Modular Wool-Felt Toy Game Shell
# Delegates screens to single-responsibility modules under res://scripts/screens/:
#   - VillageHubScreen: Meadow hub, safe-area 7 buddies, 3x2 landmarks & Toy Playboard
#   - PlaySessionScreen: Playroom, Practice & Living Find-It rooms with <50ms feedback
#   - MemoryMatchScreen: 2 / 3 / 6 pair wool-felt Memory Match
#   - RewardsAndSettingsScreen: Dance Party, Quiet-Book Stickers, Celebrate Gift Box & Parent Gate

const FIND_ITEM_ANCHORS := PlaySessionScreen.FIND_ITEM_ANCHORS

var _stage: FeltStage
var _screen_host: Control
var _modal_layer: Control
var _lock_layer: Control
var _night_warm_rect: ColorRect
var _outer_margin: MarginContainer

var _hub_screen: VillageHubScreen
var _play_screen: PlaySessionScreen
var _memory_screen: MemoryMatchScreen
var _rewards_screen: RewardsAndSettingsScreen
var _cottage_screen: BuddyCottageScreen
var _parent_lock: ParentLockOverlay
var _play_limit_accum: float = 0.0

var _current_screen: String = "title"
var _layout_profile: String = "desktop" # desktop | ipad_land | ipad_port | phone_port | phone_land
var _in_responsive_update: bool = false
var _safe_insets: Dictionary = {"top": 0, "bottom": 0, "left": 0, "right": 0}
var _active_playboard_kind: String = ""
var _active_playboard_origin: Vector2 = Vector2(-1, -1)

# Live refs mirrored for cross-screen audio/HUD sync and contract tests
var _play_buddy: FeltPuppets.FeltBuddy
var _play_music_btn: Button
var _memory_board_gen: int = 0
var _memory_locked: bool = false
var _memory_sub_lbl: Label
var _memory_lang_btn: Button
var _memory_music_btn: Button

func _ready() -> void:
	randomize()
	_hub_screen = VillageHubScreen.new(self)
	_play_screen = PlaySessionScreen.new(self)
	_memory_screen = MemoryMatchScreen.new(self)
	_rewards_screen = RewardsAndSettingsScreen.new(self)
	_cottage_screen = BuddyCottageScreen.new(self)
	_parent_lock = ParentLockOverlay.new(self)

	_build_root()
	_apply_responsive_layout(false)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	GameState.lang_changed.connect(_refresh_current_screen)
	GameState.state_changed.connect(_on_state_changed)
	GameState.play_lock_changed.connect(_on_play_lock_changed)
	AudioMgr.music_state_changed.connect(_on_music_changed)
	_sync_eye_care_visuals()
	show_screen("title", false)
	if GameState.is_play_locked():
		_parent_lock.show_nap_lock()
	if OS.has_feature("web"):
		call_deferred("_check_responsive_after_boot")

func _build_root() -> void:
	_stage = FeltStage.new()
	add_child(_stage)

	_outer_margin = MarginContainer.new()
	_outer_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outer_margin.add_theme_constant_override("margin_left", 16)
	_outer_margin.add_theme_constant_override("margin_right", 16)
	_outer_margin.add_theme_constant_override("margin_top", 12)
	_outer_margin.add_theme_constant_override("margin_bottom", 24)
	_outer_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_outer_margin)

	_screen_host = Control.new()
	_screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outer_margin.add_child(_screen_host)

	_modal_layer = Control.new()
	_modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.visible = false
	add_child(_modal_layer)

	_stage.create_overlay_layers(self)

	# Dedicated top-most Parent Lock & PIN layer (above modals & particles, cannot be bypassed)
	_lock_layer = Control.new()
	_lock_layer.name = "ParentLockLayer"
	_lock_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lock_layer.visible = false
	_lock_layer.z_index = 90
	add_child(_lock_layer)

	# Non-blocking warm amber eye-care overlay (Night Warm Mode)
	_night_warm_rect = ColorRect.new()
	_night_warm_rect.name = "NightWarmOverlay"
	_night_warm_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_night_warm_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_night_warm_rect.color = Color(1.0, 0.72, 0.34, 0.16)
	_night_warm_rect.visible = false
	_night_warm_rect.z_index = 95
	add_child(_night_warm_rect)

func _is_portrait() -> bool:
	return _layout_profile in ["phone_port", "ipad_port"]

func _is_phone() -> bool:
	return _layout_profile in ["phone_port", "phone_land"]

func _is_phone_port() -> bool:
	return _layout_profile == "phone_port"

func _get_web_viewport_info() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var raw: Variant = JavaScriptBridge.eval("window.hbViewport ? window.hbViewport.info() : ''", true)
	if raw is String and raw != "":
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			return parsed
	return {}

func _detect_layout_profile() -> String:
	if not OS.has_feature("web"):
		return "desktop"
	var info := _get_web_viewport_info()
	var w := float(info.get("w", 0))
	var h := float(info.get("h", 0))
	var is_touch := bool(info.get("touch", false))
	if w <= 0.0 or h <= 0.0:
		var win_sz := DisplayServer.window_get_size()
		w = float(win_sz.x)
		h = float(win_sz.y)

	var prof := "desktop"
	if h > w:
		prof = "phone_port" if w < 620.0 else "ipad_port"
	elif h < 520.0:
		prof = "phone_land"
	elif is_touch or w < 1024.0 or h < 680.0:
		prof = "ipad_land"

	# Map CSS safe-area-inset-* px into logical content_scale pixels
	var target_sz := _target_scale_size_for_profile(prof)
	var scale_y := float(target_sz.y) / maxf(1.0, h)
	var scale_x := float(target_sz.x) / maxf(1.0, w)
	_safe_insets = {
		"top": int(roundf(float(info.get("safeTop", 0)) * scale_y)),
		"bottom": int(roundf(float(info.get("safeBottom", 0)) * scale_y)),
		"left": int(roundf(float(info.get("safeLeft", 0)) * scale_x)),
		"right": int(roundf(float(info.get("safeRight", 0)) * scale_x)),
	}
	return prof

func _target_scale_size_for_profile(prof: String) -> Vector2i:
	match prof:
		"phone_port":
			return Vector2i(500, 860)
		"phone_land":
			return Vector2i(820, 520)
		"ipad_port":
			return Vector2i(680, 920)
		"ipad_land":
			return Vector2i(880, 660)
		_:
			return Vector2i(1024, 768)

func get_required_bottom_safe_margin() -> int:
	var inset_bot: int = int(_safe_insets.get("bottom", 0))
	match _layout_profile:
		"phone_port":
			return maxi(34, inset_bot + 14)
		"phone_land":
			return maxi(22, inset_bot + 10)
		"ipad_port":
			return maxi(34, inset_bot + 14)
		"ipad_land":
			return maxi(28, inset_bot + 12)
		_:
			return maxi(24, inset_bot + 12)

func _apply_outer_margins() -> void:
	if not is_instance_valid(_outer_margin):
		return
	var inset_top: int = int(_safe_insets.get("top", 0))
	var inset_left: int = int(_safe_insets.get("left", 0))
	var inset_right: int = int(_safe_insets.get("right", 0))
	var bot := get_required_bottom_safe_margin()
	match _layout_profile:
		"phone_port":
			_outer_margin.add_theme_constant_override("margin_left", maxi(10, inset_left + 8))
			_outer_margin.add_theme_constant_override("margin_right", maxi(10, inset_right + 8))
			_outer_margin.add_theme_constant_override("margin_top", maxi(18, inset_top + 10))
			_outer_margin.add_theme_constant_override("margin_bottom", bot)
		"phone_land":
			_outer_margin.add_theme_constant_override("margin_left", maxi(16, inset_left + 10))
			_outer_margin.add_theme_constant_override("margin_right", maxi(16, inset_right + 10))
			_outer_margin.add_theme_constant_override("margin_top", maxi(8, inset_top + 6))
			_outer_margin.add_theme_constant_override("margin_bottom", bot)
		"ipad_port":
			_outer_margin.add_theme_constant_override("margin_left", maxi(14, inset_left + 10))
			_outer_margin.add_theme_constant_override("margin_right", maxi(14, inset_right + 10))
			_outer_margin.add_theme_constant_override("margin_top", maxi(14, inset_top + 8))
			_outer_margin.add_theme_constant_override("margin_bottom", bot)
		"ipad_land":
			_outer_margin.add_theme_constant_override("margin_left", maxi(14, inset_left + 10))
			_outer_margin.add_theme_constant_override("margin_right", maxi(14, inset_right + 10))
			_outer_margin.add_theme_constant_override("margin_top", maxi(10, inset_top + 8))
			_outer_margin.add_theme_constant_override("margin_bottom", bot)
		_:
			_outer_margin.add_theme_constant_override("margin_left", 16)
			_outer_margin.add_theme_constant_override("margin_right", 16)
			_outer_margin.add_theme_constant_override("margin_top", 12)
			_outer_margin.add_theme_constant_override("margin_bottom", bot)

func _apply_responsive_layout(allow_rebuild: bool) -> void:
	if _in_responsive_update:
		return
	_in_responsive_update = true
	var new_prof := _detect_layout_profile()
	var changed := (new_prof != _layout_profile)
	_layout_profile = new_prof
	if OS.has_feature("web") and is_inside_tree():
		var root_win := get_tree().root
		var target_sz := _target_scale_size_for_profile(_layout_profile)
		if root_win.content_scale_size != target_sz:
			root_win.content_scale_size = target_sz
	_apply_outer_margins()
	_in_responsive_update = false

	if allow_rebuild and changed and is_inside_tree():
		var reopen_kind := _active_playboard_kind
		var reopen_origin := _active_playboard_origin
		show_screen(_current_screen, false)
		if reopen_kind != "" and _current_screen == "title":
			call_deferred("_open_toy_playboard", reopen_kind, reopen_origin)

# Used by automated contract tests to verify layout invariants across every device profile
func apply_test_profile(prof: String) -> void:
	_layout_profile = prof
	_safe_insets = {"top": 0, "bottom": 24 if prof != "desktop" else 0, "left": 0, "right": 0}
	if is_inside_tree():
		get_tree().root.size = _target_scale_size_for_profile(prof)
	_apply_outer_margins()
	show_screen(_current_screen, false)

func _on_viewport_size_changed() -> void:
	if not OS.has_feature("web"):
		return
	_apply_responsive_layout(true)

func _check_responsive_after_boot() -> void:
	if is_inside_tree():
		_apply_responsive_layout(true)

func _process(delta: float) -> void:
	if _parent_lock != null:
		_parent_lock.tick_hold_gate(delta)

	if not GameState.reduce_motion and _current_screen in ["title", "play"]:
		var vp := get_viewport_rect().size
		if vp.x > 10.0 and vp.y > 10.0:
			var mp := get_viewport().get_mouse_position()
			var norm := Vector2((mp.x / vp.x) * 2.0 - 1.0, (mp.y / vp.y) * 2.0 - 1.0)
			_stage.set_parallax(norm * (0.75 if (_current_screen == "play" and GameState.mode in ["find", "peekaboo"]) else 0.45))
	else:
		_stage.set_parallax(Vector2.ZERO)

	_rewards_screen.tick_music_notes(delta)
	if not GameState.reduce_motion:
		if _current_screen == "play":
			_play_screen.tick_ambient_cameo(delta)
		elif _current_screen == "memory":
			_memory_screen.tick_ambient_cameo(delta)

	_play_limit_accum += delta
	if _play_limit_accum >= 1.0:
		var whole_sec := int(_play_limit_accum)
		_play_limit_accum -= float(whole_sec)
		if _parent_lock != null and _parent_lock.is_nap_visible():
			_parent_lock.refresh_nap_countdown()
		elif _current_screen != "settings" and not (_parent_lock != null and (_parent_lock.is_pin_visible() or _parent_lock.is_hold_visible())):
			if GameState.record_active_play_second(whole_sec):
				if _current_screen != "celebrate" and _parent_lock != null:
					_parent_lock.show_nap_lock()

func _t(key: String) -> String:
	return GameData.t(key, GameState.lang, GameState.zh_script)

func _fmt_num(key: String, n: int) -> String:
	return _t(key).replace("%d", str(n))

func _tp(en_s: String, zh_s: String) -> String:
	return GameData.t_pair(en_s, zh_s, GameState.lang, GameState.zh_script)

func _clear_host() -> void:
	_memory_screen.reset_state()
	_play_screen.clear_tweens()
	_rewards_screen.clear_refs()
	_cottage_screen.clear_refs()
	_hub_screen.clear_refs()
	_play_buddy = null
	for ch in _screen_host.get_children():
		ch.queue_free()

func _refresh_current_screen() -> void:
	if _current_screen == "play":
		_play_screen.update_prompt_text()
	elif _current_screen == "memory":
		_memory_screen.update_texts()
	else:
		show_screen(_current_screen, false)

func _sync_eye_care_visuals() -> void:
	if is_instance_valid(_night_warm_rect):
		_night_warm_rect.visible = GameState.night_warm_mode
	if is_instance_valid(_stage) and _stage.has_method("set_reduce_motion"):
		_stage.set_reduce_motion(GameState.reduce_motion)

func _on_state_changed() -> void:
	_sync_eye_care_visuals()
	if _current_screen == "title":
		_hub_screen.refresh_progress_badges()

func _on_play_lock_changed() -> void:
	if _parent_lock == null:
		return
	if GameState.is_play_locked():
		if _current_screen != "celebrate" and _current_screen != "settings":
			_parent_lock.show_nap_lock()
	else:
		_parent_lock.close_nap_lock()

func _on_music_changed() -> void:
	if _current_screen == "title":
		if not GameState.is_play_locked():
			show_screen("title", false)
	elif _current_screen == "music":
		_rewards_screen.sync_music_party_visuals()
	elif _current_screen == "play" and is_instance_valid(_play_music_btn):
		var bg := UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM
		UIFactory.style_button(_play_music_btn, bg, 28, Color(0, 0, 0, 0), 22, 5, true)
	elif _current_screen == "memory" and is_instance_valid(_memory_music_btn):
		var bg := UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM
		UIFactory.style_button(_memory_music_btn, bg, 28, Color(0, 0, 0, 0), 22, 5, true)

func show_screen(screen_name: String, use_wipe: bool = true, zoom_from: Vector2 = Vector2(-1, -1)) -> void:
	if GameState.reduce_motion:
		use_wipe = false
	if screen_name != "celebrate" and screen_name != "settings" and GameState.is_play_locked():
		if _parent_lock != null:
			_parent_lock.show_nap_lock()
		return
	if use_wipe and is_instance_valid(_stage) and _stage.is_transitioning():
		return
	if not use_wipe and is_instance_valid(_stage) and _stage.is_transitioning():
		_stage.cancel_transition()
	var instant_bg := use_wipe
	var do_switch := func():
		_current_screen = screen_name
		_clear_host()
		_close_modal()
		_stage.set_night_mood(false)
		match screen_name:
			"title":
				if GameState.is_adventure_active():
					GameState.leave_adventure()
				_stage.set_scene("meadow", instant_bg)
				_hub_screen.build_hub(_screen_host)
			"play":
				if GameState.mode in ["find", "peekaboo"]:
					_stage.set_scene("room_" + GameState.scene_id, instant_bg)
				else:
					_stage.set_scene(FeltStage.get_buddy_scene_key(GameState.animal_id), instant_bg)
				_play_screen.build_screen(_screen_host)
			"memory":
				_stage.set_scene(FeltStage.get_buddy_scene_key(GameState.animal_id), instant_bg)
				_memory_screen.build_screen(_screen_host)
			"celebrate":
				_stage.set_scene("meadow", instant_bg)
				_rewards_screen.build_celebrate_screen(_screen_host)
			"stickers":
				_stage.set_scene("meadow", instant_bg)
				_rewards_screen.build_quiet_book_screen(_screen_host)
			"cottage":
				_stage.set_scene("room_home", instant_bg)
				_cottage_screen.build_screen(_screen_host)
			"music":
				_stage.set_scene("playroom", instant_bg)
				_rewards_screen.build_music_party_screen(_screen_host)
			"settings":
				_stage.set_scene("meadow", instant_bg)
				_rewards_screen.build_settings_screen(_screen_host)

	if use_wipe and is_inside_tree():
		if zoom_from.x >= 0.0:
			_stage.zoom_transition_at(zoom_from, do_switch)
		else:
			_stage.play_wipe_transition(do_switch)
	else:
		do_switch.call()

# --- Clean Modal Host & Cross-Module Delegation Hooks ---
func _clear_modal() -> void:
	for ch in _modal_layer.get_children():
		ch.queue_free()

func _close_modal() -> void:
	_active_playboard_kind = ""
	_clear_modal()
	_modal_layer.visible = false

func _exit_tree() -> void:
	_hub_screen = null
	_play_screen = null
	_memory_screen = null
	_rewards_screen = null
	_cottage_screen = null
	_parent_lock = null

func _open_toy_playboard(kind: String, launch_origin: Vector2, animate_open: bool = true) -> void:
	_hub_screen.open_playboard(kind, launch_origin, animate_open)

func _begin_session(zoom_from: Vector2 = Vector2(-1, -1), use_wipe: bool = true) -> void:
	GameState.leave_adventure()
	_play_screen.begin_session(zoom_from, use_wipe)

func start_adventure_step(step_num: int, use_wipe: bool = true) -> void:
	if GameState.is_play_locked():
		if _parent_lock != null:
			_parent_lock.show_nap_lock()
		return
	if is_instance_valid(_stage) and _stage.is_transitioning():
		_stage.cancel_transition()
	var clamped_step := clampi(step_num, 1, 3)
	GameState.enter_adventure_step(clamped_step)
	var theme := GameState.get_today_adventure_theme()
	if clamped_step == 1:
		GameState.mode = "play"
		GameState.level = 1
		GameState.find_flashlight = false
		GameState.category_id = str(theme.get("discover_cat", "food"))
		_play_screen.begin_adventure_step(1, theme, use_wipe)
	elif clamped_step == 2:
		GameState.level = 1
		var s2: Dictionary = theme.get("step2", {})
		var kind := str(s2.get("kind", "find"))
		if kind == "flashlight":
			GameState.mode = "find"
			GameState.find_flashlight = true
			GameState.scene_id = str(s2.get("scene_id", "home"))
		elif kind == "peekaboo":
			GameState.mode = "peekaboo"
			GameState.find_flashlight = false
			GameState.scene_id = str(s2.get("scene_id", "zoo"))
		elif kind == "count":
			GameState.mode = "play"
			GameState.find_flashlight = false
			GameState.category_id = str(s2.get("category", "numbers"))
		else:
			GameState.mode = "find"
			GameState.find_flashlight = false
			GameState.scene_id = str(s2.get("scene_id", "picnic"))
		_play_screen.begin_adventure_step(2, theme, use_wipe)
	else:
		_rewards_screen.sticker_tab = "canvas"
		show_screen("stickers", use_wipe)

func _open_parent_gate(on_pass: Callable) -> void:
	if _parent_lock != null:
		_parent_lock.open_hold_then_pin_gate(on_pass)
	else:
		_rewards_screen.open_parent_gate(on_pass)

func _on_tap_play_buddy() -> void:
	_play_screen.on_tap_play_buddy()

func _start_memory_board(pairs: int = -1) -> void:
	_memory_screen.start_board(pairs)

func _update_memory_texts() -> void:
	_memory_screen.update_texts()

func _play_build_find_round() -> void:
	_play_screen.build_find_round()

func _rewards_populate_placed_stickers(canvas: Control) -> void:
	_rewards_screen.populate_placed_stickers(canvas)

func _cottage_layout_room() -> void:
	_cottage_screen.layout_room()

func _hub_finish_deferred_greet(pup: FeltPuppets.FeltBuddy, ani: Dictionary) -> void:
	_hub_screen.show_deferred_greet(pup, ani)
