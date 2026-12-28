class_name MicroToys
extends RefCounted

# Tactile 5-Second Wool-Felt Micro-Toys Between Questions!
# Zero right/wrong, 100% pure joyful cause-and-effect for 3-year-olds:
#   1. "bubbles" — Pop 6 floating pastel glossy soap bubbles ("Pop! Pop!")
#   2. "balloon" — Tap 4 times to inflate a puffy stitched wool balloon until POP! starburst!
#   3. "horn"    — Honk a chunky plush horn 3 times to rev & zoom a wool vehicle across the stage!

const BUBBLE_ITEMS := ["soap", "brush", "water", "milk", "juice", "cup", "rain", "snow", "fish"]
const HORN_ITEMS := ["car", "bus", "truck", "taxi", "train", "bike", "plane", "helicopter", "rocket", "ship"]
const BALLOON_ITEMS := ["ball", "ball-beach", "toy", "sun", "star", "rainbow", "cake", "gift", "flower"]
const DEFAULT_VEHICLES := ["car", "bus", "train", "rocket", "plane"]

static func pick_toy_kind(correct_id: String, toy_seq: int) -> String:
	if correct_id in BUBBLE_ITEMS:
		return "bubbles"
	if correct_id in HORN_ITEMS:
		return "horn"
	if correct_id in BALLOON_ITEMS:
		return "balloon"
	var cycle := ["bubbles", "balloon", "horn"]
	return cycle[toy_seq % cycle.size()]


