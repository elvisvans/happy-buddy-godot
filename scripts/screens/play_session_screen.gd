class_name PlaySessionScreen
extends RefCounted

# Interactive Playroom, Practice & Spatial Living Find-It Rooms
# - Millisecond (<50ms) immediate visual, audio & non-overlapping word-card feedback on tap/feed
# - Guaranteed zero badge occlusion over Buddy's face, expression, speech bubble, or white bubble/sparkle FX
# - Tactile Drag-to-Buddy OR single-tap wooden toy tray + per-item interactive payoffs

const FIND_ITEM_ANCHORS := {
	"home": {
		"clock": Vector2(0.26, 0.22),
		"door": Vector2(0.10, 0.65),
		"lamp": Vector2(0.28, 0.44),
		"book": Vector2(0.68, 0.45),
		"bed": Vector2(0.24, 0.78),
		"chair": Vector2(0.76, 0.78),
		"toy": Vector2(0.41, 0.84),
		"ball": Vector2(0.58, 0.86),
	},
	"playground": {
		"sun": Vector2(0.82, 0.16),
		"tree": Vector2(0.20, 0.58),
		"swing": Vector2(0.42, 0.58),
		"slide": Vector2(0.62, 0.62),
		"carousel": Vector2(0.82, 0.60),
		"flower": Vector2(0.16, 0.80),
		"ball": Vector2(0.64, 0.78),
		"bike": Vector2(0.84, 0.76),
	},
	"kitchen": {
		"apple": Vector2(0.57, 0.24),
		"banana": Vector2(0.72, 0.24),
		"cup": Vector2(0.87, 0.24),
		"milk": Vector2(0.29, 0.44),
		"juice": Vector2(0.18, 0.76),
		"bread": Vector2(0.39, 0.78),
		"cake": Vector2(0.61, 0.76),
		"cookie": Vector2(0.82, 0.78),
	},
	"closet": {
		"hat": Vector2(0.32, 0.15),
		"glasses": Vector2(0.68, 0.15),
		"dress": Vector2(0.22, 0.39),
		"shirt": Vector2(0.41, 0.39),
		"coat": Vector2(0.60, 0.39),
		"scarf": Vector2(0.79, 0.39),
		"socks": Vector2(0.34, 0.80),
		"shoes": Vector2(0.66, 0.80),
	},
	"street": {
		"sun": Vector2(0.24, 0.16),
		"cloud": Vector2(0.44, 0.18),
		"plane": Vector2(0.64, 0.16),
		"helicopter": Vector2(0.84, 0.20),
		"car": Vector2(0.18, 0.76),
		"bus": Vector2(0.40, 0.70),
		"truck": Vector2(0.62, 0.78),
		"taxi": Vector2(0.84, 0.72),
	},
	"picnic": {
		"gift": Vector2(0.13, 0.68),
		"watermelon": Vector2(0.36, 0.64),
		"pizza": Vector2(0.56, 0.62),
		"ice-cream": Vector2(0.76, 0.64),
		"strawberry": Vector2(0.28, 0.84),
		"grape": Vector2(0.46, 0.84),
		"orange": Vector2(0.64, 0.84),
		"pear": Vector2(0.82, 0.82),
	},
	"weather": {
		"sun": Vector2(0.24, 0.18),
		"cloud": Vector2(0.42, 0.22),
		"rainbow": Vector2(0.60, 0.20),
		"moon": Vector2(0.82, 0.18),
		"star": Vector2(0.74, 0.36),
		"rain": Vector2(0.26, 0.42),
		"snow": Vector2(0.48, 0.44),
		"umbrella": Vector2(0.56, 0.80),
	},
	"classroom": {
		"clock": Vector2(0.18, 0.26),
		"star": Vector2(0.52, 0.26),
		"apple": Vector2(0.26, 0.54),
		"book": Vector2(0.44, 0.54),
		"pencil": Vector2(0.62, 0.54),
		"glasses": Vector2(0.80, 0.54),
		"bag": Vector2(0.32, 0.84),
		"chair": Vector2(0.70, 0.84),
	},
	"zoo": {
		"ani-owl": Vector2(0.14, 0.34),
		"ani-butterfly": Vector2(0.42, 0.22),
		"ani-monkey": Vector2(0.84, 0.34),
		"ani-giraffe": Vector2(0.28, 0.54),
		"ani-elephant": Vector2(0.46, 0.76),
		"ani-lion": Vector2(0.20, 0.80),
		"ani-panda": Vector2(0.62, 0.68),
		"ani-frog": Vector2(0.82, 0.82),
	},
}

const ITEM_REACTION := {
	"apple": "eat", "banana": "eat", "carrot": "eat", "cookie": "eat", "fish": "eat",
	"bone": "eat", "bread": "eat", "ice-cream": "eat", "orange": "eat", "watermelon": "eat",
	"grape": "eat", "strawberry": "eat", "pear": "eat", "egg": "eat", "rice": "eat",
	"pizza": "eat", "cake": "eat",
	"milk": "drink", "water": "drink", "juice": "drink", "cup": "drink",
	"soap": "wash", "brush": "wash",
	"hug": "hug", "flower": "hug", "gift": "hug", "feel-love": "hug",
	"bed": "sleep", "moon": "sleep", "feel-sleepy": "sleep",
	"hat": "wear", "cap": "wear", "glasses": "wear", "eyeglasses": "wear", "scarf": "wear",
	"coat": "wear", "dress": "wear", "shirt": "wear", "tshirt": "wear", "womans-clothes": "wear",
	"jeans": "wear", "shorts": "wear", "bikini": "wear", "necktie": "wear",
	"shoes": "wear", "boot": "wear", "boots": "wear", "flat-shoe": "wear", "mans-shoe": "wear", "socks": "wear", "gloves": "wear",
	"ball": "bounce", "ball-beach": "bounce", "toy": "bounce",
}

var _app: Control
var _locked: bool = false
var _misses: int = 0
var _question_missed: bool = false
var _combo_streak: int = 0
var _last_drag_sparkle_ms: int = 0
var _recent_round_ids: Array = []
var _find_used_targets: Array = []
var _find_active_props: Array = []
var _current_round: Dictionary = {}

var _play_root: Control
var _play_bubble: ToyWidgets.FeltSpeechBubble
var _play_visual_holder: CenterContainer
var _play_tray_row: Container
var _play_tray_wrap: Control
var _play_wood_tray: ToyWidgets.WoodenToyTray
var _play_find_stage: Control
var _find_stage_host: Control
var _flashlight_overlay: FlashlightPeekaboo.MagicFlashlightOverlay
var _play_garland: ToyWidgets.StarGarland
var _play_practice_lbl: Label
var _play_music_btn: Button
var _love_meter: BuddyMagic.LoveMeter
var _active_micro_toy: MicroToys.MicroToyOverlay
var _active_cameo: BuddyMagic.FriendCameo
var _love_hearts: int = 0
var _correct_count_session: int = 0
var _micro_toy_seq: int = 0
var _last_micro_toy_kind: String = ""
var _last_cameo_friend_id: String = ""
var _next_cameo_timer: float = 12.0
var _last_pet_heart_ms: int = 0
var _hint_tween: Tween
var _find_bob_tweens: Array = []
var last_feedback_badge: Control
var _adv_plan: Array = []
var _adv_find_targets: Array[String] = []
var _adv_turn_idx: int = 0
var _adv_total_turns: int = 3
var _adv_footprints: TodayAdventure.AdventureFootprints

func _init(app: Control) -> void:
	_app = app

func clear_tweens(reset_refs: bool = true) -> void:
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	for tw in _find_bob_tweens:
		if tw and tw.is_valid():
			tw.kill()
	_find_bob_tweens.clear()
	if not reset_refs:
		return
	if is_instance_valid(_active_micro_toy):
		_active_micro_toy.dismiss()
	_active_micro_toy = null
	if is_instance_valid(_active_cameo):
		_active_cameo.dismiss()
	_active_cameo = null
	_play_root = null
	_find_stage_host = null
	_flashlight_overlay = null
	_love_meter = null
	_adv_footprints = null

