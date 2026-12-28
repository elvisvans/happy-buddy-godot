class_name MicroToys
extends RefCounted

# 6 Unified Studio Wool-Felt Micro-Toys — Mid-Session Joy Break (After 5 Questions!)
# All 6 live inside the SAME stitched cream wool-felt Storybook Toy Stage Card (consistent with Wardrobe & Playboard!):
#   1. "bubbles"    — Pop 5 glossy pastel soap bubbles cradling real needle-felted wool charms!
#   2. "balloon"    — Tap balloon or stitched wool pump 4 times to inflate & POP into stars!
#   3. "horn"       — Honk the stitched golden horn 3 times to rev & zoom a wool vehicle across the track!
#   4. "xylophone"  — Tap 5 colorful stitched pastel wool xylophone keys (Do Re Mi Fa Sol marimba chimes)!
#   5. "peekbox"    — Knock 3 times on a bouncing wool gift box to pop out a surprise needle-felted animal!
#   6. "star_catch" — Tap 5 floating needle-felted wool sky charms (stars, sun, rainbow, moon, flower)!

const ALL_TOY_KINDS: Array[String] = ["bubbles", "balloon", "horn", "xylophone", "peekbox", "star_catch"]

const BUBBLE_ITEMS := ["soap", "brush", "water", "milk", "juice", "cup", "rain", "snow", "fish"]
const HORN_ITEMS := ["car", "bus", "truck", "taxi", "train", "bike", "plane", "helicopter", "rocket", "ship"]
const BALLOON_ITEMS := ["ball", "ball-beach", "toy", "cake", "gift"]
const STAR_ITEMS := ["sun", "moon", "star", "rainbow", "cloud", "flower"]
const DEFAULT_VEHICLES := ["car", "bus", "train", "rocket", "plane", "truck"]
const PEEKBOX_ANIMALS := ["ani-panda", "ani-fox", "ani-owl", "ani-lion", "ani-frog", "ani-penguin", "ani-koala"]

# Trigger once at midpoint after 5 questions in Daily Play / Find It / Peek-a-Boo (and every 5 correct answers in endless Practice!)
static func should_trigger_mid_break(mode: String, answered_count: int, total_questions: int) -> bool:
	if mode in ["play", "find", "peekaboo"]:
		return answered_count == 5 and answered_count < total_questions
	if mode == "practice":
		return answered_count > 0 and (answered_count % 5 == 0)
	return false

static func title_key_for(kind: String) -> String:
	match kind:
		"balloon": return "micro_balloon_title"
		"horn": return "micro_horn_title"
		"xylophone": return "micro_xylo_title"
		"peekbox": return "micro_peekbox_title"
		"star_catch": return "micro_stars_title"
		_: return "micro_bubbles_title"

static func pick_toy_kind(correct_id: String, last_kind: String = "") -> String:
	var contextual := ""
	if correct_id in BUBBLE_ITEMS:
		contextual = "bubbles"
	elif correct_id in HORN_ITEMS:
		contextual = "horn"
	elif correct_id in BALLOON_ITEMS:
		contextual = "balloon"
	elif correct_id in STAR_ITEMS:
		contextual = "star_catch"

	if contextual != "" and contextual != last_kind and randf() < 0.48:
		return contextual

	var pool: Array[String] = []
	for k in ALL_TOY_KINDS:
		if k != last_kind:
			pool.append(k)
	if pool.is_empty():
		return ALL_TOY_KINDS[0]
	return pool[randi() % pool.size()]