class MicroToyOverlay extends Control:
	signal completed

	var toy_kind: String = "bubbles"
	var vehicle_id: String = "car"
	var header_text: String = ""
	var yay_text: String = ""
	var target_taps: int = 5
	var current_taps: int = 0
	var interactive_buttons: Array[Button] = []

	var _stage: FeltStage
	var _buddy: FeltPuppets.FeltBuddy
	var _done: bool = false
	var _auto_timer: SceneTreeTimer
	var _stage_area: Control
	var _dots_row: HBoxContainer
	var _dot_nodes: Array[Control] = []

	func configure(kind: String, stage_ref: FeltStage, buddy_ref: FeltPuppets.FeltBuddy, hdr: String, yay: String, veh_id: String = "car") -> void:
		toy_kind = kind
		_stage = stage_ref
		_buddy = buddy_ref
		header_text = hdr
		yay_text = yay
		vehicle_id = veh_id if veh_id in HORN_ITEMS else DEFAULT_VEHICLES[randi() % DEFAULT_VEHICLES.size()]

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z_index = 45
		mouse_filter = Control.MOUSE_FILTER_STOP

		# Gentle cozy warm wash so the playroom & Buddy stay warmly visible underneath
		var veil := ColorRect.new()
		veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		veil.color = Color(1.0, 0.97, 0.90, 0.24)
		veil.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(veil)

		# Top stitched joyful instruction banner + wool progress pips
		var top_cc := CenterContainer.new()
		top_cc.set_anchors_preset(Control.PRESET_TOP_WIDE)
		top_cc.offset_top = 56
		top_cc.offset_bottom = 136
		top_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(top_cc)

		var hdr_card := PanelContainer.new()
		hdr_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4cc"), 26, 3, UIFactory.COL_ORANGE, 6, 20, 8, 5))
		UIFactory.add_stitch_to_panel(hdr_card, Color("#f7dfaa"), 26)
		top_cc.add_child(hdr_card)

		var hdr_vb := VBoxContainer.new()
		hdr_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		hdr_vb.add_theme_constant_override("separation", 4)
		hdr_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_card.add_child(hdr_vb)

		var hdr_lbl := UIFactory.make_label(header_text, 22, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, false)
		hdr_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_vb.add_child(hdr_lbl)

		_dots_row = HBoxContainer.new()
		_dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_dots_row.add_theme_constant_override("separation", 8)
		_dots_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr_vb.add_child(_dots_row)

		_stage_area = Control.new()
		_stage_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_stage_area.offset_top = 136
		_stage_area.offset_bottom = -28
		_stage_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_stage_area)

		match toy_kind:
			"balloon":
				target_taps = 4
				_build_progress_dots(target_taps)
				_build_balloon_toy()
			"horn":
				target_taps = 3
				_build_progress_dots(target_taps)
				_build_horn_toy()
			_:
				target_taps = 5
				_build_progress_dots(target_taps)
				_build_bubbles_toy()

		# Safety auto-finish so a toddler watching and giggling is NEVER stuck
		_auto_timer = get_tree().create_timer(6.8)
		_auto_timer.timeout.connect(func():
			if not _done and is_instance_valid(self):
				_finish_toy(false)
		)

		# Cheerful bounce entrance
		modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 1.0, 0.16)

	func _build_progress_dots(n: int) -> void:
		_dot_nodes.clear()
		for _i in range(n):
			var pip := PanelContainer.new()
			pip.custom_minimum_size = Vector2(18, 18)
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pip.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#f2e3cb"), 9, 2, Color("#cfa77c"), 2, 0, 0, 2))
			_dots_row.add_child(pip)
			_dot_nodes.append(pip)

	func _light_progress_dot(idx: int) -> void:
		if idx < 0 or idx >= _dot_nodes.size():
			return
		var pip := _dot_nodes[idx]
		if not is_instance_valid(pip):
			return
		pip.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#ffcf4d"), 9, 2, Color("#e07f1a"), 2, 0, 0, 2))
		pip.pivot_offset = pip.size * 0.5
		var tw := pip.create_tween()
		tw.tween_property(pip, "scale", Vector2(1.45, 1.45), 0.10).set_trans(Tween.TRANS_BACK)
		tw.tween_property(pip, "scale", Vector2.ONE, 0.14)

	func _get_area_size() -> Vector2:
		var vp := get_viewport_rect().size
		if vp.x < 100.0 or vp.y < 100.0:
			vp = Vector2(1024.0, 768.0)
		return Vector2(vp.x, maxf(240.0, vp.y - 164.0))

	# --- MICRO-TOY 1: FLOATING PASTEL WOOL-RIMMED BUBBLE POP PARTY ---
	func _build_bubbles_toy() -> void:
		var area := _get_area_size()
		var cols := [
			Color("#ff9ec4"), Color("#8cd9ff"), Color("#ffe066"),
			Color("#9ee8b5"), Color("#cfb4ff"),
		]
		var norm_pts := [
			Vector2(0.20, 0.34), Vector2(0.50, 0.24), Vector2(0.80, 0.36),
			Vector2(0.32, 0.68), Vector2(0.68, 0.66),
		]
		var bub_sz := clampf(minf(area.x, area.y) * 0.24, 96.0, 134.0)
		for i in range(target_taps):
			var b := BubbleButton.new()
			b.bubble_color = cols[i % cols.size()]
			b.size = Vector2(bub_sz, bub_sz)
			b.custom_minimum_size = Vector2(bub_sz, bub_sz)
			b.pivot_offset = Vector2(bub_sz * 0.5, bub_sz * 0.5)
			var pt: Vector2 = norm_pts[i]
			var px := clampf(pt.x * area.x - bub_sz * 0.5, 16.0, maxf(16.0, area.x - bub_sz - 16.0))
			var py := clampf(pt.y * area.y - bub_sz * 0.5, 12.0, maxf(12.0, area.y - bub_sz - 12.0))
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
					_stage.burst_stars(cpos, 10, Color("#ffe066"))
				if is_instance_valid(_buddy):
					_buddy.play_hop()
				_light_progress_dot(current_taps)
				current_taps += 1
				var ptw := cap_b.create_tween()
				ptw.tween_property(cap_b, "scale", Vector2(1.42, 1.42), 0.08).set_trans(Tween.TRANS_QUAD)
				ptw.parallel().tween_property(cap_b, "modulate:a", 0.0, 0.12)
				ptw.finished.connect(cap_b.hide)
				if current_taps >= target_taps:
					_finish_toy(true)
			)
			_stage_area.add_child(b)
			interactive_buttons.append(b)

			# Soft pop-in + dreamy bobbing float
			b.scale = Vector2(0.25, 0.25)
			var in_tw := b.create_tween()
			in_tw.tween_interval(float(i) * 0.05)
			in_tw.tween_property(b, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			var bob := b.create_tween().set_loops()
			bob.tween_interval(float(i) * 0.14)
			bob.tween_property(b, "position:y", py - 14.0, 0.95).set_trans(Tween.TRANS_SINE)
			bob.tween_property(b, "position:y", py + 10.0, 0.95).set_trans(Tween.TRANS_SINE)

	# --- MICRO-TOY 2: PUFFY WOOL BALLOON INFLATE & POP! ---
	func _build_balloon_toy() -> void:
		var cc := CenterContainer.new()
		cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage_area.add_child(cc)

		var bal := WoolBalloonButton.new()
		var base_dim := 164.0 if _get_area_size().x >= 600.0 else 142.0
		bal.custom_minimum_size = Vector2(base_dim, base_dim * 1.22)
		bal.size = bal.custom_minimum_size
		bal.pivot_offset = bal.size * 0.5
		var palette := [Color("#ff85a8"), Color("#ffbe55"), Color("#6fd2ff"), Color("#a992ff")]
		bal.balloon_color = palette[randi() % palette.size()]
		cc.add_child(bal)
		interactive_buttons.append(bal)

		bal.pressed.connect(func():
			if _done:
				return
			var cpos := bal.global_position + bal.size * 0.5
			_light_progress_dot(current_taps)
			current_taps += 1
			if is_instance_valid(_buddy):
				_buddy.play_hop()
			if current_taps < target_taps:
				AudioMgr.sfx_inflate(current_taps)
				var sc := 1.0 + float(current_taps) * 0.24
				var itw := bal.create_tween()
				itw.tween_property(bal, "scale", Vector2(sc * 1.12, sc * 0.92), 0.08).set_trans(Tween.TRANS_QUAD)
				itw.tween_property(bal, "scale", Vector2(sc, sc), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if is_instance_valid(_stage):
					_stage.burst_stars(cpos, 8, Color("#ffe066"))
					_stage.burst_dust_puff(cpos + Vector2(0, bal.size.y * 0.32), Color("#fffaf0"), 6)
			else:
				bal.disabled = true
				AudioMgr.sfx_pop(5)
				AudioMgr.sfx_celebrate()
				if is_instance_valid(_stage):
					_stage.punch_zoom(0.06)
					_stage.burst_sunburst(cpos, Color("#ffe166"), 170.0)
					_stage.burst_shockwave(cpos, bal.balloon_color, 180.0, 6.0)
					_stage.burst_stars(cpos, 26, Color("#ffe066"))
					_stage.burst_hearts(cpos, 16)
				var ptw := bal.create_tween()
				ptw.tween_property(bal, "scale", Vector2(2.1, 2.1), 0.09)
				ptw.parallel().tween_property(bal, "modulate:a", 0.0, 0.11)
				_finish_toy(true)
		)

		bal.scale = Vector2(0.4, 0.4)
		bal.create_tween().tween_property(bal, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# --- MICRO-TOY 3: HONK THE HORN & ZOOM PARADE! ---
	func _build_horn_toy() -> void:
		var area := _get_area_size()
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 18)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage_area.add_child(vb)

		var road_wrap := Control.new()
		road_wrap.custom_minimum_size = Vector2(0, 152)
		road_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		road_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(road_wrap)

		var road_strip := PanelContainer.new()
		road_strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		road_strip.offset_left = 40
		road_strip.offset_right = -40
		road_strip.offset_top = -34
		road_strip.offset_bottom = -6
		road_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		road_strip.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#e8d3b5"), 14, 2, Color("#c79d6c"), 3, 8, 4, 3))
		UIFactory.add_stitch_to_panel(road_strip, Color("#f2e1c7"), 14)
		road_wrap.add_child(road_strip)

		var veh_item := GameData.get_item(vehicle_id)
		var veh_holder := CenterContainer.new()
		veh_holder.size = Vector2(148, 132)
		veh_holder.pivot_offset = Vector2(74, 80)
		veh_holder.position = Vector2(area.x * 0.5 - 74.0, 4.0)
		veh_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veh_holder.add_child(UIFactory.make_item_visual(veh_item, 126))
		road_wrap.add_child(veh_holder)

		var horn_cc := CenterContainer.new()
		horn_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(horn_cc)

		var horn_btn := UIFactory.make_pill_button("叭叭! / HONK!", Color("#ffe166"), "res://assets/ui/sparkles.svg", 22, 68)
		horn_btn.custom_minimum_size = Vector2(228, 68)
		horn_cc.add_child(horn_btn)
		interactive_buttons.append(horn_btn)

		horn_btn.pressed.connect(func():
			if _done:
				return
			AudioMgr.sfx_honk()
			_light_progress_dot(current_taps)
			current_taps += 1
			var vpos := veh_holder.global_position + veh_holder.size * 0.5
			if is_instance_valid(_buddy):
				_buddy.play_hop()
			if current_taps < target_taps:
				if is_instance_valid(_stage):
					_stage.burst_dust_puff(vpos + Vector2(-46.0, 26.0), Color("#fffaf0"), 10)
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
				var target_x := area.x + 160.0
				var ztw := veh_holder.create_tween()
				ztw.tween_property(veh_holder, "scale", Vector2(1.26, 0.82), 0.09)
				ztw.tween_property(veh_holder, "position:x", target_x, 0.52).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
				ztw.parallel().tween_property(veh_holder, "scale", Vector2(1.06, 0.96), 0.25)
				if is_instance_valid(_stage):
					_stage.burst_stars(vpos, 22, Color("#ffe066"))
					_stage.burst_hearts(vpos, 12)
					_stage.burst_dust_puff(vpos + Vector2(-40.0, 20.0), Color("#fffaf0"), 14)
				_finish_toy(true)
		)

	func _finish_toy(celebrate_badge: bool) -> void:
		if _done:
			return
		_done = true
		if celebrate_badge and is_instance_valid(_stage) and yay_text != "":
			var vp := get_viewport_rect().size
			_stage.show_floating_badge(Vector2(vp.x * 0.5, 92.0), yay_text, Color("#ffe675"), UIFactory.COL_ORANGE, true, true)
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
	var popped: bool = false
	var _t: float = 0.0

	func _ready() -> void:
		flat = true
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_t = randf() * TAU

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if popped:
			return
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.44 * (1.0 + sin(_t * 3.8) * 0.04)
		# Soft studio shadow + iridescent wool-bubble rim + glossy specular crescent!
		draw_circle(c + Vector2(0, 5.0), r * 0.98, Color(0.28, 0.19, 0.14, 0.12))
		draw_circle(c, r, Color(bubble_color.r, bubble_color.g, bubble_color.b, 0.42))
		draw_arc(c, r, 0.0, TAU, 36, Color(bubble_color.lightened(0.25).r, bubble_color.lightened(0.25).g, bubble_color.lightened(0.25).b, 0.92), 4.5, true)
		draw_arc(c, r * 0.86, 0.0, TAU, 30, Color(1.0, 1.0, 1.0, 0.55), 2.2, true)
		# Cozy glossy highlight dots
		draw_circle(c + Vector2(-r * 0.34, -r * 0.34), r * 0.22, Color(1.0, 1.0, 1.0, 0.78))
		draw_circle(c + Vector2(-r * 0.14, -r * 0.54), r * 0.09, Color(1.0, 1.0, 1.0, 0.65))
		draw_circle(c + Vector2(r * 0.32, r * 0.34), r * 0.10, Color(1.0, 0.98, 0.90, 0.45))


class WoolBalloonButton extends Button:
	var balloon_color: Color = Color("#ff85a8")
	var _t: float = 0.0

	func _ready() -> void:
		flat = true
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		material = FeltPuppets.get_plush_mat()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.43
		var rx := size.x * 0.42
		var ry := size.y * 0.38

		# Curvy stitched cream yarn string hanging below knot
		var str_pts := PackedVector2Array()
		for i in range(9):
			var frac := float(i) / 8.0
			var sx := cx + sin(frac * PI * 2.0 + _t * 3.0) * 8.0
			var sy := cy + ry + 6.0 + frac * (size.y * 0.22)
			str_pts.append(Vector2(sx, sy))
		draw_polyline(str_pts, Color("#c99d6e"), 3.2, true)

		# Plush lower knot
		var knot := PackedVector2Array([
			Vector2(cx, cy + ry - 2.0),
			Vector2(cx - 10.0, cy + ry + 11.0),
			Vector2(cx + 10.0, cy + ry + 11.0),
		])
		draw_colored_polygon(knot, balloon_color.darkened(0.18))

		# Puffy oval wool-felt balloon dome + blanket stitch loop + highlight
		var body_pts := PackedVector2Array()
		var lip_pts := PackedVector2Array()
		var stitch_pts := PackedVector2Array()
		for i in range(36):
			var a := TAU * float(i) / 36.0
			var p := Vector2(cx + cos(a) * rx, cy + sin(a) * ry)
			body_pts.append(p)
			lip_pts.append(p + Vector2(0, 4.5))
			stitch_pts.append(Vector2(cx + cos(a) * rx * 0.87, cy + sin(a) * ry * 0.87))
		draw_colored_polygon(lip_pts, balloon_color.darkened(0.20))
		draw_colored_polygon(body_pts, balloon_color)
		draw_circle(Vector2(cx - rx * 0.26, cy - ry * 0.26), minf(rx, ry) * 0.30, Color(1.0, 0.99, 0.96, 0.42))
		UIFactory.draw_dashed_yarn_loop(self, stitch_pts, Color(1.0, 0.98, 0.94, 0.78), 7.0, 5.0, 2.2, true)