func begin_adventure_step(step_num: int, theme: Dictionary, use_wipe: bool = true) -> void:
	_locked = false
	_misses = 0
	_question_missed = false
	_combo_streak = 0
	_love_hearts = 0
	_correct_count_session = 0
	_micro_toy_seq = 0
	_last_micro_toy_kind = ""
	_next_cameo_timer = randf_range(12.0, 22.0)
	_last_pet_heart_ms = 0
	_recent_round_ids.clear()
	_find_used_targets.clear()
	_adv_plan.clear()
	_adv_find_targets.clear()
	GameState.question_index = 0
	GameState.results = []
	GameState.pending_reward_choices = []
	GameState.last_reward = {}

	var adv := GameState.ensure_today_adventure()
	if step_num == 1:
		_adv_plan = TodayAdventure.build_step1_plan(theme, GameState.animal_id)
		_adv_total_turns = maxi(1, _adv_plan.size())
		_adv_turn_idx = clampi(int(adv.get("step1_progress", 0)), 0, _adv_total_turns - 1)
	else:
		var s2: Dictionary = theme.get("step2", {})
		var kind := str(s2.get("kind", "find"))
		if kind == "count":
			var pool := GameData.get_rounds_for(str(s2.get("category", "numbers")), GameState.animal_id, 1)
			pool.shuffle()
			for r in pool:
				_adv_plan.append(r)
				if _adv_plan.size() >= 3:
					break
			_adv_total_turns = maxi(1, _adv_plan.size())
		else:
			var sc := GameData.get_find_scene(GameState.scene_id)
			var raw_targets: Array = s2.get("targets", [])
			for tid in raw_targets:
				var s := str(tid)
				if s in sc["props"] and not (s in _adv_find_targets):
					_adv_find_targets.append(s)
			if _adv_find_targets.is_empty():
				for pid in sc["props"]:
					_adv_find_targets.append(str(pid))
					if _adv_find_targets.size() >= 3:
						break
			_adv_total_turns = maxi(1, _adv_find_targets.size())
			# Ensure all adventure targets are present in active room props (+1 extra for Easy 4-item feel)
			_find_active_props = []
			for tid in _adv_find_targets:
				_find_active_props.append(tid)
			var extra_props: Array = sc["props"].duplicate()
			extra_props.shuffle()
			for ep in extra_props:
				if _find_active_props.size() >= 4:
					break
				if not (ep in _find_active_props):
					_find_active_props.append(ep)
		_adv_turn_idx = clampi(int(adv.get("step2_progress", 0)), 0, _adv_total_turns - 1)

	_app.show_screen("play", use_wipe)

func finish_adventure_current_step(use_wipe: bool = true) -> void:
	if not GameState.is_adventure_active():
		return
	var cur_step := GameState.adventure_step
	GameState.complete_adventure_step(cur_step)
	if cur_step == 1:
		AudioMgr.speak_bilingual("Awesome! Let's go explore together!", "太棒了！接下來一起去動手玩吧！")
		_app.start_adventure_step(2, use_wipe)
	elif cur_step == 2:
		AudioMgr.speak_bilingual("Yay! Now pick a sticker to decorate!", "太棒了！最後來挑一張貼紙佈置吧！")
		_app.start_adventure_step(3, use_wipe)
	else:
		_app.show_screen("stickers", use_wipe)

func begin_session(zoom_from: Vector2 = Vector2(-1, -1), use_wipe: bool = true) -> void:
	_locked = false
	_misses = 0
	_question_missed = false
	_combo_streak = 0
	_love_hearts = 0
	_correct_count_session = 0
	_micro_toy_seq = 0
	_last_micro_toy_kind = ""
	_next_cameo_timer = randf_range(9.0, 20.0)
	_last_pet_heart_ms = 0
	_recent_round_ids.clear()
	_find_used_targets.clear()
	GameState.question_index = 0
	GameState.results = []
	GameState.pending_reward_choices = []
	GameState.last_reward = {}
	if GameState.mode in ["play", "find", "peekaboo"]:
		for _i in range(GameState.play_questions):
			GameState.results.append("")
	else:
		GameState.practice_total = 0
		GameState.practice_correct = 0

	if GameState.mode in ["find", "peekaboo"]:
		var sc := GameData.get_find_scene(GameState.scene_id)
		var all_props: Array = sc["props"].duplicate()
		all_props.shuffle()
		_find_active_props = all_props.slice(0, GameState.find_prop_count()) if GameState.mode == "find" else all_props

	_app.show_screen("play", use_wipe, zoom_from)