class MicroToyOverlay extends Control:
	signal completed

	var toy_kind: String = "bubbles"
	var vehicle_id: String = "car"
	var header_text: String = ""
	var yay_text: String = ""
	var action_texts: Dictionary = {}
	var target_taps: int = 5
	var current_taps: int = 0
	var interactive_buttons: Array[Button] = []

	var _stage: FeltStage
	var _buddy: FeltPuppets.FeltBuddy
	var _mini_buddy: FeltPuppets.FeltBuddy
	var _done: bool = false
	var _stage_area: Control
	var _dots_row: HBoxContainer
	var _dot_nodes: Array[TextureRect] = []
	var _board: PanelContainer

	func configure(kind: String, stage_ref: FeltStage, buddy_ref: FeltPuppets.FeltBuddy, hdr: String, yay: String, veh_id: String = "car", p_actions: Dictionary = {}) -> void:
		toy_kind = kind if kind in ALL_TOY_KINDS else "bubbles"
		_stage = stage_ref
		_buddy = buddy_ref
		header_text = hdr
		yay_text = yay
		action_texts = p_actions
		vehicle_id = veh_id if veh_id in HORN_ITEMS else DEFAULT_VEHICLES[randi() % DEFAULT_VEHICLES.size()]

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 45
		mouse_filter = Control.MOUSE_FILTER_STOP

		# Unified Storybook Dimmed Backdrop (extends cleanly edge-to-edge across outer margins!)
		var veil := ColorRect.new()
		veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		veil.offset_left = -64
		veil.offset_right = 64
		veil.offset_top = -64
		veil.offset_bottom = 64
		veil.color = Color(0.20, 0.14, 0.11, 0.48)
		veil.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(veil)

		var vp := get_viewport_rect().size
		if vp.x < 100.0 or vp.y < 100.0:
			vp = Vector2(1024.0, 768.0)
		var is_narrow := vp.x < 600.0

		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(center)

		# Unified Stitched Cream Wool-Felt Toy Stage Card!
		var board_w := minf(760.0, vp.x - (20.0 if is_narrow else 48.0))
		var board_h := minf(520.0 if not is_narrow else 560.0, vp.y - (36.0 if is_narrow else 52.0))
		_board = PanelContainer.new()
		_board.name = "MicroToyBoard"
		_board.custom_minimum_size = Vector2(board_w, board_h)
		_board.pivot_offset = Vector2(board_w * 0.5, board_h * 0.5)
		_board.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fcf4e6"), 34, 4, Color("#cf9e6e"), 10, 14 if is_narrow else 20, 12 if is_narrow else 16, 8))
		UIFactory.add_stitch_to_panel(_board, Color("#fcf4e6"), 34)
		center.add_child(_board)

		var root_vb := VBoxContainer.new()
		root_vb.add_theme_constant_override("separation", 10)
		root_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_board.add_child(root_vb)

		# --- HEADER ROW: CHEERING DRESSED-UP MINI BUDDY + TITLE + WOOL STAR PIPS ---
		var hdr_hb := HBoxContainer.new()
		hdr_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hdr_hb.add_theme_constant_override("separation", 12)
		hdr_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root_vb.add_child(hdr_hb)

		var mini_sz := 62 if is_narrow else 74
		var mini_wrap := Control.new()
		mini_wrap.custom_minimum_size = Vector2(mini_sz, mini_sz)
		mini_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_hb.add_child(mini_wrap)

		_mini_buddy = FeltPuppets.FeltBuddy.new()
		_mini_buddy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_mini_buddy.setup(GameState.animal_id, "happy", true, false, "wood")
		_mini_buddy.set_dance_mode(true)
		mini_wrap.add_child(_mini_buddy)

		var hdr_vb := VBoxContainer.new()
		hdr_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		hdr_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr_vb.add_theme_constant_override("separation", 6)
		hdr_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_hb.add_child(hdr_vb)

		var hdr_lbl := UIFactory.make_label(header_text, 20 if is_narrow else 25, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		hdr_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_vb.add_child(hdr_lbl)

		_dots_row = HBoxContainer.new()
		_dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_dots_row.add_theme_constant_override("separation", 8)
		_dots_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_vb.add_child(_dots_row)

		# Symmetrical right spacer so title & wool stars sit dead-center inside the board!
		var right_bal := Control.new()
		right_bal.custom_minimum_size = Vector2(mini_sz, mini_sz)
		right_bal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_hb.add_child(right_bal)

		# --- INNER COZY STITCHED WOOL-FELT PLAY MAT ---
		var mat_bg := Color("#e9f4fa") if toy_kind in ["bubbles", "star_catch"] else Color("#f7ecd9")
		var mat_rim := Color("#a8cee3") if toy_kind in ["bubbles", "star_catch"] else Color("#dfc19a")
		var play_mat := PanelContainer.new()
		play_mat.size_flags_vertical = Control.SIZE_EXPAND_FILL
		play_mat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		play_mat.add_theme_stylebox_override("panel", UIFactory.make_box(mat_bg, 26, 3, mat_rim, 4, 12, 12, 4))
		UIFactory.add_stitch_to_panel(play_mat, mat_bg, 26)
		root_vb.add_child(play_mat)

		_stage_area = Control.new()
		_stage_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_stage_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_stage_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
		play_mat.add_child(_stage_area)

		var est_area := Vector2(maxf(280.0, board_w - 64.0), maxf(240.0, board_h - 150.0))
		match toy_kind:
			"balloon":
				target_taps = 4
				_build_progress_stars(target_taps)
				_build_balloon_toy(est_area)
			"horn":
				target_taps = 3
				_build_progress_stars(target_taps)
				_build_horn_toy(est_area)
			"xylophone":
				target_taps = 5
				_build_progress_stars(target_taps)
				_build_xylophone_toy(est_area)
			"peekbox":
				target_taps = 3
				_build_progress_stars(target_taps)
				_build_peekbox_toy(est_area)
			"star_catch":
				target_taps = 5
				_build_progress_stars(target_taps)
				_build_star_catch_toy(est_area)
			_:
				target_taps = 5
				_build_progress_stars(target_taps)
				_build_bubbles_toy(est_area)

		# Safety auto-finish timer (9.0s, tied to node lifecycle via Timer child so zero freed-lambda warnings!)
		var auto_t := Timer.new()
		auto_t.one_shot = true
		auto_t.wait_time = 9.0
		auto_t.autostart = true
		auto_t.timeout.connect(func():
			if not _done:
				_finish_toy(false)
		)
		add_child(auto_t)

		# Cozy spring entrance
		modulate.a = 0.0
		_board.scale = Vector2(0.86, 0.86)
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 1.0, 0.16)
		tw.parallel().tween_property(_board, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _hop_buddies() -> void:
		if is_instance_valid(_mini_buddy):
			_mini_buddy.play_hop()
		if is_instance_valid(_buddy):
			_buddy.play_hop()

	func _build_progress_stars(n: int) -> void:
		_dot_nodes.clear()
		for _i in range(n):
			var st := UIFactory.make_tex_rect("res://assets/felt/ui/star.png", Vector2(26, 26))
			st.pivot_offset = Vector2(13, 13)
			st.modulate = Color(0.82, 0.76, 0.68, 0.38)
			_dots_row.add_child(st)
			_dot_nodes.append(st)

	func _light_progress_dot(idx: int) -> void:
		if idx < 0 or idx >= _dot_nodes.size():
			return
		var st := _dot_nodes[idx]
		if not is_instance_valid(st):
			return
		st.modulate = Color(1.0, 1.0, 1.0, 1.0)
		var tw := st.create_tween()
		tw.tween_property(st, "scale", Vector2(1.48, 1.48), 0.10).set_trans(Tween.TRANS_BACK)
		tw.tween_property(st, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)

	# --- MICRO-TOY 1: WOOL-CHARM PASTEL BUBBLE POP ---
	func _build_bubbles_toy(area: Vector2) -> void:
		var cols := [
			Color("#ff9ec4"), Color("#8cd9ff"), Color("#ffe066"),
			Color("#9ee8b5"), Color("#cfb4ff"),
		]
		var charms := [
			"res://assets/felt/items/star-item.png",
			"res://assets/felt/items/love.png",
			"res://assets/felt/items/flower.png",
			"res://assets/felt/items/sun.png",
			"res://assets/felt/items/rainbow.png",
		]
		var norm_pts := [
			Vector2(0.20, 0.30), Vector2(0.50, 0.24), Vector2(0.80, 0.32),
			Vector2(0.32, 0.70), Vector2(0.68, 0.68),
		]
		var bub_sz := clampf(minf(area.x, area.y) * 0.34, 88.0, 124.0)
		for i in range(target_taps):
			var b := BubbleButton.new()
			b.bubble_color = cols[i % cols.size()]
			b.charm_tex = UIFactory.load_tex(charms[i % charms.size()])
			b.size = Vector2(bub_sz, bub_sz)
			b.custom_minimum_size = Vector2(bub_sz, bub_sz)
			b.pivot_offset = Vector2(bub_sz * 0.5, bub_sz * 0.5)
			var pt: Vector2 = norm_pts[i]
			var px := clampf(pt.x * area.x - bub_sz * 0.5, 10.0, maxf(10.0, area.x - bub_sz - 10.0))
			var py := clampf(pt.y * area.y - bub_sz * 0.5, 8.0, maxf(8.0, area.y - bub_sz - 8.0))
			b.position = Vector2(px, py)
			var cap_b: BubbleButton = b
			var cap_col: Color = cols[i % cols.size()]
			b.pressed.connect(func():
				if _done or cap_b.popped:
					return
				cap_b.popped = true
				cap_b.disabled = true
				var cpos := cap_b.global_position + cap_b.size * 0.5
				AudioMgr.sfx_pop(current_taps)
				if is_instance_valid(_stage):
					_stage.burst_shockwave(cpos, cap_col, 95.0, 4.5)
					_stage.burst_bubbles(cpos, 10)
					_stage.burst_stars(cpos, 12, Color("#ffe066"))
				_hop_buddies()
				_light_progress_dot(current_taps)
				current_taps += 1
				var ptw := cap_b.create_tween()
				ptw.tween_property(cap_b, "scale", Vector2(1.40, 1.40), 0.08).set_trans(Tween.TRANS_QUAD)
				ptw.parallel().tween_property(cap_b, "modulate:a", 0.0, 0.12)
				ptw.finished.connect(cap_b.hide)
				if current_taps >= target_taps:
					_finish_toy(true)
			)
			_stage_area.add_child(b)
			interactive_buttons.append(b)

			b.scale = Vector2(0.25, 0.25)
			var in_tw := b.create_tween()
			in_tw.tween_interval(float(i) * 0.05)
			in_tw.tween_property(b, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			var bob := b.create_tween().set_loops()
			bob.tween_interval(float(i) * 0.14)
			bob.tween_property(b, "position:y", py - 10.0, 0.95).set_trans(Tween.TRANS_SINE)
			bob.tween_property(b, "position:y", py + 8.0, 0.95).set_trans(Tween.TRANS_SINE)

	# --- MICRO-TOY 2: STITCHED WOOL BALLOON + PUMP ---
	func _build_balloon_toy(area: Vector2) -> void:
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 10)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage_area.add_child(vb)

		var cc := CenterContainer.new()
		cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(cc)

		var bal := WoolBalloonButton.new()
		var base_dim := 132.0 if area.x >= 500.0 else 112.0
		bal.custom_minimum_size = Vector2(base_dim, base_dim * 1.18)
		bal.size = bal.custom_minimum_size
		bal.pivot_offset = bal.size * 0.5
		var palette := [Color("#f78ca8"), Color("#ffbe55"), Color("#6fd2ff"), Color("#b89cf8")]
		bal.balloon_color = palette[randi() % palette.size()]
		cc.add_child(bal)

		var pump_cc := CenterContainer.new()
		pump_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(pump_cc)
		var pump_txt: String = str(action_texts.get("pump", "Pump!"))
		var pump_btn := UIFactory.make_pill_button(pump_txt, UIFactory.COL_PINK, "res://assets/ui/sparkles.svg", 20, 56)
		pump_btn.custom_minimum_size = Vector2(190, 56)
		pump_cc.add_child(pump_btn)

		interactive_buttons.append(bal)
		interactive_buttons.append(pump_btn)

		var do_pump := func():
			if _done:
				return
			var cpos := bal.global_position + bal.size * 0.5
			_light_progress_dot(current_taps)
			current_taps += 1
			_hop_buddies()
			if current_taps < target_taps:
				AudioMgr.sfx_inflate(current_taps)
				var sc := 1.0 + float(current_taps) * 0.22
				var itw := bal.create_tween()
				itw.tween_property(bal, "scale", Vector2(sc * 1.14, sc * 0.90), 0.08).set_trans(Tween.TRANS_QUAD)
				itw.tween_property(bal, "scale", Vector2(sc, sc), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if is_instance_valid(_stage):
					_stage.burst_stars(cpos, 8, Color("#ffe066"))
					_stage.burst_dust_puff(cpos + Vector2(0, bal.size.y * 0.30), Color("#fffaf0"), 6)
			else:
				bal.disabled = true
				pump_btn.disabled = true
				AudioMgr.sfx_pop(5)
				AudioMgr.sfx_celebrate()
				if is_instance_valid(_stage):
					_stage.punch_zoom(0.06)
					_stage.burst_sunburst(cpos, Color("#ffe166"), 170.0)
					_stage.burst_shockwave(cpos, bal.balloon_color, 180.0, 6.0)
					_stage.burst_stars(cpos, 26, Color("#ffe066"))
					_stage.burst_hearts(cpos, 16)
				var ptw := bal.create_tween()
				ptw.tween_property(bal, "scale", Vector2(2.0, 2.0), 0.09)
				ptw.parallel().tween_property(bal, "modulate:a", 0.0, 0.11)
				_finish_toy(true)

		bal.pressed.connect(do_pump)
		pump_btn.pressed.connect(do_pump)

		bal.scale = Vector2(0.4, 0.4)
		bal.create_tween().tween_property(bal, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# --- MICRO-TOY 3: HONK THE HORN & WOOL VEHICLE PARADE ---
	func _build_horn_toy(area: Vector2) -> void:
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 16)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage_area.add_child(vb)

		var road_wrap := Control.new()
		road_wrap.custom_minimum_size = Vector2(0, 148)
		road_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		road_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(road_wrap)

		var road_strip := PanelContainer.new()
		road_strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		road_strip.offset_left = 18
		road_strip.offset_right = -18
		road_strip.offset_top = -34
		road_strip.offset_bottom = -6
		road_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		road_strip.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#e8d3b5"), 14, 2, Color("#c79d6c"), 3, 8, 4, 3))
		UIFactory.add_stitch_to_panel(road_strip, Color("#f2e1c7"), 14)
		road_wrap.add_child(road_strip)

		var veh_item := GameData.get_item(vehicle_id)
		var veh_holder := CenterContainer.new()
		veh_holder.size = Vector2(142, 128)
		veh_holder.pivot_offset = Vector2(71, 78)
		veh_holder.position = Vector2(area.x * 0.5 - 71.0, 2.0)
		veh_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veh_holder.add_child(UIFactory.make_item_visual(veh_item, 122))
		road_wrap.add_child(veh_holder)

		var horn_cc := CenterContainer.new()
		horn_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(horn_cc)

		var horn_txt: String = str(action_texts.get("horn", "HONK!"))
		var horn_btn := UIFactory.make_pill_button(horn_txt, Color("#ffe166"), "res://assets/ui/sparkles.svg", 22, 62)
		horn_btn.custom_minimum_size = Vector2(210, 62)
		horn_cc.add_child(horn_btn)
		interactive_buttons.append(horn_btn)

		horn_btn.pressed.connect(func():
			if _done:
				return
			AudioMgr.sfx_honk()
			_light_progress_dot(current_taps)
			current_taps += 1
			var vpos := veh_holder.global_position + veh_holder.size * 0.5
			_hop_buddies()
			if current_taps < target_taps:
				if is_instance_valid(_stage):
					_stage.burst_dust_puff(vpos + Vector2(-46.0, 24.0), Color("#fffaf0"), 10)
					_stage.burst_stars(vpos, 10, Color("#ffe066"))
				var rtw := veh_holder.create_tween()
				rtw.tween_property(veh_holder, "scale", Vector2(1.22, 0.84), 0.08)
				rtw.parallel().tween_property(veh_holder, "rotation_degrees", -8.0, 0.08)
				rtw.tween_property(veh_holder, "scale", Vector2(0.94, 1.10), 0.10)
				rtw.parallel().tween_property(veh_holder, "rotation_degrees", 6.0, 0.10)
				rtw.tween_property(veh_holder, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC)
				rtw.parallel().tween_property(veh_holder, "rotation_degrees", 0.0, 0.12)
			else:
				horn_btn.disabled = true
				AudioMgr.sfx_celebrate()
				var target_x := area.x + 140.0
				var ztw := veh_holder.create_tween()
				ztw.tween_property(veh_holder, "scale", Vector2(1.26, 0.82), 0.09)
				ztw.tween_property(veh_holder, "position:x", target_x, 0.50).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
				ztw.parallel().tween_property(veh_holder, "scale", Vector2(1.06, 0.96), 0.25)
				if is_instance_valid(_stage):
					_stage.burst_stars(vpos, 22, Color("#ffe066"))
					_stage.burst_hearts(vpos, 12)
					_stage.burst_dust_puff(vpos + Vector2(-40.0, 20.0), Color("#fffaf0"), 14)
				_finish_toy(true)
		)

	# --- MICRO-TOY 4 (NEW!): RAINBOW WOOL-FELT XYLOPHONE ---
	func _build_xylophone_toy(area: Vector2) -> void:
		var cc := CenterContainer.new()
		cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage_area.add_child(cc)

		var frame := PanelContainer.new()
		frame.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#e8cfb0"), 24, 3, Color("#b88d62"), 6, 14, 16, 6))
		UIFactory.add_stitch_to_panel(frame, Color("#edd8bc"), 24)
		cc.add_child(frame)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 8 if area.x < 460.0 else 14)
		frame.add_child(row)

		var key_cols := [
			Color("#ff9eb5"), Color("#ffbe76"), Color("#ffe066"),
			Color("#9ee8b5"), Color("#8cd9ff"),
		]
		var note_labels := ["Do", "Re", "Mi", "Sol", "La"]
		var key_w := clampf((area.x - 110.0) / 5.0, 52.0, 96.0)
		var base_h := clampf(area.y * 0.68, 130.0, 196.0)

		for i in range(5):
			var kh := base_h - float(i) * 14.0
			var key_btn := Button.new()
			key_btn.name = "XyloKey_%d" % i
			key_btn.custom_minimum_size = Vector2(key_w, kh)
			key_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			key_btn.pivot_offset = Vector2(key_w * 0.5, kh * 0.5)
			key_btn.flat = true
			key_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			key_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
			key_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
			key_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			key_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

			var bar_tex := UIFactory.load_tex("res://assets/felt/toys/xylo_bar.png")
			if bar_tex != null:
				var bar_tr := TextureRect.new()
				bar_tr.name = "XyloBarPlush"
				bar_tr.texture = bar_tex
				bar_tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				bar_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				bar_tr.stretch_mode = TextureRect.STRETCH_SCALE
				bar_tr.modulate = key_cols[i].lerp(Color.WHITE, 0.14)
				bar_tr.material = UIFactory.make_plush_item_mat()
				bar_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				key_btn.add_child(bar_tr)
			else:
				UIFactory.style_button(key_btn, key_cols[i], 20, key_cols[i].darkened(0.22), 18, 6, true)

			var kv := VBoxContainer.new()
			kv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			kv.alignment = BoxContainer.ALIGNMENT_CENTER
			kv.add_theme_constant_override("separation", 8)
			kv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			key_btn.add_child(kv)

			var star_ic := UIFactory.make_tex_rect("res://assets/felt/ui/star.png", Vector2(24, 24))
			star_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sc := CenterContainer.new()
			sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sc.add_child(star_ic)
			kv.add_child(sc)

			var nl := UIFactory.make_label(note_labels[i], 16 if area.x < 460.0 else 19, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
			nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			kv.add_child(nl)

			var cap_idx: int = i
			var cap_btn: Button = key_btn
			var cap_col: Color = key_cols[i]
			key_btn.pressed.connect(func():
				if _done:
					return
				AudioMgr.sfx_xylo_note(cap_idx)
				var kpos := cap_btn.global_position + cap_btn.size * 0.5
				if is_instance_valid(_stage):
					_stage.burst_stars(kpos, 10, cap_col)
					_stage.emit_music_note(kpos + Vector2(0, -18.0))
				_hop_buddies()
				var ktw := cap_btn.create_tween()
				ktw.tween_property(cap_btn, "scale", Vector2(1.12, 0.88), 0.07)
				ktw.tween_property(cap_btn, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
				_light_progress_dot(current_taps)
				current_taps += 1
				if current_taps >= target_taps:
					AudioMgr.sfx_celebrate()
					if is_instance_valid(_stage):
						_stage.burst_stars(frame.global_position + frame.size * 0.5, 22, Color("#ffe066"))
					_finish_toy(true)
			)
			row.add_child(key_btn)
			interactive_buttons.append(key_btn)

	# --- MICRO-TOY 5 (NEW!): KNOCK-KNOCK WOOL PEEK-A-BOO BOX ---
	func _build_peekbox_toy(area: Vector2) -> void:
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 12)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage_area.add_child(vb)

		var box_cc := CenterContainer.new()
		box_cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(box_cc)

		var box_dim := 154.0 if area.x >= 500.0 else 132.0
		var box_btn := Button.new()
		box_btn.name = "PeekBoxBtn"
		box_btn.custom_minimum_size = Vector2(box_dim, box_dim)
		box_btn.pivot_offset = Vector2(box_dim * 0.5, box_dim * 0.5)
		box_btn.flat = true
		box_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		box_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		box_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		box_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		box_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		box_cc.add_child(box_btn)

		var mat := PlaySessionScreen.FeltSeatMat.new()
		mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box_btn.add_child(mat)

		var box_art := UIFactory.make_tex_rect("res://assets/felt/items/gift.png", Vector2(box_dim * 0.82, box_dim * 0.82), true)
		box_art.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		var half := box_dim * 0.41
		box_art.offset_left = -half; box_art.offset_right = half
		box_art.offset_top = -half - 8; box_art.offset_bottom = half - 8
		box_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box_btn.add_child(box_art)

		var knock_cc := CenterContainer.new()
		knock_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(knock_cc)
		var knock_txt: String = str(action_texts.get("knock", "Knock!"))
		var knock_btn := UIFactory.make_pill_button(knock_txt, UIFactory.COL_YELLOW, "res://assets/ui/sparkles.svg", 20, 56)
		knock_btn.custom_minimum_size = Vector2(196, 56)
		knock_cc.add_child(knock_btn)

		interactive_buttons.append(box_btn)
		interactive_buttons.append(knock_btn)

		var do_knock := func():
			if _done:
				return
			var bpos := box_btn.global_position + box_btn.size * 0.5
			_light_progress_dot(current_taps)
			current_taps += 1
			_hop_buddies()
			if current_taps < target_taps:
				AudioMgr.sfx_box_knock()
				if is_instance_valid(_stage):
					_stage.burst_stars(bpos, 10, Color("#ffe066"))
				var wtw := box_btn.create_tween()
				wtw.tween_property(box_btn, "rotation_degrees", -12.0, 0.07)
				wtw.parallel().tween_property(box_btn, "scale", Vector2(1.16, 0.88), 0.07)
				wtw.tween_property(box_btn, "rotation_degrees", 12.0, 0.09)
				wtw.parallel().tween_property(box_btn, "scale", Vector2(0.94, 1.12), 0.09)
				wtw.tween_property(box_btn, "rotation_degrees", 0.0, 0.12)
				wtw.parallel().tween_property(box_btn, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC)
			else:
				box_btn.disabled = true
				knock_btn.disabled = true
				AudioMgr.sfx_pop(4)
				AudioMgr.sfx_celebrate()
				var animal_id: String = PEEKBOX_ANIMALS[randi() % PEEKBOX_ANIMALS.size()]
				var item := GameData.get_item(animal_id)
				# Transform box into popping surprise needle-felted wool critter!
				box_art.visible = false
				var crit := UIFactory.make_item_visual(item, int(box_dim * 0.86))
				crit.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				var chalf := box_dim * 0.43
				crit.offset_left = -chalf; crit.offset_right = chalf
				crit.offset_top = -chalf - 12; crit.offset_bottom = chalf - 12
				crit.pivot_offset = Vector2(chalf, chalf)
				crit.scale = Vector2(0.2, 0.2)
				box_btn.add_child(crit)
				crit.create_tween().tween_property(crit, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if is_instance_valid(_stage):
					_stage.punch_zoom(0.05)
					_stage.burst_sunburst(bpos, Color("#ffe166"), 160.0)
					_stage.burst_stars(bpos, 24, Color("#ffe066"))
					_stage.burst_hearts(bpos, 14)
				var en_s := GameData.t("micro_peek_found_fmt", "en", GameState.zh_script) % str(item.get("en", ""))
				var zh_s := GameData.t("micro_peek_found_fmt", "zh", GameState.zh_script) % str(item.get("zh", ""))
				AudioMgr.speak_bilingual(en_s, zh_s)
				_finish_toy(true)

		box_btn.pressed.connect(do_knock)
		knock_btn.pressed.connect(do_knock)

	# --- MICRO-TOY 6 (NEW!): CATCH THE FLOATING WOOL MAGIC STARS ---
	func _build_star_catch_toy(area: Vector2) -> void:
		var sky_ids := ["star", "sun", "rainbow", "moon", "flower"]
		var norm_pts := [
			Vector2(0.18, 0.30), Vector2(0.48, 0.22), Vector2(0.80, 0.30),
			Vector2(0.30, 0.68), Vector2(0.70, 0.68),
		]
		var sz := clampf(minf(area.x, area.y) * 0.32, 82.0, 114.0)
		for i in range(target_taps):
			var item := GameData.get_item(sky_ids[i % sky_ids.size()])
			var btn := Button.new()
			btn.name = "StarCatch_%d" % i
			btn.size = Vector2(sz, sz)
			btn.custom_minimum_size = Vector2(sz, sz)
			btn.pivot_offset = Vector2(sz * 0.5, sz * 0.5)
			btn.flat = true
			btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
			btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
			btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

			var spot := ToyWidgets.ToySpotlightMat.new()
			spot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			spot.highlight = true
			spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(spot)

			var art := UIFactory.make_item_visual(item, int(sz * 0.80))
			art.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			var hsz := sz * 0.40
			art.offset_left = -hsz; art.offset_right = hsz
			art.offset_top = -hsz; art.offset_bottom = hsz
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(art)

			var pt: Vector2 = norm_pts[i]
			var px := clampf(pt.x * area.x - sz * 0.5, 10.0, maxf(10.0, area.x - sz - 10.0))
			var py := clampf(pt.y * area.y - sz * 0.5, 8.0, maxf(8.0, area.y - sz - 8.0))
			btn.position = Vector2(px, py)

			var cap_btn: Button = btn
			var cap_idx: int = i
			btn.pressed.connect(func():
				if _done or cap_btn.disabled:
					return
				cap_btn.disabled = true
				var cpos := cap_btn.global_position + cap_btn.size * 0.5
				AudioMgr.sfx_xylo_note(cap_idx)
				AudioMgr.sfx_star()
				if is_instance_valid(_stage):
					_stage.burst_stars(cpos, 14, Color("#ffe066"))
					_stage.burst_hearts(cpos, 6)
				_hop_buddies()
				_light_progress_dot(current_taps)
				current_taps += 1
				var ctw := cap_btn.create_tween()
				ctw.tween_property(cap_btn, "scale", Vector2(1.45, 1.45), 0.10).set_trans(Tween.TRANS_BACK)
				ctw.parallel().tween_property(cap_btn, "modulate:a", 0.0, 0.16)
				ctw.finished.connect(cap_btn.hide)
				if current_taps >= target_taps:
					AudioMgr.sfx_celebrate()
					_finish_toy(true)
			)
			_stage_area.add_child(btn)
			interactive_buttons.append(btn)

			var bob := btn.create_tween().set_loops()
			bob.tween_interval(float(i) * 0.16)
			bob.tween_property(btn, "position:y", py - 9.0, 0.85).set_trans(Tween.TRANS_SINE)
			bob.tween_property(btn, "position:y", py + 9.0, 0.85).set_trans(Tween.TRANS_SINE)

	func _finish_toy(celebrate_badge: bool) -> void:
		if _done:
			return
		_done = true
		if celebrate_badge and is_instance_valid(_stage) and yay_text != "":
			var vp := get_viewport_rect().size
			_stage.show_floating_badge(Vector2(vp.x * 0.5, 76.0), yay_text, Color("#ffe675"), UIFactory.COL_ORANGE, true, true)
		var out_tw := create_tween()
		out_tw.tween_interval(0.55 if celebrate_badge else 0.10)
		out_tw.tween_property(self, "modulate:a", 0.0, 0.20)
		out_tw.finished.connect(func():
			completed.emit()
			queue_free()
		)

	func dismiss() -> void:
		_done = true
		if is_instance_valid(self):
			queue_free()


class BubbleButton extends Button:
	var bubble_color: Color = Color("#8cd9ff")
	var charm_tex: Texture2D
	var popped: bool = false
	var _t: float = 0.0
	var _charm_tr: TextureRect
	var _bubble_tr: TextureRect
	var _charm_base_y: float = 0.0

	func _ready() -> void:
		flat = true
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_t = randf() * TAU

		if charm_tex != null:
			_charm_tr = TextureRect.new()
			_charm_tr.name = "BubbleCharmPlush"
			_charm_tr.texture = charm_tex
			_charm_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_charm_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_charm_tr.material = UIFactory.make_plush_item_mat()
			_charm_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_charm_tr)

		_bubble_tr = TextureRect.new()
		_bubble_tr.name = "SoapBubbleOverlay"
		_bubble_tr.texture = UIFactory.load_tex("res://assets/felt/toys/soap_bubble.png")
		_bubble_tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_bubble_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_bubble_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_bubble_tr.modulate = Color.WHITE.lerp(bubble_color, 0.24)
		_bubble_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_bubble_tr)

		resized.connect(_sync_layout)
		call_deferred("_sync_layout")

	func _sync_layout() -> void:
		var w := size.x if size.x > 20.0 else custom_minimum_size.x
		var h := size.y if size.y > 20.0 else custom_minimum_size.y
		if is_instance_valid(_bubble_tr):
			_bubble_tr.pivot_offset = Vector2(w * 0.5, h * 0.5)
		if is_instance_valid(_charm_tr):
			var c_dim := minf(w, h) * 0.52
			_charm_tr.size = Vector2(c_dim, c_dim)
			_charm_base_y = (h - c_dim) * 0.5
			_charm_tr.position = Vector2((w - c_dim) * 0.5, _charm_base_y)

	func _process(delta: float) -> void:
		if popped:
			return
		_t += delta
		var pulse := 1.0 + sin(_t * 3.8) * 0.035
		if is_instance_valid(_bubble_tr):
			_bubble_tr.scale = Vector2(pulse, pulse)
		if is_instance_valid(_charm_tr):
			_charm_tr.position.y = _charm_base_y + sin(_t * 2.8) * 2.5


class WoolBalloonButton extends Button:
	var balloon_color: Color = Color("#f78ca8"):
		set(v):
			balloon_color = v
			if is_instance_valid(_balloon_tr):
				_balloon_tr.modulate = v.lerp(Color.WHITE, 0.16)
	var _t: float = 0.0
	var _balloon_tr: TextureRect

	func _ready() -> void:
		flat = true
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		_balloon_tr = TextureRect.new()
		_balloon_tr.name = "BalloonPlushTex"
		_balloon_tr.texture = UIFactory.load_tex("res://assets/felt/toys/balloon_plush.png")
		_balloon_tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_balloon_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_balloon_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_balloon_tr.modulate = balloon_color.lerp(Color.WHITE, 0.16)
		_balloon_tr.material = UIFactory.make_plush_item_mat()
		_balloon_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_balloon_tr)

		resized.connect(_sync_pivot)
		call_deferred("_sync_pivot")

	func _sync_pivot() -> void:
		if is_instance_valid(_balloon_tr):
			_balloon_tr.pivot_offset = Vector2(_balloon_tr.size.x * 0.5, _balloon_tr.size.y * 0.72)

	func _process(delta: float) -> void:
		_t += delta
		if is_instance_valid(_balloon_tr):
			_balloon_tr.rotation_degrees = sin(_t * 2.4) * 3.5