func build_screen(host: Control) -> void:
	var prof: String = _app._layout_profile
	var is_port: bool = _app._is_portrait()
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (prof == "phone_land")
	var is_ipad_land: bool = (prof == "ipad_land")
	var vp: Vector2 = _app.get_viewport_rect().size

	_play_root = Control.new()
	_play_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_play_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(_play_root)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 4 if is_ph_land else 6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_root.add_child(vb)

	# --- MINIMAL TOP BAR + HANGING STAR GARLAND ---
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 6 if is_ph_port else 10)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hud)

	var hud_btn_sz := 48 if (is_ph_port or is_ph_land) else 56
	var btn_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, hud_btn_sz)
	btn_home.name = "BtnPlayHome"
	btn_home.pressed.connect(func():
		AudioMgr.sfx_click()
		AudioMgr.stop_speech()
		if GameState.is_adventure_active():
			GameState.leave_adventure()
		_app.show_screen("title")
	)
	hud.add_child(btn_home)

	if GameState.is_adventure_active():
		var adv := GameState.ensure_today_adventure()
		var fp_center := CenterContainer.new()
		fp_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fp_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(fp_center)
		_adv_footprints = TodayAdventure.AdventureFootprints.new()
		_adv_footprints.name = "PlayAdventureFootprints"
		_adv_footprints.configure(
			GameState.adventure_step,
			bool(adv.get("step1_done", false)),
			bool(adv.get("step2_done", false)),
			bool(adv.get("step3_done", false)),
			is_ph_port or is_ph_land
		)
		fp_center.add_child(_adv_footprints)
		_play_garland = null
	elif GameState.mode in ["play", "find", "peekaboo"]:
		_play_garland = ToyWidgets.StarGarland.new()
		_play_garland.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_garland.custom_minimum_size = Vector2(0, 48 if is_ph_land else 56)
		_play_garland.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(_play_garland)
		_play_garland.set_results(GameState.results)
	else:
		var prac_hb := HBoxContainer.new()
		prac_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prac_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		prac_hb.add_theme_constant_override("separation", 8 if is_ph_port else 10)
		hud.add_child(prac_hb)

		var star_jar := PanelContainer.new()
		star_jar.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4cf"), 20, 2, UIFactory.COL_ORANGE, 3, 12 if is_ph_port else 14, 5, 3))
		var sj_hb := HBoxContainer.new()
		sj_hb.add_theme_constant_override("separation", 6)
		sj_hb.add_child(UIFactory.make_tex_rect("res://assets/ui/star.svg", Vector2(20 if is_ph_port else 22, 20 if is_ph_port else 22), true, 1.8))
		_play_practice_lbl = UIFactory.make_label(str(GameState.practice_correct), 17 if is_ph_port else 19, UIFactory.COL_INK)
		sj_hb.add_child(_play_practice_lbl)
		star_jar.add_child(sj_hb)
		prac_hb.add_child(star_jar)

		var b_top := Button.new()
		var top_fsz := 14 if is_ph_port else 16
		UIFactory.style_button(b_top, UIFactory.COL_CREAM, 22, Color(0, 0, 0, 0), top_fsz, 5, true)
		var top_txt: String = _app._t("prac_topic")
		var top_font := b_top.get_theme_font("font")
		var top_w := top_font.get_string_size(top_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, top_fsz).x if top_font else float(top_txt.length()) * float(top_fsz)
		b_top.custom_minimum_size = Vector2(maxf(96.0 if is_ph_port else 112.0, ceilf(top_w + 20.0 + 7.0 + (26.0 if is_ph_port else 34.0))), 44.0)

		var top_hb := HBoxContainer.new()
		top_hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		top_hb.offset_left = 8 if is_ph_port else 10
		top_hb.offset_right = -8 if is_ph_port else -10
		top_hb.offset_top = 0
		top_hb.offset_bottom = -3
		top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		top_hb.add_theme_constant_override("separation", 6 if is_ph_port else 7)
		top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b_top.add_child(top_hb)

		var top_star := UIFactory.make_tex_rect("res://assets/felt/ui/star.png", Vector2(20 if is_ph_port else 22, 20 if is_ph_port else 22))
		top_star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_hb.add_child(top_star)

		var top_lbl := UIFactory.make_label(top_txt, top_fsz, UIFactory.COL_INK)
		top_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_hb.add_child(top_lbl)

		b_top.pressed.connect(func():
			AudioMgr.sfx_click()
			AudioMgr.stop_speech()
			_app._open_toy_playboard("topic", Vector2(-1, -1))
		)
		prac_hb.add_child(b_top)

	var lang_h := 46 if (is_ph_port or is_ph_land) else 52
	var btn_lang_sm := UIFactory.make_pill_button(GameState.lang_badge_text(), Color("#ffefc2"), "", 14 if is_ph_port else 15, lang_h)
	btn_lang_sm.custom_minimum_size = Vector2(62 if is_ph_port else 72, lang_h)
	btn_lang_sm.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.cycle_lang()
		btn_lang_sm.text = GameState.lang_badge_text()
	)
	hud.add_child(btn_lang_sm)

	_play_music_btn = UIFactory.make_icon_circle_button("res://assets/ui/music.svg", "M", UIFactory.COL_YELLOW if AudioMgr.music_on else UIFactory.COL_CREAM, hud_btn_sz)
	_play_music_btn.pressed.connect(func(): AudioMgr.sfx_click(); AudioMgr.toggle_music())
	hud.add_child(_play_music_btn)
	_app._play_music_btn = _play_music_btn

	# --- LIVE DIORAMA STAGE ---
	if GameState.mode in ["find", "peekaboo"]:
		_find_stage_host = Control.new()
		_find_stage_host.clip_contents = true
		_find_stage_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_find_stage_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_find_stage_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(_find_stage_host)

		_play_find_stage = Control.new()
		_play_find_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_play_find_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_find_stage_host.add_child(_play_find_stage)

		var find_buddy_sz := 92 if is_ph_port else (96 if is_ph_land else 114)
		var buddy := FeltPuppets.FeltBuddy.new()
		buddy.z_index = 22
		buddy.set_anchors_preset(Control.PRESET_TOP_LEFT)
		buddy.offset_left = 4
		buddy.offset_top = 4
		buddy.offset_right = 4 + find_buddy_sz
		buddy.offset_bottom = 4 + find_buddy_sz
		buddy.setup(GameState.animal_id, "happy", true, true, _app._stage.get_surface_tone_for_scene("room_" + GameState.scene_id))
		buddy.tapped.connect(on_tap_play_buddy)
		_play_find_stage.add_child(buddy)
		_app._play_buddy = buddy

		if GameState.mode == "find" and GameState.find_flashlight:
			_flashlight_overlay = FlashlightPeekaboo.MagicFlashlightOverlay.new()
			_flashlight_overlay.z_index = 18
			_flashlight_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_flashlight_overlay.interaction_allowed_cb = func() -> bool:
				if _locked or is_instance_valid(_active_micro_toy):
					return false
				if is_instance_valid(_app._modal_layer) and _app._modal_layer.visible:
					return false
				return true
			_flashlight_overlay.target_spotted.connect(func():
				AudioMgr.sfx_sparkle()
				if is_instance_valid(_flashlight_overlay) and is_instance_valid(_app._stage):
					var tg := _flashlight_overlay.global_position + _flashlight_overlay._watch_target_pos
					_app._stage.emit_drag_sparkle(tg, Color("#ffe066"))
			)
			_find_stage_host.add_child(_flashlight_overlay)

			var fl_badge := TextureRect.new()
			fl_badge.name = "FlashlightModeBadge"
			fl_badge.z_index = 20
			fl_badge.texture = UIFactory.load_tex("res://assets/felt/covers/flashlight.png")
			fl_badge.material = UIFactory.make_plush_item_mat()
			fl_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			fl_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			fl_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fl_badge.set_anchors_preset(Control.PRESET_TOP_LEFT)
			fl_badge.offset_left = 4 + find_buddy_sz + 6
			fl_badge.offset_top = 8
			fl_badge.offset_right = 4 + find_buddy_sz + 50
			fl_badge.offset_bottom = 52
			_find_stage_host.add_child(fl_badge)
		else:
			_flashlight_overlay = null

		var bub_center := CenterContainer.new()
		bub_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(bub_center)
		_play_bubble = ToyWidgets.FeltSpeechBubble.new()
		_play_bubble.font_size = 20 if (is_ph_port or is_ph_land) else 23
		_play_bubble.speaker_size = 48 if (is_ph_port or is_ph_land) else 54
		_play_bubble.max_bubble_width = vp.x - 28.0 if is_port else 0.0
		_play_bubble.speaker_tapped.connect(speak_current_prompt)
		bub_center.add_child(_play_bubble)

		_app.call_deferred("_play_build_find_round")
	else:
		var buddy_sz := Vector2(250, 244)
		match prof:
			"phone_port":
				buddy_sz = Vector2(180, 174)
			"ipad_port":
				buddy_sz = Vector2(230, 224)
			"ipad_land":
				buddy_sz = Vector2(214, 208)
			"phone_land":
				buddy_sz = Vector2(162, 158)

		var mid_stage: BoxContainer = VBoxContainer.new() if is_port else HBoxContainer.new()
		mid_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		mid_stage.alignment = BoxContainer.ALIGNMENT_CENTER
		mid_stage.add_theme_constant_override("separation", 10 if is_port else (16 if is_ph_land else 22))
		mid_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(mid_stage)

		var buddy_holder := Control.new()
		buddy_holder.custom_minimum_size = buddy_sz
		buddy_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		buddy_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		buddy_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid_stage.add_child(buddy_holder)

		var seat_mat := FeltSeatMat.new()
		seat_mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		seat_mat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		buddy_holder.add_child(seat_mat)

		var buddy := FeltPuppets.FeltBuddy.new()
		buddy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		buddy.setup(GameState.animal_id, "happy", true, true, _app._stage.get_surface_tone_for_scene(FeltStage.get_buddy_scene_key(GameState.animal_id)))
		buddy.tapped.connect(on_tap_play_buddy)
		buddy_holder.add_child(buddy)
		_app._play_buddy = buddy

		var right_col := VBoxContainer.new()
		right_col.alignment = BoxContainer.ALIGNMENT_CENTER
		right_col.add_theme_constant_override("separation", 8 if is_ph_port else 12)
		right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid_stage.add_child(right_col)

		_play_bubble = ToyWidgets.FeltSpeechBubble.new()
		_play_bubble.show_left_tail = not is_port
		_play_bubble.font_size = 20 if (is_ph_port or is_ph_land) else 23
		_play_bubble.speaker_size = 48 if (is_ph_port or is_ph_land) else 54
		if is_port:
			_play_bubble.max_bubble_width = vp.x - 24.0
		else:
			_play_bubble.max_bubble_width = minf(680.0, maxf(300.0, vp.x - buddy_sz.x - 68.0))
		_play_bubble.speaker_tapped.connect(speak_current_prompt)
		right_col.add_child(_play_bubble)

		_play_visual_holder = CenterContainer.new()
		_play_visual_holder.visible = false
		_play_visual_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		right_col.add_child(_play_visual_holder)

		_play_tray_wrap = Control.new()
		var base_tray_h := 210
		if prof == "ipad_land":
			base_tray_h = 190
		elif prof == "phone_land":
			base_tray_h = 160
		elif prof == "phone_port":
			base_tray_h = 194
		elif prof == "ipad_port":
			base_tray_h = 220
		_play_tray_wrap.custom_minimum_size = Vector2(0, base_tray_h)
		_play_tray_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_play_tray_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(_play_tray_wrap)

		_play_wood_tray = ToyWidgets.WoodenToyTray.new()
		_play_wood_tray.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_play_wood_tray.side_margin = 10.0 if is_ph_port else (16.0 if is_port else 26.0)
		_play_wood_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_play_tray_wrap.add_child(_play_wood_tray)

		if is_port:
			var tray_center := CenterContainer.new()
			tray_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tray_center.offset_left = 18
			tray_center.offset_right = -18
			tray_center.offset_top = 8
			tray_center.offset_bottom = -16
			tray_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_play_tray_wrap.add_child(tray_center)

			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 14 if is_ph_port else 22)
			grid.add_theme_constant_override("v_separation", 8 if is_ph_port else 12)
			grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tray_center.add_child(grid)
			_play_tray_row = grid
		else:
			var row := HBoxContainer.new()
			row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			row.offset_left = 36 if is_ph_land else 48
			row.offset_right = -36 if is_ph_land else -48
			row.offset_top = 4
			row.offset_bottom = -16
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 18 if is_ph_land else (24 if is_ipad_land else 36))
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_play_tray_wrap.add_child(row)
			_play_tray_row = row

		_build_choice_round()

func get_play_avoid_rects() -> Array:
	var out: Array = []
	if is_instance_valid(_app._play_buddy):
		# Protect Buddy's full body + surrounding bubble/sparkle/heart FX zone!
		out.append(_app._play_buddy.get_global_rect().grow(24.0))
	if is_instance_valid(_love_meter):
		out.append(_love_meter.get_global_rect().grow(8.0))
	if is_instance_valid(_play_bubble):
		out.append(_play_bubble.get_global_rect().grow(8.0))
	return out

func _set_buddy_feeling(feeling: String) -> void:
	if is_instance_valid(_app._play_buddy):
		_app._play_buddy.set_feeling(feeling)
	_app._stage.set_night_mood(feeling == "sleepy")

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
	if is_instance_valid(_app._play_buddy):
		_app._play_buddy.clear_wearable()
		_app._play_buddy.set_excited(false)

	var tmpl: Dictionary = {}
	if GameState.is_adventure_active() and not _adv_plan.is_empty():
		tmpl = _adv_plan[clampi(_adv_turn_idx, 0, _adv_plan.size() - 1)]
	else:
		var pool := GameData.get_rounds_for(GameState.category_id, GameState.animal_id, GameState.level)
		var fresh: Array = []
		for r in pool:
			if not (r["id"] in _recent_round_ids):
				fresh.append(r)
		if fresh.is_empty():
			_recent_round_ids.clear()
			fresh = pool

		tmpl = fresh[randi() % fresh.size()]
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
	update_prompt_text()

	if is_instance_valid(_play_visual_holder):
		for ch in _play_visual_holder.get_children():
			ch.queue_free()
		var vis: Dictionary = _current_round["visual"]
		if not vis.is_empty():
			_play_visual_holder.visible = true
			_play_visual_holder.add_child(UIFactory.make_question_visual(vis))
		else:
			_play_visual_holder.visible = false

	for ch in _play_tray_row.get_children():
		_play_tray_row.remove_child(ch)
		ch.queue_free()
	var n_opts := options.size()
	var toy_w := 196 if n_opts == 2 else (172 if n_opts == 3 else 154)
	var toy_h := 174
	var art_sz := 142 if n_opts == 2 else (126 if n_opts == 3 else 112)
	match _app._layout_profile:
		"phone_port":
			if _play_tray_row is GridContainer:
				(_play_tray_row as GridContainer).columns = 2 if n_opts != 3 else 3
				(_play_tray_row as GridContainer).add_theme_constant_override("h_separation", 8 if n_opts == 3 else 16)
			if is_instance_valid(_play_tray_wrap) and is_instance_valid(_play_wood_tray):
				var two_rows := (n_opts >= 4)
				_play_tray_wrap.custom_minimum_size.y = 322 if two_rows else 194
				_play_wood_tray.top_lip_ratio = 0.08 if two_rows else 0.24
				_play_wood_tray.queue_redraw()
			if n_opts == 2:
				toy_w = 196; toy_h = 168; art_sz = 134
			elif n_opts == 3:
				toy_w = 134; toy_h = 162; art_sz = 102
			else:
				toy_w = 194; toy_h = 144; art_sz = 112
		"ipad_port":
			if _play_tray_row is GridContainer:
				(_play_tray_row as GridContainer).columns = 2 if n_opts != 3 else 3
				(_play_tray_row as GridContainer).add_theme_constant_override("h_separation", 16 if n_opts == 3 else 24)
			if is_instance_valid(_play_tray_wrap) and is_instance_valid(_play_wood_tray):
				var two_rows := (n_opts >= 4)
				_play_tray_wrap.custom_minimum_size.y = 368 if two_rows else 220
				_play_wood_tray.top_lip_ratio = 0.08 if two_rows else 0.24
				_play_wood_tray.queue_redraw()
			if n_opts == 2:
				toy_w = 248; toy_h = 190; art_sz = 154
			elif n_opts == 3:
				toy_w = 184; toy_h = 184; art_sz = 132
			else:
				toy_w = 244; toy_h = 166; art_sz = 130
		"ipad_land":
			toy_w = 186 if n_opts == 2 else (162 if n_opts == 3 else 146)
			toy_h = 162
			art_sz = 130 if n_opts == 2 else (116 if n_opts == 3 else 102)
		"phone_land":
			toy_w = 164 if n_opts == 2 else (146 if n_opts == 3 else 132)
			toy_h = 142
			art_sz = 112 if n_opts == 2 else (100 if n_opts == 3 else 88)

	for idx in range(options.size()):
		var oid: String = options[idx]
		var item := GameData.get_item(oid)
		var toy := ToyWidgets.DraggableFeltToy.new()
		toy.name = "Toy_" + oid
		toy.item_id = oid
		toy.item_data = item
		toy.art_size = art_sz
		toy.show_label = GameState.show_choice_labels
		toy.label_text = _app._tp(item["en"], item["zh"])
		toy.custom_minimum_size = Vector2(toy_w, toy_h)

		toy.toy_hovered.connect(func(_tid: String, gpos: Vector2):
			if _locked:
				return
			if is_instance_valid(_app._play_buddy):
				_app._play_buddy.look_toward(gpos)
			_app._stage.emit_drag_sparkle(gpos + Vector2(0, -18.0), Color("#ffe066"))
		)
		toy.toy_drag_moved.connect(func(gpos: Vector2):
			if is_instance_valid(_app._play_buddy):
				_app._play_buddy.look_toward(gpos)
				var bcenter: Vector2 = _app._play_buddy.global_position + _app._play_buddy.size * 0.5
				var near := gpos.distance_to(bcenter) < 240.0
				_app._play_buddy.set_excited(near)
				_app._play_buddy.set_drop_target_glow(near)
			var now_ms := Time.get_ticks_msec()
			if now_ms - _last_drag_sparkle_ms >= 55:
				_last_drag_sparkle_ms = now_ms
				_app._stage.emit_drag_sparkle(gpos, Color("#ffe066"))
		)
		toy.toy_tapped.connect(func(tid: String, node: Control):
			_on_toy_chosen(tid, node.global_position + node.size * 0.5, node, false)
		)
		toy.toy_dropped.connect(func(tid: String, drop_pos: Vector2, node: Control):
			if is_instance_valid(_app._play_buddy):
				_app._play_buddy.set_excited(false)
				_app._play_buddy.set_drop_target_glow(false)
			_on_toy_chosen(tid, drop_pos, node, true)
		)
		_play_tray_row.add_child(toy)

		toy.scale = Vector2(0.45, 0.45)
		toy.pivot_offset = Vector2(float(toy_w) * 0.5, 90.0)
		var ptw := toy.create_tween()
		ptw.tween_interval(float(idx) * 0.06)
		ptw.tween_property(toy, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var cap_toy: Control = toy
		ptw.tween_callback(func():
			if is_instance_valid(cap_toy) and is_instance_valid(_app._stage):
				_app._stage.burst_dust_puff(cap_toy.global_position + Vector2(cap_toy.size.x * 0.5, cap_toy.size.y * 0.82), Color("#fff5e0"), 5)
		)

	speak_current_prompt()

func _on_toy_chosen(chosen_id: String, origin_pos: Vector2, toy_node: Control, was_dragged: bool) -> void:
	if _locked or _current_round.is_empty():
		return
	if is_instance_valid(_app._play_buddy):
		_app._play_buddy.set_excited(false)
		_app._play_buddy.set_drop_target_glow(false)
		_app._play_buddy.look_toward(origin_pos)

	if chosen_id == _current_round["correct_id"]:
		_handle_play_correct(chosen_id, origin_pos, toy_node, was_dragged)
	else:
		_handle_play_wrong(toy_node, chosen_id, false)

func _pick_praise_sticker(combo: int) -> String:
	var is_en := (GameState.lang == "en")
	if combo >= 2:
		return ("%dx COMBO!" % combo) if is_en else ("%d 連勝！" % combo)
	var zh_list := ["好棒！", "答對了！", "太厲害了！", "真聰明！"]
	var en_list := ["YAY!", "GREAT!", "AWESOME!", "SUPER!"]
	var raw: String = en_list[randi() % en_list.size()] if is_en else zh_list[randi() % zh_list.size()]
	return raw if is_en else GameData.fmt_zh(raw, GameState.zh_script)

func _handle_play_correct(correct_id: String, origin_pos: Vector2, toy_node: Control, was_dragged: bool) -> void:
	_locked = true
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()

	if not _question_missed:
		_combo_streak += 1
	else:
		_combo_streak = 0

	if is_instance_valid(_play_tray_row):
		for ch in _play_tray_row.get_children():
			if ch is ToyWidgets.DraggableFeltToy:
				ch.locked = true
				if ch != toy_node:
					ch.fade_away_unchosen()
	if GameState.mode in ["find", "peekaboo"] and is_instance_valid(_play_find_stage):
		for ch in _play_find_stage.get_children():
			if ch != _app._play_buddy and ch != toy_node and ch is Control:
				var ctrl: Control = ch as Control
				ctrl.create_tween().tween_property(ctrl, "modulate:a", 0.30, 0.18)
	if GameState.mode == "find" and GameState.find_flashlight and is_instance_valid(_flashlight_overlay):
		_flashlight_overlay.flash_lights_on()

	var item := GameData.get_item(correct_id)
	var reaction: String = ITEM_REACTION.get(correct_id, "play")
	var buddy_pos: Vector2 = (_app._play_buddy.global_position + _app._play_buddy.size * 0.5) if is_instance_valid(_app._play_buddy) else (_app.get_viewport_rect().size * 0.5)

	# --- FRAME 0 (<16ms!) INSTANT FEEDBACK: SFX + VISUALS + WORD CARD + SPEECH ---
	_app._stage.burst_shockwave(origin_pos, Color("#ffd84d"), 130.0, 5.5)
	_app._stage.burst_stars(origin_pos, 16, Color("#ffe066"))
	AudioMgr.sfx_pick()
	AudioMgr.sfx_sparkle()
	if is_instance_valid(_app._play_buddy):
		_app._play_buddy.look_toward(origin_pos)
		_app._play_buddy.set_excited(true)
		_app._play_buddy.set_drop_target_glow(true)
		_app._play_buddy.play_hop()
	if is_instance_valid(_play_bubble):
		_play_bubble.set_prompt(_app._tp(_current_round["praise_en"], _current_round["praise_zh"]), "praise")

	# Immediate non-overlapping word/praise card (<50ms from tap!) strictly clear of Buddy & bubble!
	GameState.record_vocab_attempt(str(item.get("id", _current_round.get("correct_id", ""))), true, str(_current_round.get("category", GameState.category_id)))
	var avoid_now := get_play_avoid_rects()
	var word_txt: String = _app._tp(item["en"], item["zh"])
	var sticker_fill := Color("#ffd6ec") if _combo_streak >= 2 else Color("#ffe675")
	var sticker_rim := Color("#e86399") if _combo_streak >= 2 else Color("#e08b28")
	var instant_origin := Vector2(origin_pos.x, minf(origin_pos.y - 60.0, 96.0))
	last_feedback_badge = _app._stage.show_floating_badge(instant_origin, word_txt, sticker_fill, sticker_rim, true, true, avoid_now)

	# Fire speech IMMEDIATELY inside tap gesture so iPad Safari starts speaking right as toy arrives!
	AudioMgr.speak_bilingual(_current_round["praise_en"], _current_round["praise_zh"])

	if is_instance_valid(toy_node):
		if toy_node is ToyWidgets.DraggableFeltToy:
			toy_node.modulate.a = 0.0
		elif not (toy_node is FlashlightPeekaboo.FeltHideCover):
			toy_node.visible = false

	var on_land := func():
		if _app._current_screen != "play":
			return
		AudioMgr.sfx_combo(maxi(1, _combo_streak))
		AudioMgr.sfx_star()
		if is_instance_valid(_app._play_buddy):
			_app._play_buddy.set_excited(false)
			_app._play_buddy.set_drop_target_glow(false)
			if reaction == "wear":
				_app._play_buddy.wear_item(item)
				_app._play_buddy.play_celebrate_dance("play")
			elif reaction == "bounce":
				_app._play_buddy.play_celebrate_dance("play")
				var fx_host: Control = _app._stage.get_fx_layer()
				if is_instance_valid(fx_host):
					var ball := ToyWidgets.PhysicsBouncingBall.new()
					ball.setup(item, buddy_pos + Vector2(0, -30.0), _app.get_viewport_rect().size)
					fx_host.add_child(ball)
			elif _combo_streak >= 2 and not (reaction in ["eat", "drink", "wash", "sleep", "hug"]):
				_app._play_buddy.play_combo_hop()
			else:
				_app._play_buddy.play_celebrate_dance(reaction)
		if not (GameState.mode in ["find", "peekaboo"]):
			_set_buddy_feeling("sleepy" if reaction == "sleep" else ("love" if reaction in ["hug", "eat"] else "happy"))

		_app._stage.burst_reaction(buddy_pos, reaction, maxi(1, _combo_streak))
		if _combo_streak >= 2:
			var praise_origin := Vector2(_app.get_viewport_rect().size.x * 0.5, 76.0)
			last_feedback_badge = _app._stage.show_floating_badge(praise_origin, _pick_praise_sticker(_combo_streak), sticker_fill, sticker_rim, true, true, get_play_avoid_rects())

		if GameState.is_adventure_active():
			_adv_turn_idx += 1
			GameState.record_adventure_substep(GameState.adventure_step, _adv_turn_idx)
		elif GameState.mode in ["play", "find", "peekaboo"]:
			var cur_idx := GameState.question_index
			if cur_idx < GameState.results.size():
				GameState.results[cur_idx] = "wrong" if _question_missed else "right"
				if is_instance_valid(_play_garland):
					var slot_pos := _play_garland.get_slot_global_pos(cur_idx)
					var cap_idx: int = cur_idx
					_app._stage.fly_star_to_hud(buddy_pos, slot_pos, func():
						if is_instance_valid(_play_garland):
							_play_garland.set_results(GameState.results, cap_idx)
							_play_garland.pop_star(cap_idx)
						AudioMgr.sfx_star()
					)
		else:
			GameState.practice_total += 1
			if not _question_missed:
				GameState.practice_correct += 1
			if is_instance_valid(_play_practice_lbl):
				_play_practice_lbl.text = str(GameState.practice_correct)
				var jar_panel := _play_practice_lbl.get_parent().get_parent() as Control
				if is_instance_valid(jar_panel):
					jar_panel.pivot_offset = jar_panel.size * 0.5
					var jtw := jar_panel.create_tween()
					jtw.tween_property(jar_panel, "scale", Vector2(1.24, 1.24), 0.12).set_trans(Tween.TRANS_BACK)
					jtw.tween_property(jar_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_ELASTIC)

		_correct_count_session += 1
		var did_love_burst := add_love_heart(1)

		var t := _app.get_tree().create_timer(1.85 if did_love_burst else 1.50)
		t.timeout.connect(func():
			if _app._current_screen != "play":
				return
			if GameState.is_adventure_active():
				if _adv_turn_idx >= _adv_total_turns:
					finish_adventure_current_step()
				elif GameState.mode == "find":
					build_find_round()
				elif GameState.mode == "peekaboo":
					build_peekaboo_round()
				else:
					_build_choice_round()
				return
			var advance_next := func():
				if _app._current_screen != "play":
					return
				if GameState.mode in ["play", "find", "peekaboo"]:
					GameState.question_index += 1
					if GameState.question_index >= GameState.play_questions:
						finish_session()
					elif GameState.mode == "find":
						build_find_round()
					elif GameState.mode == "peekaboo":
						build_peekaboo_round()
					else:
						_build_choice_round()
				else:
					_build_choice_round()

			var answered_now := (GameState.question_index + 1) if (GameState.mode in ["play", "find", "peekaboo"]) else _correct_count_session
			if MicroToys.should_trigger_mid_break(GameState.mode, answered_now, GameState.play_questions) and is_instance_valid(_play_root):
				var t_kind := MicroToys.pick_toy_kind(correct_id, _last_micro_toy_kind)
				_last_micro_toy_kind = t_kind
				_micro_toy_seq += 1
				launch_micro_toy(t_kind, correct_id, advance_next)
			else:
				advance_next.call()
		)

	var already_at_buddy := was_dragged and origin_pos.distance_to(buddy_pos) < 175.0
	_app._stage.fly_item_to_target(item, origin_pos, buddy_pos, on_land, reaction, already_at_buddy)

func _handle_play_wrong(node: Control, tapped_id: String, is_find: bool) -> void:
	_misses += 1
	_question_missed = true
	_combo_streak = 0
	AudioMgr.sfx_boing()
	_app._stage.micro_shake(6.0)

	var tap_center := (node.global_position + node.size * 0.5) if is_instance_valid(node) else (_app.get_viewport_rect().size * 0.5)
	_app._stage.burst_dust_puff(tap_center, Color("#ffe3d4"), 11)
	var oops_txt := "Oops~ ?" if GameState.lang == "en" else GameData.fmt_zh("哎呀~ 再找找！", GameState.zh_script)
	last_feedback_badge = _app._stage.show_floating_badge(tap_center + Vector2(0, -64.0), oops_txt, Color("#fff0e4"), Color("#e89a72"), false, false, get_play_avoid_rects())

	if is_instance_valid(_app._play_buddy):
		_app._play_buddy.play_confused_tilt()
	if is_instance_valid(_play_bubble) and not _current_round.is_empty():
		_play_bubble.set_prompt(_app._tp(_current_round["prompt_en"], _current_round["prompt_zh"]), "oops")
		GameState.record_vocab_attempt(str(_current_round.get("correct_id", "")), false, str(_current_round.get("category", GameState.category_id)))

	if GameState.mode == "peekaboo":
		var tapped := GameData.get_item(tapped_id)
		var want := GameData.get_item(_current_round["correct_id"])
		var wrong_en: String = str(GameData.UI_STRINGS["peekaboo_wrong_fmt"]["en"]) % [tapped["en"], want["en"]]
		var wrong_zh: String = str(GameData.UI_STRINGS["peekaboo_wrong_fmt"]["zh"]) % [tapped["zh"], want["zh"]]
		AudioMgr.speak_bilingual(wrong_en, wrong_zh)
		if is_instance_valid(_play_find_stage):
			var right_cover := _play_find_stage.get_node_or_null("PeekCover_" + str(_current_round["correct_id"]))
			if right_cover is FlashlightPeekaboo.FeltHideCover:
				(right_cover as FlashlightPeekaboo.FeltHideCover).start_hint_rustle()
			if _misses >= 2:
				AudioMgr.sfx_sparkle()
		return

	if node is ToyWidgets.DraggableFeltToy:
		node.play_wrong_wobble()
	else:
		_play_prop_reaction(node, tapped_id)
		if is_instance_valid(node):
			node.create_tween().tween_property(node, "modulate", Color(0.88, 0.85, 0.82, 0.72), 0.24)

	if is_find:
		var tapped := GameData.get_item(tapped_id)
		var want := GameData.get_item(_current_round["correct_id"])
		AudioMgr.speak_bilingual(
			"That's the %s. Find the %s!" % [tapped["en"], want["en"]],
			"那是%s，找%s喔！" % [tapped["zh"], want["zh"]]
		)
	else:
		AudioMgr.speak_bilingual("Try again!", "再試一次喔！")

	var container: Node = _play_find_stage if is_find else _play_tray_row
	var target_name: String = ("Prop_" if is_find else "Toy_") + str(_current_round["correct_id"])
	if is_instance_valid(container):
		var right_node := container.get_node_or_null(target_name) as Control
		if right_node:
			var hint_lvl := 2 if _misses >= 2 else 1
			if hint_lvl >= 2:
				AudioMgr.sfx_sparkle()
				if is_find and GameState.find_flashlight and is_instance_valid(_flashlight_overlay):
					_flashlight_overlay.set_hint_target(right_node.position + right_node.size * 0.5, true)
			if right_node is ToyWidgets.DraggableFeltToy:
				right_node.set_hint_guide(hint_lvl)
			else:
				var art := right_node.find_child("_ItemArt", true, false)
				if art and art.material is ShaderMaterial:
					(art.material as ShaderMaterial).set_shader_parameter("hint_glow", 1.0)
				var spot := right_node.find_child("_FindSpot", true, false)
				if spot is ToyWidgets.ToySpotlightMat:
					(spot as ToyWidgets.ToySpotlightMat).hint_mode = true
					(spot as ToyWidgets.ToySpotlightMat).highlight = true
				if hint_lvl >= 2 and right_node.find_child("_GuidePtr", true, false) == null:
					var ptr := ToyWidgets.GuideStarPointer.new()
					ptr.name = "_GuidePtr"
					ptr.set_anchors_preset(Control.PRESET_TOP_WIDE)
					ptr.offset_top = -38
					ptr.offset_bottom = 12
					ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
					right_node.add_child(ptr)
			if _hint_tween and _hint_tween.is_valid():
				_hint_tween.kill()
			right_node.pivot_offset = right_node.size * 0.5
			_hint_tween = right_node.create_tween().set_loops()
			_hint_tween.tween_property(right_node, "scale", Vector2(1.13, 1.13), 0.38).set_trans(Tween.TRANS_SINE)
			_hint_tween.tween_property(right_node, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_SINE)

func _play_prop_reaction(node: Control, item_id: String) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	if item_id in ["car", "bus", "truck", "taxi", "train", "bike", "plane", "helicopter", "rocket"]:
		var ox := node.position.x
		tw.tween_property(node, "position:x", ox + 26.0, 0.14).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(node, "scale", Vector2(1.14, 0.88), 0.10)
		tw.tween_property(node, "position:x", ox, 0.24).set_trans(Tween.TRANS_BACK)
		tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.20)
	elif item_id in ["flower", "sun", "star", "clock", "carousel"]:
		tw.tween_property(node, "rotation_degrees", 26.0, 0.11)
		tw.parallel().tween_property(node, "scale", Vector2(1.16, 0.86), 0.10)
		tw.tween_property(node, "rotation_degrees", -24.0, 0.13)
		tw.tween_property(node, "rotation_degrees", 0.0, 0.14).set_trans(Tween.TRANS_ELASTIC)
		tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.16)
	else:
		tw.tween_property(node, "scale", Vector2(1.22, 0.78), 0.08).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(node, "rotation_degrees", -13.0, 0.08)
		tw.tween_property(node, "scale", Vector2(0.88, 1.14), 0.09)
		tw.parallel().tween_property(node, "rotation_degrees", 11.0, 0.09)
		tw.tween_property(node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
		tw.parallel().tween_property(node, "rotation_degrees", 0.0, 0.14)

func build_find_round() -> void:
	if GameState.mode == "peekaboo":
		build_peekaboo_round()
		return
	if not is_instance_valid(_play_find_stage):
		return
	_locked = false
	_misses = 0
	_question_missed = false
	clear_tweens(false)

	for ch in _play_find_stage.get_children():
		if ch != _app._play_buddy:
			_play_find_stage.remove_child(ch)
			ch.queue_free()

	var target_id: String = ""
	if GameState.is_adventure_active() and not _adv_find_targets.is_empty():
		target_id = _adv_find_targets[clampi(_adv_turn_idx, 0, _adv_find_targets.size() - 1)]
	else:
		var unused: Array = []
		for pid in _find_active_props:
			if not (pid in _find_used_targets):
				unused.append(pid)
		if unused.is_empty():
			_find_used_targets.clear()
			unused = _find_active_props.duplicate()
		target_id = unused[randi() % unused.size()]
		_find_used_targets.append(target_id)

	var item := GameData.get_item(target_id)
	var prompt_en: String = (str(GameData.UI_STRINGS["flashlight_hint"]["en"]) % item["en"]) if GameState.find_flashlight else ("Find the %s!" % item["en"])
	var prompt_zh: String = (str(GameData.UI_STRINGS["flashlight_hint"]["zh"]) % item["zh"]) if GameState.find_flashlight else ("找一找：%s在哪裡？" % item["zh"])
	_current_round = {
		"id": "find-" + target_id,
		"feeling": "happy",
		"correct_id": target_id,
		"prompt_en": prompt_en,
		"prompt_zh": prompt_zh,
		"praise_en": "Yes! You found the %s!" % item["en"],
		"praise_zh": "找到了！是%s！好棒！" % item["zh"],
		"word_en": item["en"],
		"word_zh": item["zh"],
	}
	update_prompt_text()

	var scene_anchors: Dictionary = FIND_ITEM_ANCHORS.get(GameState.scene_id, FIND_ITEM_ANCHORS["home"])
	var stage_sz := _play_find_stage.size
	if stage_sz.x < 100.0:
		stage_sz = Vector2(_app.get_viewport_rect().size.x - 32.0, _app.get_viewport_rect().size.y - 190.0)

	var n_props := _find_active_props.size()
	var prop_px := 134 if n_props <= 4 else (118 if n_props <= 6 else 104)
	match _app._layout_profile:
		"phone_port":
			prop_px = 122 if n_props <= 4 else (108 if n_props <= 6 else 96)
		"ipad_port":
			prop_px = 138 if n_props <= 4 else (122 if n_props <= 6 else 110)
		"phone_land":
			prop_px = 114 if n_props <= 4 else (102 if n_props <= 6 else 90)

	var target_center := Vector2(-999.0, -999.0)
	for i in range(n_props):
		var pid: String = _find_active_props[i]
		var pit := GameData.get_item(pid)
		var norm_pt: Vector2 = scene_anchors.get(pid, Vector2(0.5, 0.6))
		var pos := Vector2(norm_pt.x * stage_sz.x - prop_px * 0.5, norm_pt.y * stage_sz.y - prop_px * 0.5)
		if _app._layout_profile != "desktop":
			pos.x = clampf(pos.x, 4.0, maxf(4.0, stage_sz.x - float(prop_px) - 4.0))
			pos.y = clampf(pos.y, 6.0, maxf(6.0, stage_sz.y - float(prop_px) - 6.0))
			if _app._is_phone_port() and pos.x < 98.0 and pos.y < 98.0:
				pos.x = minf(maxf(4.0, stage_sz.x - float(prop_px) - 4.0), 98.0)
		if pid == target_id:
			target_center = pos + Vector2(float(prop_px), float(prop_px)) * 0.5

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

		var spot := ToyWidgets.ToySpotlightMat.new()
		spot.name = "_FindSpot"
		spot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(spot)

		var sh := FeltPuppets.GroundShadow.new()
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sh.configure(0.90, 0.80, 0.25)
		sh.set_surface_tone(_app._stage.get_surface_tone_for_scene("room_" + GameState.scene_id))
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

		var captured_id: String = pid
		var cap_btn: Button = btn
		var cap_spot: ToyWidgets.ToySpotlightMat = spot
		var cap_sh: FeltPuppets.GroundShadow = sh
		btn.mouse_entered.connect(func():
			if _locked or not is_instance_valid(cap_btn):
				return
			cap_spot.highlight = true
			cap_sh.set_dynamic(0.92, 0.46)
			AudioMgr.sfx_hover()
			var cpos := cap_btn.global_position + cap_btn.size * 0.5
			if is_instance_valid(_app._play_buddy):
				_app._play_buddy.look_toward(cpos)
			_app._stage.emit_drag_sparkle(cpos + Vector2(0, -14.0), Color("#ffe066"))
			var htw := cap_btn.create_tween()
			htw.tween_property(cap_btn, "scale", Vector2(1.14, 1.14), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
		btn.mouse_exited.connect(func():
			if not is_instance_valid(cap_btn):
				return
			if not cap_spot.hint_mode:
				cap_spot.highlight = false
			cap_sh.set_dynamic(1.0, 0.0)
			if not _locked:
				cap_btn.create_tween().tween_property(cap_btn, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_SINE)
		)
		btn.pressed.connect(func():
			if _locked or _current_round.is_empty():
				return
			if captured_id == _current_round["correct_id"]:
				_handle_play_correct(captured_id, cap_btn.global_position + cap_btn.size * 0.5, cap_btn, false)
			else:
				_handle_play_wrong(cap_btn, captured_id, true)
		)
		_play_find_stage.add_child(btn)

		btn.scale = Vector2(0.4, 0.4)
		var pop := btn.create_tween()
		pop.tween_interval(float(i) * 0.05)
		pop.tween_property(btn, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		var base_y := btn.position.y
		var bob := btn.create_tween().set_loops()
		bob.tween_interval(float(i % 4) * 0.18)
		bob.tween_property(btn, "position:y", base_y - 5.0, 1.15).set_trans(Tween.TRANS_SINE)
		bob.tween_property(btn, "position:y", base_y + 3.0, 1.15).set_trans(Tween.TRANS_SINE)
		_find_bob_tweens.append(bob)

	if GameState.find_flashlight and is_instance_valid(_flashlight_overlay):
		_flashlight_overlay.reset_for_new_round(target_center)

	speak_current_prompt()

func build_peekaboo_round() -> void:
	if not is_instance_valid(_play_find_stage):
		return
	_locked = false
	_misses = 0
	_question_missed = false
	clear_tweens(false)

	for ch in _play_find_stage.get_children():
		if ch != _app._play_buddy:
			_play_find_stage.remove_child(ch)
			ch.queue_free()

	var sc := GameData.get_find_scene(GameState.scene_id)
	if _find_active_props.is_empty():
		var all_props: Array = sc["props"].duplicate()
		all_props.shuffle()
		_find_active_props = all_props

	var target_id: String = ""
	if GameState.is_adventure_active() and not _adv_find_targets.is_empty():
		target_id = _adv_find_targets[clampi(_adv_turn_idx, 0, _adv_find_targets.size() - 1)]
	else:
		var unused: Array = []
		for pid in _find_active_props:
			if not (pid in _find_used_targets):
				unused.append(pid)
		if unused.is_empty():
			_find_used_targets.clear()
			unused = _find_active_props.duplicate()
		target_id = unused[randi() % unused.size()]
		_find_used_targets.append(target_id)

	var n_covers := FlashlightPeekaboo.peek_count_for_level(GameState.level)
	var cover_ids: Array = [target_id]
	var others: Array = sc["props"].duplicate()
	others.shuffle()
	for oid in others:
		if cover_ids.size() >= n_covers:
			break
		if oid != target_id and not (oid in cover_ids):
			cover_ids.append(oid)
	cover_ids.shuffle()

	var item := GameData.get_item(target_id)
	_current_round = {
		"id": "peekaboo-" + target_id,
		"feeling": "happy",
		"correct_id": target_id,
		"prompt_en": str(GameData.UI_STRINGS["peekaboo_prompt_fmt"]["en"]) % item["en"],
		"prompt_zh": str(GameData.UI_STRINGS["peekaboo_prompt_fmt"]["zh"]) % item["zh"],
		"praise_en": str(GameData.UI_STRINGS["peekaboo_praise_fmt"]["en"]) % item["en"],
		"praise_zh": str(GameData.UI_STRINGS["peekaboo_praise_fmt"]["zh"]) % item["zh"],
		"word_en": item["en"],
		"word_zh": item["zh"],
	}
	update_prompt_text()

	var stage_sz := _play_find_stage.size
	if stage_sz.x < 100.0 or stage_sz.y < 100.0:
		var vp_sz := _app.get_viewport_rect().size
		if vp_sz.x < 100.0 or vp_sz.y < 100.0:
			vp_sz = Vector2(1024.0, 768.0)
		stage_sz = Vector2(vp_sz.x - 32.0, vp_sz.y - 190.0)

	var fallback_buddy_sz := 92.0 if _app._is_phone_port() else (96.0 if _app._layout_profile == "phone_land" else 114.0)
	var buddy_ctrl := _app._play_buddy as Control
	var buddy_bottom: float = (buddy_ctrl.position.y + buddy_ctrl.size.y) if (is_instance_valid(buddy_ctrl) and buddy_ctrl.size.y > 20.0) else (4.0 + fallback_buddy_sz)
	var safe_top := maxf(108.0, buddy_bottom + 8.0)

	var is_port: bool = _app._is_portrait()
	var cover_style := FlashlightPeekaboo.cover_style_for_room(GameState.scene_id)
	var cover_w := 180.0
	var cover_h := 198.0
	var gap_x := 22.0
	var gap_y := 18.0
	var cols := n_covers
	var rows := 1

	if is_port:
		cols = 2
		rows = 1 if n_covers <= 2 else 2
		gap_x = 16.0 if _app._is_phone_port() else 24.0
		gap_y = 14.0 if _app._is_phone_port() else 20.0
		var max_w := (stage_sz.x - 32.0 - gap_x * float(cols - 1)) / float(cols)
		var max_h := (stage_sz.y - safe_top - 16.0 - gap_y * float(rows - 1)) / float(rows)
		cover_w = clampf(minf(max_w, max_h * 0.88), 104.0, 210.0)
		cover_h = cover_w * 1.10
	else:
		gap_x = 16.0 if _app._layout_profile == "phone_land" else 24.0
		var max_w := (stage_sz.x - 36.0 - gap_x * float(n_covers - 1)) / float(n_covers)
		var max_h := stage_sz.y - safe_top - 16.0
		cover_w = clampf(minf(max_w, max_h * 0.88), 104.0, 210.0)
		cover_h = cover_w * 1.10

	var total_h := float(rows) * cover_h + float(rows - 1) * gap_y
	var start_y := safe_top + maxf(0.0, (stage_sz.y - safe_top - total_h) * 0.45)

	for idx in range(cover_ids.size()):
		var pid: String = cover_ids[idx]
		var pit := GameData.get_item(pid)
		var r := (idx / cols) if is_port else 0
		var c := (idx % cols) if is_port else idx
		var items_in_row := mini(cols, cover_ids.size() - r * cols) if is_port else cover_ids.size()
		var row_w := float(items_in_row) * cover_w + float(items_in_row - 1) * gap_x
		var row_x := (stage_sz.x - row_w) * 0.5
		var pos := Vector2(row_x + float(c) * (cover_w + gap_x), start_y + float(r) * (cover_h + gap_y))

		var cover := FlashlightPeekaboo.FeltHideCover.new()
		cover.name = "PeekCover_" + pid
		cover.setup(pit, cover_style, idx, GameState.level, Vector2(cover_w, cover_h))
		cover.position = pos
		cover.cover_tapped.connect(func(tapped_id: String, cover_node: Control):
			if _locked or _current_round.is_empty():
				return
			if tapped_id == _current_round["correct_id"]:
				if cover_node is FlashlightPeekaboo.FeltHideCover:
					(cover_node as FlashlightPeekaboo.FeltHideCover).play_reveal_open()
				_handle_play_correct(tapped_id, cover_node.global_position + cover_node.size * 0.5, cover_node, false)
			else:
				if cover_node is FlashlightPeekaboo.FeltHideCover:
					(cover_node as FlashlightPeekaboo.FeltHideCover).play_wrong_peek()
				_handle_play_wrong(cover_node, tapped_id, true)
		)
		_play_find_stage.add_child(cover)

		cover.scale = Vector2(0.42, 0.42)
		var pop := cover.create_tween()
		pop.tween_interval(float(idx) * 0.06)
		pop.tween_property(cover, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	speak_current_prompt()

func update_prompt_text() -> void:
	if not is_instance_valid(_play_bubble) or _current_round.is_empty():
		return
	_play_bubble.set_prompt(_app._tp(_current_round["prompt_en"], _current_round["prompt_zh"]))

func speak_current_prompt() -> void:
	if _current_round.is_empty():
		return
	AudioMgr.speak_bilingual(
		_current_round.get("prompt_en", ""),
		_current_round.get("prompt_zh", ""),
		_current_round.get("word_en", ""),
		_current_round.get("word_zh", "")
	)

func on_tap_play_buddy() -> void:
	# Instant (<16ms!) playful hop + particles + non-overlapping buddy name badge!
	AudioMgr.sfx_pick()
	var ani := GameData.get_animal(GameState.animal_id)
	if is_instance_valid(_app._play_buddy):
		_app._play_buddy.play_hop()
		var brect: Rect2 = _app._play_buddy.get_global_rect()
		var bpos: Vector2 = brect.get_center()
		_app._stage.burst_hearts(bpos, 8)
		_app._stage.burst_stars(bpos, 12, Color("#ffe066"))
		var badge_origin := Vector2(bpos.x, brect.position.y - 40.0)
		last_feedback_badge = _app._stage.show_floating_badge(badge_origin, _app._tp(ani["en"], ani["zh"]), Color("#fff4c4"), UIFactory.COL_ORANGE, false, true, get_play_avoid_rects())
	AudioMgr.speak_bilingual("Yay! %s loves you!" % ani["en"], "%s最喜歡你了！" % ani["zh"])
	var now_ms := Time.get_ticks_msec()
	if not _locked and (now_ms - _last_pet_heart_ms >= 1400):
		_last_pet_heart_ms = now_ms
		add_love_heart(1)

func add_love_heart(amount: int = 1) -> bool:
	_love_hearts = clampi(_love_hearts + amount, 0, BuddyMagic.MAX_HEARTS)
	if is_instance_valid(_love_meter):
		_love_meter.set_hearts(_love_hearts, true)
	if _love_hearts >= BuddyMagic.MAX_HEARTS:
		trigger_love_burst()
		return true
	return false

func trigger_love_burst() -> void:
	# 3-Heart Love Meter triggers your Buddy's unique Signature Trick!
	# (Friend Cameos appear spontaneously at randomized times & edges via tick_ambient_cameo!)
	BuddyMagic.play_signature_trick(_app, GameState.animal_id, _app._play_buddy, get_play_avoid_rects())
	if is_instance_valid(_play_root):
		var rt := Timer.new()
		rt.one_shot = true
		rt.wait_time = 0.65
		rt.autostart = true
		rt.timeout.connect(func():
			_love_hearts = 0
			if is_instance_valid(_love_meter):
				_love_meter.set_hearts(0, false)
			rt.queue_free()
		)
		_play_root.add_child(rt)
	else:
		_love_hearts = 0

func spawn_random_cameo(side_override: String = "") -> BuddyMagic.FriendCameo:
	if not is_instance_valid(_play_root):
		return null
	if is_instance_valid(_active_cameo):
		_active_cameo.dismiss()
		_active_cameo = null
	_active_cameo = BuddyMagic.spawn_friend_cameo(_app, _play_root, _last_cameo_friend_id, side_override)
	if is_instance_valid(_active_cameo):
		_last_cameo_friend_id = _active_cameo.friend_id
		_active_cameo.friend_tapped.connect(func(fid: String):
			var f_ani := GameData.get_animal(fid)
			AudioMgr.speak_bilingual("Hi! I'm %s!" % f_ani["en"], "哈囉！我是%s！" % f_ani["zh"])
		)
	return _active_cameo

func tick_ambient_cameo(delta: float) -> void:
	if _app._current_screen != "play" or _locked:
		return
	if not is_instance_valid(_play_root) or is_instance_valid(_active_micro_toy) or is_instance_valid(_active_cameo):
		return
	if is_instance_valid(_app._modal_layer) and _app._modal_layer.visible:
		return
	_next_cameo_timer -= delta
	if _next_cameo_timer <= 0.0:
		_next_cameo_timer = randf_range(14.0, 28.0)
		spawn_random_cameo()

func launch_micro_toy(kind: String, veh_id: String, on_done: Callable) -> MicroToys.MicroToyOverlay:
	if not is_instance_valid(_play_root):
		on_done.call()
		return null
	if is_instance_valid(_active_micro_toy):
		_active_micro_toy.dismiss()
	var hdr_key := MicroToys.title_key_for(kind)
	var actions := {
		"horn": _app._t("micro_horn_btn"),
		"pump": _app._t("micro_pump_btn"),
		"knock": _app._t("micro_knock_btn"),
	}
	var overlay := MicroToys.MicroToyOverlay.new()
	overlay.configure(kind, _app._stage, _app._play_buddy, _app._t(hdr_key), _app._t("micro_yay"), veh_id, actions)
	overlay.completed.connect(func():
		if _active_micro_toy == overlay:
			_active_micro_toy = null
		on_done.call()
	)
	_active_micro_toy = overlay
	_play_root.add_child(overlay)
	var hdr_en := GameData.t(hdr_key, "en", GameState.zh_script)
	var hdr_zh := GameData.t(hdr_key, "zh", GameState.zh_script)
	AudioMgr.speak_bilingual(hdr_en, hdr_zh)
	return overlay

func finish_session(use_wipe: bool = true) -> void:
	var rights := 0
	for r in GameState.results:
		if r == "right":
			rights += 1
	GameState.bump_streak()
	GameState.record_completed_round()
	GameState.try_prepare_reward_choices(rights)
	_app.show_screen("celebrate", use_wipe)


class FeltSeatMat extends Control:
	# Needle-felted wool-plush floor seat mat under Buddy!
	var _tex: TextureRect

	func _ready() -> void:
		_tex = TextureRect.new()
		_tex.name = "SeatMatTex"
		_tex.texture = UIFactory.load_tex("res://assets/felt/ui/seat_mat.png")
		_tex.material = UIFactory.make_plush_item_mat()
		_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tex.anchor_left = 0.02
		_tex.anchor_right = 0.98
		_tex.anchor_top = 0.72
		_tex.anchor_bottom = 1.0
		_tex.offset_left = 0
		_tex.offset_right = 0
		_tex.offset_top = 0
		_tex.offset_bottom = 0
		add_child(_tex)
