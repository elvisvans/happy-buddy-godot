class_name ToyWidgets
extends RefCounted

# Handcrafted Godot Game Toy Widgets — Zero Webpage Boxes!
# Includes: VillageLandmark, StarGarland, FeltSpeechBubble, WoodenToyTray,
# DraggableFeltToy (Tap OR Drag-to-Buddy!), PhysicsBouncingBall, FeltRecordPlayer, YarnDiscButton.

# ------------------------------------------------------------------------------
# 1. VILLAGE LANDMARK — Physical Handcrafted Wool-Felt Toy Building in Meadow!
# ------------------------------------------------------------------------------
class VillageLandmark extends Control:
	signal activated(center_pos: Vector2)

	var kind: String = "cottage" # cottage | balloon | treehouse | jukebox | quietbook
	var label_text: String = ""
	var badge_text: String = ""

	var _time: float = 0.0
	var _art: LandmarkArt
	var _tag_lbl: Label
	var _badge_lbl: Label
	var _btn: Button

	func _ready() -> void:
		_art = LandmarkArt.new()
		_art.kind = kind
		_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_art.offset_bottom = -32
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.material = FeltPuppets.get_plush_mat()
		add_child(_art)

		# Cozy stitched wooden/felt ribbon sign under the toy landmark
		var tag_center := CenterContainer.new()
		tag_center.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		tag_center.offset_top = -40
		tag_center.offset_bottom = 2
		tag_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tag_center)

		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff7e6"), 18, 2, Color("#cfa77c"), 4, 14, 5, 3))
		UIFactory.add_stitch_to_panel(pill, Color("#fff7e6"), 18)
		tag_center.add_child(pill)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(hb)

		_tag_lbl = UIFactory.make_label(label_text, 18, UIFactory.COL_INK)
		_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(_tag_lbl)

		if badge_text != "":
			_badge_lbl = UIFactory.make_label(badge_text, 15, Color("#cf6a26"))
			_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hb.add_child(_badge_lbl)

		_btn = Button.new()
		_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_btn.flat = true
		_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_btn.pressed.connect(func():
			pivot_offset = size * 0.5
			var tw := create_tween()
			tw.tween_property(self, "scale", Vector2(1.12, 0.90), 0.08)
			tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC)
			activated.emit(global_position + size * 0.5)
		)
		add_child(_btn)

	func _process(delta: float) -> void:
		_time += delta
		_art.anim_time = _time
		if kind == "balloon":
			_art.position.y = sin(_time * 1.9) * 7.0
			_art.rotation_degrees = sin(_time * 1.3) * 3.0
		else:
			_art.position.y = sin(_time * 2.1 + float(kind.length())) * 2.5
		_art.pivot_offset = _art.size * 0.5
		_art.queue_redraw()


class LandmarkArt extends Control:
	var kind: String = "cottage"
	var anim_time: float = 0.0

	func _draw_shadow(cx: float, cy: float, rx: float, ry: float) -> void:
		var pts := PackedVector2Array()
		for i in range(24):
			var a := TAU * float(i) / 24.0
			pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
		draw_colored_polygon(pts, Color(0.24, 0.16, 0.12, 0.22))

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var cx := w * 0.5
		var s := minf(w, h)

		if kind == "cottage":
			# Cozy Red-Roof Wool-Felt Play Cottage!
			_draw_shadow(cx, h * 0.88, s * 0.42, s * 0.09)
			# Chimney + puffing wool smoke
			draw_rect(Rect2(cx + s * 0.14, h * 0.18, s * 0.11, s * 0.22), Color("#d48b6a"), true)
			var ph := fmod(anim_time * 0.55, 1.0)
			draw_circle(Vector2(cx + s * 0.20 + sin(ph * 5.0) * 5.0, h * (0.14 - ph * 0.12)), 8.0 + ph * 5.0, Color(1, 0.99, 0.95, sin(ph * PI) * 0.8))
			# Cream wool house body
			var body := Rect2(cx - s * 0.32, h * 0.44, s * 0.64, s * 0.43)
			draw_rect(body, Color("#fdf3df"), true)
			draw_rect(Rect2(body.position + Vector2(6, 6), body.size - Vector2(12, 12)), Color("#d8b996"), false, 2.2)
			# Coral-red plush pitched roof
			var roof := PackedVector2Array([
				Vector2(cx - s * 0.41, h * 0.47),
				Vector2(cx, h * 0.14),
				Vector2(cx + s * 0.41, h * 0.47),
			])
			draw_colored_polygon(roof, Color("#ef7c72"))
			draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2]]), Color("#fff3dd"), 3.0, true)
			# Honey-wood arched door + gold doorknob
			var door := Rect2(cx - s * 0.11, h * 0.58, s * 0.22, s * 0.29)
			draw_rect(door, Color("#c98a55"), true)
			draw_circle(Vector2(cx, h * 0.58), s * 0.11, Color("#c98a55"))
			draw_circle(Vector2(cx + s * 0.06, h * 0.72), 4.5, Color("#ffe066"))
			# Warm sunlit circular attic window
			draw_circle(Vector2(cx, h * 0.35), s * 0.085, Color("#ffe999"))
			draw_arc(Vector2(cx, h * 0.35), s * 0.085, 0, TAU, 24, Color("#c98a55"), 3.5, true)

		elif kind == "balloon":
			# Floating Striped Rainbow Wool Hot-Air Balloon!
			_draw_shadow(cx, h * 0.92, s * 0.24, s * 0.06)
			# Ropes & cozy woven basket
			draw_line(Vector2(cx - s * 0.11, h * 0.56), Vector2(cx - s * 0.09, h * 0.72), Color("#9b6f47"), 3.0, true)
			draw_line(Vector2(cx + s * 0.11, h * 0.56), Vector2(cx + s * 0.09, h * 0.72), Color("#9b6f47"), 3.0, true)
			var basket := Rect2(cx - s * 0.12, h * 0.71, s * 0.24, s * 0.15)
			draw_rect(basket, Color("#cf945b"), true)
			draw_rect(Rect2(basket.position + Vector2(4, 4), basket.size - Vector2(8, 8)), Color("#f8e6c8"), false, 2.0)
			# Plump pastel balloon envelope
			var bc := Vector2(cx, h * 0.36)
			draw_circle(bc, s * 0.28, Color("#8ce0b1"))
			# Colored vertical felt stripes (ellipses)
			var stripe_cols := [Color("#ff9eb5"), Color("#ffe07d"), Color("#8ed4ff")]
			var widths := [0.21, 0.13, 0.06]
			for i in range(3):
				var pts := PackedVector2Array()
				for k in range(28):
					var a := TAU * float(k) / 28.0
					pts.append(bc + Vector2(cos(a) * s * widths[i], sin(a) * s * 0.275))
				draw_colored_polygon(pts, stripe_cols[i])
			draw_arc(bc, s * 0.28, 0, TAU, 36, Color("#fff7e8"), 3.5, true)

		elif kind == "treehouse":
			# Adventure Wool Treehouse with Golden Magnifier Window!
			_draw_shadow(cx, h * 0.89, s * 0.38, s * 0.08)
			# Cozy felt tree trunk
			draw_rect(Rect2(cx - s * 0.13, h * 0.56, s * 0.26, s * 0.33), Color("#9e6b47"), true)
			# Fluffy green wool canopy puffs
			var leaf_c := Color("#7cc279")
			draw_circle(Vector2(cx - s * 0.24, h * 0.42), s * 0.20, leaf_c.darkened(0.06))
			draw_circle(Vector2(cx + s * 0.24, h * 0.42), s * 0.20, leaf_c.darkened(0.06))
			draw_circle(Vector2(cx, h * 0.28), s * 0.25, leaf_c)
			# Cute wooden lookout cabin tucked inside tree
			var cab := Rect2(cx - s * 0.20, h * 0.34, s * 0.40, s * 0.30)
			draw_rect(cab, Color("#f2cf9b"), true)
			var troof := PackedVector2Array([Vector2(cx - s * 0.26, h * 0.36), Vector2(cx, h * 0.19), Vector2(cx + s * 0.26, h * 0.36)])
			draw_colored_polygon(troof, Color("#68a8de"))
			# Golden magnifying glass emblem in center of treehouse!
			var gc := Vector2(cx - s * 0.02, h * 0.48)
			draw_line(gc + Vector2(s * 0.05, s * 0.05), gc + Vector2(s * 0.13, s * 0.13), Color("#b5733a"), 6.5, true)
			draw_circle(gc, s * 0.085, Color("#d4f3ff"))
			draw_arc(gc, s * 0.085, 0, TAU, 24, Color("#f2b63d"), 5.0, true)

		elif kind == "jukebox":
			# Mini Wool-Felt Spinning Record Player Toy!
			_draw_shadow(cx, h * 0.87, s * 0.38, s * 0.08)
			var box := Rect2(cx - s * 0.34, h * 0.42, s * 0.68, s * 0.42)
			draw_rect(box, Color("#d99a62"), true)
			draw_rect(Rect2(box.position + Vector2(6, 6), box.size - Vector2(12, 12)), Color("#faead2"), false, 2.2)
			# Spinning colorful felt record on top!
			var dc := Vector2(cx - s * 0.04, h * 0.44)
			draw_circle(dc, s * 0.23, Color("#6777b5"))
			draw_arc(dc, s * 0.17, anim_time * 2.5, anim_time * 2.5 + 1.4, 16, Color(1, 1, 1, 0.55), 3.0, true)
			draw_circle(dc, s * 0.08, Color("#ffd766"))
			draw_circle(dc, s * 0.025, Color("#463128"))
			# Tonearm
			draw_line(Vector2(cx + s * 0.24, h * 0.48), Vector2(cx + s * 0.10, h * 0.36), Color("#fff5e0"), 4.5, true)
			# Cute note bouncing above
			var ny := h * 0.18 + sin(anim_time * 4.0) * 5.0
			draw_circle(Vector2(cx + s * 0.12, ny + 8.0), 6.5, Color("#ff7c9d"))
			draw_line(Vector2(cx + s * 0.12 + 5.0, ny + 8.0), Vector2(cx + s * 0.12 + 5.0, ny - 14.0), Color("#ff7c9d"), 3.5, true)
			draw_line(Vector2(cx + s * 0.12 + 5.0, ny - 14.0), Vector2(cx + s * 0.12 + 16.0, ny - 9.0), Color("#ff7c9d"), 4.0, true)

		else: # quietbook — Hand-stitched Wool Sticker Book!
			_draw_shadow(cx, h * 0.88, s * 0.38, s * 0.08)
			# Book spine & cozy patchwork cover
			draw_rect(Rect2(cx - s * 0.32, h * 0.24, s * 0.64, s * 0.60), Color("#f7b2c4"), true)
			draw_rect(Rect2(cx - s * 0.32, h * 0.24, s * 0.11, s * 0.60), Color("#e688a2"), true)
			draw_rect(Rect2(cx - s * 0.18, h * 0.30, s * 0.44, s * 0.48), Color("#fff5e6"), false, 2.5)
			# Golden wool star stitched on the front cover
			var sc := Vector2(cx + s * 0.04, h * 0.54)
			var pts := PackedVector2Array()
			for i in range(10):
				var a := -PI * 0.5 + TAU * float(i) / 10.0
				var rad := s * 0.18 if i % 2 == 0 else s * 0.085
				pts.append(sc + Vector2(cos(a) * rad, sin(a) * rad))
			draw_colored_polygon(pts, Color("#ffe066"))
			# Pink bookmark ribbon sticking out bottom
			draw_rect(Rect2(cx + s * 0.14, h * 0.80, s * 0.08, s * 0.12), Color("#ff7b9c"), true)


# ------------------------------------------------------------------------------
# 2. HANGING STITCHED STAR GARLAND (Replaces Webpage Score Pill!)
# ------------------------------------------------------------------------------
class StarGarland extends Control:
	var results: Array = []
	var _time: float = 0.0
	var _swing_idx: int = -1
	var _swing_amp: float = 0.0
	var _pop_idx: int = -1
	var _pop_t: float = 0.0

	func set_results(res_arr: Array, swing_index: int = -1) -> void:
		results = res_arr.duplicate()
		if swing_index >= 0:
			_swing_idx = swing_index
			_swing_amp = 1.0
		queue_redraw()

	func pop_star(index: int) -> void:
		_pop_idx = index
		_pop_t = 1.0
		_swing_idx = index
		_swing_amp = 1.25
		queue_redraw()

	func get_slot_global_pos(index: int) -> Vector2:
		var n := maxi(1, results.size())
		var pad := 26.0
		var usable := maxf(40.0, size.x - pad * 2.0)
		var t := float(clampi(index, 0, n - 1)) / maxf(1.0, float(n - 1)) if n > 1 else 0.5
		var x := pad + t * usable
		var sag := sin(t * PI) * 14.0
		return global_position + Vector2(x, 22.0 + sag)

	func _process(delta: float) -> void:
		_time += delta
		var dirty := false
		if _swing_amp > 0.01:
			_swing_amp = maxf(0.0, _swing_amp - delta * 1.3)
			dirty = true
		if _pop_t > 0.01:
			_pop_t = maxf(0.0, _pop_t - delta * 2.4)
			dirty = true
		if dirty:
			queue_redraw()

	func _draw() -> void:
		var n := results.size()
		if n <= 0:
			return
		var pad := 26.0
		var usable := maxf(40.0, size.x - pad * 2.0)
		var string_pts := PackedVector2Array()
		for i in range(25):
			var t := float(i) / 24.0
			var x := lerpf(6.0, size.x - 6.0, t)
			var y := 10.0 + sin(t * PI) * 14.0
			string_pts.append(Vector2(x, y))
		draw_polyline(string_pts, Color("#b88d65"), 3.2, true)

		var star_r := 15.0 if n <= 10 else (12.0 if n <= 15 else 10.0)
		for i in range(n):
			var t := float(i) / maxf(1.0, float(n - 1)) if n > 1 else 0.5
			var x := pad + t * usable
			var y_top := 10.0 + sin(t * PI) * 14.0
			var sway := sin(_time * 11.0) * 6.5 * _swing_amp if i == _swing_idx else 0.0
			var sc := Vector2(x + sway, y_top + star_r + 3.0)
			draw_line(Vector2(x, y_top), Vector2(sc.x, sc.y - star_r * 0.6), Color("#b88d65"), 2.0, true)

			var r_state: String = str(results[i])
			var fill := Color("#fff8eb")
			var rim := Color("#cfa982")
			if r_state == "right":
				fill = Color("#ffd94a")
				rim = Color("#d98f26")
			elif r_state == "wrong":
				fill = Color("#ffb57a")
				rim = Color("#c97236")

			var pop_mul := 1.0 + (sin(_pop_t * PI) * 0.55 if i == _pop_idx else 0.0)
			var cur_r := star_r * pop_mul
			if i == _pop_idx and _pop_t > 0.05:
				draw_circle(sc, cur_r * 1.35, Color(1.0, 0.90, 0.35, _pop_t * 0.45))
			var pts := PackedVector2Array()
			for k in range(10):
				var a := -PI * 0.5 + TAU * float(k) / 10.0
				var rad := cur_r if k % 2 == 0 else cur_r * 0.48
				pts.append(sc + Vector2(cos(a) * rad, sin(a) * rad))
			draw_colored_polygon(pts, fill)
			pts.append(pts[0])
			draw_polyline(pts, rim, 2.2, true)


# ------------------------------------------------------------------------------
# 3. FLOATING WOOL-CLOUD SPEECH BUBBLE (With Stitched Tail & Mood Animations!)
# ------------------------------------------------------------------------------
class FeltSpeechBubble extends Control:
	signal speaker_tapped

	var show_left_tail: bool = false
	var _panel: PanelContainer
	var _lbl: Label
	var _spk_btn: Button
	var _tail_color: Color = Color(1.0, 0.985, 0.945, 0.96)
	var _tail_rim: Color = Color("#e0be96")

	func _ready() -> void:
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		_panel = PanelContainer.new()
		_panel.add_theme_stylebox_override("panel", UIFactory.make_box(_tail_color, 34, 3, _tail_rim, 6, 18, 10, 5))
		UIFactory.add_stitch_to_panel(_panel, Color("#fcf4e6"), 34)
		_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		add_child(_panel)

		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 12)
		_panel.add_child(hb)

		_spk_btn = UIFactory.make_icon_circle_button("res://assets/ui/speaker.svg", "S", UIFactory.COL_YELLOW, 54)
		_spk_btn.pressed.connect(func():
			_spk_btn.pivot_offset = _spk_btn.size * 0.5
			var tw := create_tween()
			tw.tween_property(_spk_btn, "scale", Vector2(1.18, 0.86), 0.08)
			tw.tween_property(_spk_btn, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
			speaker_tapped.emit()
		)
		hb.add_child(_spk_btn)

		_lbl = UIFactory.make_label("...", 23, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		_lbl.custom_minimum_size = Vector2(220, 0)
		_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(_lbl)

	func _sync_layout() -> void:
		if not is_instance_valid(_panel):
			return
		var tail_pad := 18.0 if show_left_tail else 0.0
		_panel.position = Vector2(tail_pad, 0.0)
		var pmin := _panel.get_combined_minimum_size()
		_panel.size = pmin
		custom_minimum_size = Vector2(pmin.x + tail_pad, pmin.y)
		queue_redraw()

	func _draw() -> void:
		if not show_left_tail or not is_instance_valid(_panel):
			return
		var cy := _panel.size.y * 0.52
		var tx := 22.0
		# Soft drop shadow under speech tail
		var sh_pts := PackedVector2Array([Vector2(0.0, cy + 5.0), Vector2(tx + 2.0, cy - 11.0), Vector2(tx + 2.0, cy + 16.0)])
		draw_colored_polygon(sh_pts, Color(0.24, 0.16, 0.12, 0.14))
		# Outer warm rim triangle
		var rim_pts := PackedVector2Array([Vector2(0.0, cy), Vector2(tx + 3.0, cy - 15.0), Vector2(tx + 3.0, cy + 14.0)])
		draw_colored_polygon(rim_pts, _tail_rim)
		# Inner cream/gold wool fill blending seamlessly into the speech pill
		var fill_pts := PackedVector2Array([Vector2(5.0, cy), Vector2(tx + 12.0, cy - 11.0), Vector2(tx + 12.0, cy + 10.0)])
		draw_colored_polygon(fill_pts, _tail_color)

	func set_prompt(txt: String, mood: String = "ask") -> void:
		if not is_instance_valid(_lbl) or not is_instance_valid(_panel):
			return
		_lbl.text = txt
		var desired_w := clampf(float(txt.length()) * 28.0 + 48.0, 260.0, 540.0)
		_lbl.custom_minimum_size.x = desired_w

		if mood == "praise":
			_tail_color = Color("#fff5cc")
			_tail_rim = Color("#f0a830")
		elif mood == "oops":
			_tail_color = Color("#fff0e8")
			_tail_rim = Color("#eba07a")
		else:
			_tail_color = Color(1.0, 0.985, 0.945, 0.96)
			_tail_rim = Color("#e0be96")
		_panel.add_theme_stylebox_override("panel", UIFactory.make_box(_tail_color, 34, 3, _tail_rim, 6, 18, 10, 5))
		_sync_layout()
		call_deferred("_sync_layout")

		# Elastic toy pop animation whenever prompt/praise updates!
		pivot_offset = custom_minimum_size * 0.5
		if mood == "praise":
			scale = Vector2(0.90, 0.90)
			var tw := create_tween()
			tw.tween_property(self, "scale", Vector2(1.08, 1.08), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_ELASTIC)
		elif mood == "oops":
			var tw := create_tween()
			tw.tween_property(self, "rotation_degrees", -3.0, 0.07)
			tw.tween_property(self, "rotation_degrees", 3.0, 0.08)
			tw.tween_property(self, "rotation_degrees", 0.0, 0.08)
		else:
			scale = Vector2(0.92, 0.92)
			create_tween().tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ------------------------------------------------------------------------------
# 4. HANDCRAFTED ROUNDED HONEY-WOOD PLAY TABLE (Zero Sharp HTML Rectangles!)
# ------------------------------------------------------------------------------
class WoodenToyTray extends Control:
	func _draw_rounded_rect(r: Rect2, rad: float, col: Color, filled: bool = true, width: float = 2.5) -> void:
		var rr := minf(rad, minf(r.size.x, r.size.y) * 0.5)
		var pts := PackedVector2Array()
		var corners := [
			[Vector2(r.end.x - rr, r.position.y + rr), -PI * 0.5, 0.0],
			[Vector2(r.end.x - rr, r.end.y - rr), 0.0, PI * 0.5],
			[Vector2(r.position.x + rr, r.end.y - rr), PI * 0.5, PI],
			[Vector2(r.position.x + rr, r.position.y + rr), PI, PI * 1.5],
		]
		for c in corners:
			var cen: Vector2 = c[0]
			var a0: float = c[1]
			var a1: float = c[2]
			for s in range(7):
				var a := lerpf(a0, a1, float(s) / 6.0)
				pts.append(cen + Vector2(cos(a) * rr, sin(a) * rr))
		if filled:
			draw_colored_polygon(pts, col)
		else:
			pts.append(pts[0])
			draw_polyline(pts, col, width, true)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var margin_x := 26.0
		var tray_y := h * 0.26
		var tray_h := h * 0.70

		# Soft rounded tabletop drop shadow
		_draw_rounded_rect(Rect2(margin_x + 4.0, tray_y + 12.0, w - margin_x * 2.0, tray_h), 32.0, Color(0.22, 0.14, 0.09, 0.24), true)
		# Lower curved 3D wooden thickness lip
		_draw_rounded_rect(Rect2(margin_x, tray_y + 9.0, w - margin_x * 2.0, tray_h - 4.0), 30.0, Color("#a56c3b"), true)
		# Main warm honey-wood tabletop with rounded wooden corners
		var top_r := Rect2(margin_x, tray_y, w - margin_x * 2.0, tray_h - 11.0)
		_draw_rounded_rect(top_r, 30.0, Color("#d9a166"), true)
		# Subtle warm wood highlight along top bevel
		draw_line(Vector2(margin_x + 36.0, tray_y + 5.0), Vector2(w - margin_x - 36.0, tray_y + 5.0), Color(1.0, 0.92, 0.78, 0.45), 3.0, true)

		# Recessed plush cream wool-felt mat inlaid inside the wooden table
		var mat_r := Rect2(margin_x + 18.0, tray_y + 13.0, w - (margin_x + 18.0) * 2.0, tray_h - 36.0)
		_draw_rounded_rect(mat_r, 22.0, Color("#f9f0df"), true)
		# Cozy stitched embroidery border around felt mat
		var stitch_r := Rect2(mat_r.position + Vector2(7, 7), mat_r.size - Vector2(14, 14))
		_draw_rounded_rect(stitch_r, 17.0, Color("#d7b892"), false, 2.2)

		# Rounded wooden side carry handles with soft brass shine
		for side_x in [margin_x + 2.0, w - margin_x - 2.0]:
			var hy := tray_y + tray_h * 0.44
			draw_circle(Vector2(side_x, hy + 3.0), 15.0, Color("#8f5a2e"))
			draw_circle(Vector2(side_x, hy), 14.0, Color("#c98a50"))
			draw_circle(Vector2(side_x - 3.0, hy - 4.0), 4.0, Color(1.0, 0.92, 0.78, 0.55))


# ------------------------------------------------------------------------------
# 5. DRAGGABLE / TAPPABLE WOOL-FELT TOY (Hover Spotlight + Drag Trail + Juice!)
# ------------------------------------------------------------------------------
class DraggableFeltToy extends Control:
	signal toy_tapped(item_id: String, toy_node: Control)
	signal toy_hovered(item_id: String, global_pos: Vector2)
	signal toy_unhovered
	signal toy_drag_moved(global_pos: Vector2)
	signal toy_dropped(item_id: String, global_pos: Vector2, toy_node: Control)

	var item_id: String = ""
	var item_data: Dictionary = {}
	var art_size: int = 128
	var show_label: bool = false
	var label_text: String = ""
	var locked: bool = false

	var _spotlight: ToySpotlightMat
	var _visual_wrap: Control
	var _art: Control
	var _shadow: FeltPuppets.GroundShadow
	var _guide_arrow: GuideStarPointer
	var _dragging: bool = false
	var _pressed: bool = false
	var _hovered: bool = false
	var _hint_level: int = 0
	var _press_pos := Vector2.ZERO
	var _drag_offset := Vector2.ZERO
	var _home_pos := Vector2.ZERO
	var _bob_time: float = 0.0
	var _bob_phase: float = 0.0
	var _hover_lift: float = 0.0
	var _wobble_tween: Tween

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_bob_phase = randf() * TAU

		_spotlight = ToySpotlightMat.new()
		_spotlight.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_spotlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_spotlight)

		_shadow = FeltPuppets.GroundShadow.new()
		_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_shadow)

		_visual_wrap = Control.new()
		_visual_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_visual_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_visual_wrap)

		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_visual_wrap.add_child(vb)

		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art = UIFactory.make_item_visual(item_data, art_size, 5.4)
		_art.name = "_ItemArt"
		cc.add_child(_art)
		vb.add_child(cc)

		var is_text_card: bool = item_data.get("type", "") in ["letter", "word"]
		if show_label and not is_text_card and label_text != "":
			var pill := PanelContainer.new()
			pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1, 0.98, 0.93, 0.94), 12, 1, Color("#d6b58f"), 2, 10, 2, 1))
			pill.add_child(UIFactory.make_label(label_text, 16, UIFactory.COL_INK))
			vb.add_child(pill)

		_guide_arrow = GuideStarPointer.new()
		_guide_arrow.set_anchors_preset(Control.PRESET_TOP_WIDE)
		_guide_arrow.offset_top = -36
		_guide_arrow.offset_bottom = 14
		_guide_arrow.visible = false
		_guide_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_guide_arrow)

		mouse_entered.connect(_on_mouse_enter)
		mouse_exited.connect(_on_mouse_exit)

	func _on_mouse_enter() -> void:
		if locked or _dragging:
			return
		_hovered = true
		_spotlight.highlight = true
		_visual_wrap.pivot_offset = size * 0.5
		AudioMgr.sfx_hover()
		var tw := create_tween()
		tw.tween_property(_visual_wrap, "scale", Vector2(1.13, 1.13), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(_visual_wrap, "rotation_degrees", -4.5 if _bob_phase > PI else 4.5, 0.16).set_trans(Tween.TRANS_SINE)
		toy_hovered.emit(item_id, global_position + size * 0.5)

	func _on_mouse_exit() -> void:
		if not _hovered:
			return
		_hovered = false
		_spotlight.highlight = (_hint_level > 0)
		if not _dragging and not _pressed and not locked:
			var tw := create_tween()
			tw.tween_property(_visual_wrap, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE)
			tw.parallel().tween_property(_visual_wrap, "rotation_degrees", 0.0, 0.16).set_trans(Tween.TRANS_SINE)
		toy_unhovered.emit()

	func set_hint_glow(enabled: bool) -> void:
		set_hint_guide(1 if enabled else 0)

	func set_hint_guide(level: int) -> void:
		_hint_level = level
		if is_instance_valid(_art) and _art.material is ShaderMaterial:
			(_art.material as ShaderMaterial).set_shader_parameter("hint_glow", 1.0 if level > 0 else 0.0)
		if is_instance_valid(_spotlight):
			_spotlight.hint_mode = (level > 0)
			_spotlight.highlight = (level > 0 or _hovered)
		if is_instance_valid(_guide_arrow):
			_guide_arrow.visible = (level >= 2)

	func play_wrong_wobble() -> void:
		# Playful squishy cartoon jelly-wobble + gentle dim so toddlers immediately know to pick another!
		_dragging = false
		_pressed = false
		z_index = 0
		_visual_wrap.pivot_offset = size * 0.5
		if _wobble_tween and _wobble_tween.is_valid():
			_wobble_tween.kill()
		_wobble_tween = create_tween()
		_wobble_tween.tween_property(_visual_wrap, "position", Vector2.ZERO, 0.14).set_trans(Tween.TRANS_BACK)
		_wobble_tween.parallel().tween_property(_visual_wrap, "scale", Vector2(1.24, 0.76), 0.08).set_trans(Tween.TRANS_QUAD)
		_wobble_tween.parallel().tween_property(_visual_wrap, "rotation_degrees", -15.0, 0.08)
		_wobble_tween.tween_property(_visual_wrap, "scale", Vector2(0.86, 1.15), 0.09)
		_wobble_tween.parallel().tween_property(_visual_wrap, "rotation_degrees", 13.0, 0.09)
		_wobble_tween.tween_property(_visual_wrap, "scale", Vector2(1.07, 0.94), 0.08)
		_wobble_tween.parallel().tween_property(_visual_wrap, "rotation_degrees", -7.0, 0.08)
		_wobble_tween.tween_property(_visual_wrap, "scale", Vector2(0.94, 0.94), 0.14).set_trans(Tween.TRANS_ELASTIC)
		_wobble_tween.parallel().tween_property(_visual_wrap, "rotation_degrees", 0.0, 0.12)
		_wobble_tween.parallel().tween_property(self, "modulate", Color(0.88, 0.85, 0.82, 0.72), 0.22)

	func fade_away_unchosen() -> void:
		locked = true
		_spotlight.highlight = false
		_visual_wrap.pivot_offset = size * 0.5
		var tw := create_tween()
		tw.tween_property(_visual_wrap, "scale", Vector2(0.72, 0.72), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(self, "modulate:a", 0.22, 0.24)

	func return_home() -> void:
		_dragging = false
		_pressed = false
		z_index = 0
		var tw := create_tween()
		tw.tween_property(_visual_wrap, "position", Vector2.ZERO, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(_visual_wrap, "scale", Vector2.ONE, 0.22)
		tw.parallel().tween_property(_visual_wrap, "rotation_degrees", 0.0, 0.22)

	func _gui_input(event: InputEvent) -> void:
		if locked:
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pressed = true
				_dragging = false
				_press_pos = event.global_position
				_home_pos = global_position
				_drag_offset = event.global_position - (global_position + size * 0.5)
				_visual_wrap.pivot_offset = size * 0.5
				AudioMgr.sfx_grab()
				var tw := create_tween()
				tw.tween_property(_visual_wrap, "scale", Vector2(1.22, 0.90), 0.06)
				tw.tween_property(_visual_wrap, "scale", Vector2(1.18, 1.18), 0.10).set_trans(Tween.TRANS_BACK)
			else:
				if not _pressed:
					return
				_pressed = false
				if _dragging:
					_dragging = false
					z_index = 0
					var drop_dist := _press_pos.distance_to(event.global_position)
					if event.global_position.y < _home_pos.y + 10.0 and drop_dist > 45.0:
						toy_dropped.emit(item_id, event.global_position, self)
					else:
						return_home()
				else:
					# Quick tap — toddler friendly 1-tap play!
					create_tween().tween_property(_visual_wrap, "scale", Vector2.ONE, 0.10)
					toy_tapped.emit(item_id, self)
		elif event is InputEventMouseMotion and _pressed:
			if not _dragging and _press_pos.distance_to(event.global_position) > 18.0:
				_dragging = true
				z_index = 40
			if _dragging:
				var gp: Vector2 = (event as InputEventMouseMotion).global_position
				var delta_global: Vector2 = gp - (_home_pos + size * 0.5) - _drag_offset
				_visual_wrap.position = delta_global
				_visual_wrap.scale = Vector2(1.22, 1.22)
				_visual_wrap.rotation_degrees = clampf(delta_global.x * 0.04, -14.0, 14.0)
				toy_drag_moved.emit(gp)

	func _process(delta: float) -> void:
		_bob_time += delta
		var target_lift := -12.0 if (_hovered and not locked) else 0.0
		_hover_lift = lerpf(_hover_lift, target_lift, clampf(delta * 12.0, 0.0, 1.0))
		if not _dragging and not _pressed:
			var hint_hop := -absf(sin(_bob_time * 5.2)) * 10.0 if _hint_level > 0 else 0.0
			_visual_wrap.position.y = sin(_bob_time * 2.4 + _bob_phase) * 3.5 + _hover_lift + hint_hop
		if is_instance_valid(_shadow):
			var sh_sc := 0.55 if _dragging else (0.86 if _hovered else 1.0)
			_shadow.set("shadow_scale", sh_sc)
			_shadow.queue_redraw()


class ToySpotlightMat extends Control:
	var highlight: bool = false
	var hint_mode: bool = false
	var _alpha: float = 0.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		var target := 1.0 if highlight else 0.0
		if absf(_alpha - target) > 0.008 or _alpha > 0.01:
			_alpha = lerpf(_alpha, target, clampf(delta * 10.0, 0.0, 1.0))
			queue_redraw()

	func _draw() -> void:
		if _alpha <= 0.02:
			return
		var cx := size.x * 0.5
		var cy := size.y * 0.86
		var pulse := 1.0 + sin(_t * 6.5) * 0.07
		var rx := size.x * 0.42 * pulse
		var ry := size.y * 0.13 * pulse
		var col := Color("#ffd23f") if hint_mode else Color("#ffbe55")
		var pts := PackedVector2Array()
		for i in range(28):
			var a := TAU * float(i) / 28.0
			pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
		draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.34 * _alpha))
		pts.append(pts[0])
		draw_polyline(pts, Color(col.r, col.g, col.b, 0.88 * _alpha), 3.0, true)


class GuideStarPointer extends Control:
	var _t: float = 0.0

	func _process(delta: float) -> void:
		if visible:
			_t += delta
			queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.5 + sin(_t * 7.5) * 7.0
		# Cute bouncing golden wool star + downward pointer!
		var glow_r := 21.0 + sin(_t * 7.5) * 2.5
		draw_circle(Vector2(cx, cy), glow_r, Color(1.0, 0.88, 0.30, 0.32))
		var pts := PackedVector2Array()
		for i in range(10):
			var a := -PI * 0.5 + TAU * float(i) / 10.0
			var rad := 16.0 if i % 2 == 0 else 7.8
			pts.append(Vector2(cx + cos(a) * rad, cy + sin(a) * rad))
		draw_colored_polygon(pts, Color("#ffe04d"))
		pts.append(pts[0])
		draw_polyline(pts, Color("#d9821e"), 2.4, true)
		# Small rounded triangle pointing down at the toy
		var tri := PackedVector2Array([Vector2(cx - 8, cy + 16), Vector2(cx + 8, cy + 16), Vector2(cx, cy + 26)])
		draw_colored_polygon(tri, Color("#f29d35"))


# ------------------------------------------------------------------------------
# 6. PHYSICS BOUNCING FELT BALL FX (Real Gravity + Tappable Mid-Air Kicks!!)
# ------------------------------------------------------------------------------
class PhysicsBouncingBall extends Control:
	var vel := Vector2(180.0, -340.0)
	var floor_y: float = 680.0
	var max_x: float = 980.0
	var life: float = 2.0
	var _art: Control

	func setup(item_data: Dictionary, start_pos: Vector2, vp_size: Vector2) -> void:
		custom_minimum_size = Vector2(98, 98)
		size = Vector2(98, 98)
		pivot_offset = Vector2(49, 49)
		global_position = start_pos - Vector2(49, 49)
		floor_y = vp_size.y - 105.0
		max_x = vp_size.x - 56.0
		vel = Vector2(randf_range(160.0, 260.0) * (1.0 if randf() > 0.5 else -1.0), -380.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_art = UIFactory.make_item_visual(item_data, 90, 4.5)
		_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_art)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			vel.y = -460.0
			vel.x = randf_range(-260.0, 260.0)
			life = maxf(life, 1.4)
			AudioMgr.sfx_boing()
			var tw := create_tween()
			tw.tween_property(self, "scale", Vector2(1.30, 0.74), 0.06)
			tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC)
			accept_event()

	func _process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			queue_free()
			return
		vel.y += 1180.0 * delta
		global_position += vel * delta
		rotation_degrees += vel.x * delta * 0.9
		if global_position.y + 49.0 > floor_y:
			global_position.y = floor_y - 49.0
			vel.y = -absf(vel.y) * 0.78
			AudioMgr.sfx_click()
			var tw := create_tween()
			tw.tween_property(self, "scale", Vector2(1.24, 0.78), 0.06)
			tw.tween_property(self, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_ELASTIC)
		if global_position.x < 12.0:
			global_position.x = 12.0
			vel.x = absf(vel.x) * 0.85
		elif global_position.x > max_x - 49.0:
			global_position.x = max_x - 49.0
			vel.x = -absf(vel.x) * 0.85
		if life < 0.35:
			modulate.a = life / 0.35


# ------------------------------------------------------------------------------
# 7. HANDCRAFTED SPINNING WOOL-FELT RECORD PLAYER (Music Party Stage!)
# ------------------------------------------------------------------------------
class FeltRecordPlayer extends Control:
	signal toggle_play_pressed

	var is_playing: bool = false
	var disc_color: Color = Color("#ff8ea8")
	var song_title: String = ""

	var _angle: float = 0.0
	var _arm_t: float = 0.0
	var _btn: Button

	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()
		_btn = Button.new()
		_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		_btn.offset_left = -86
		_btn.offset_top = -84
		_btn.offset_right = -18
		_btn.offset_bottom = -16
		UIFactory.style_button(_btn, UIFactory.COL_GREEN, 34, UIFactory.COL_GREEN_DEEP, 22, 5, true)
		_btn.text = "▶"
		_btn.pressed.connect(func(): toggle_play_pressed.emit())
		add_child(_btn)

	func set_state(playing: bool, col: Color, title: String) -> void:
		is_playing = playing
		disc_color = col
		song_title = title
		if is_instance_valid(_btn):
			_btn.text = "■" if playing else "▶"
			UIFactory.style_button(_btn, UIFactory.COL_PINK if playing else UIFactory.COL_GREEN, 34, Color(0, 0, 0, 0), 22, 5, true)
		queue_redraw()

	func _process(delta: float) -> void:
		if is_playing:
			_angle += delta * 2.4
			_arm_t = minf(1.0, _arm_t + delta * 4.5)
		else:
			_arm_t = maxf(0.0, _arm_t - delta * 4.5)
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		# Soft tabletop shadow
		draw_rect(Rect2(14, 18, w - 20, h - 18), Color(0.24, 0.16, 0.12, 0.24), true)
		# Warm honey-wood turntable cabinet
		draw_rect(Rect2(8, 12, w - 16, h - 16), Color("#b07846"), true)
		draw_rect(Rect2(8, 6, w - 16, h - 22), Color("#dda56b"), true)
		# Cream wool-felt top deck inlaid
		draw_rect(Rect2(20, 18, w - 40, h - 44), Color("#fdf3e1"), true)
		draw_rect(Rect2(26, 24, w - 52, h - 56), Color("#d6b58f"), false, 2.2)

		# Spinning yarn vinyl disc on left-center of deck!
		var dc := Vector2(w * 0.40, h * 0.48)
		var dr := minf(w * 0.29, h * 0.36)
		draw_circle(dc + Vector2(2, 4), dr * 1.03, Color(0.24, 0.16, 0.12, 0.20))
		draw_circle(dc, dr, disc_color)
		# Yarn groove rings spinning!
		for g in [0.84, 0.66, 0.48]:
			draw_arc(dc, dr * g, _angle, _angle + PI * 1.35, 28, disc_color.lightened(0.22), 2.5, true)
			draw_arc(dc, dr * g, _angle + PI * 1.5, _angle + PI * 1.9, 12, disc_color.darkened(0.18), 2.2, true)
		# Cream stitched center label + spindle
		draw_circle(dc, dr * 0.34, Color("#fff7e6"))
		draw_arc(dc, dr * 0.28, 0, TAU, 24, disc_color.darkened(0.25), 2.0, true)
		draw_circle(dc, 6.0, Color("#5b3b2e"))

		# Wooden tonearm swinging smoothly onto the spinning record
		var pivot := Vector2(w * 0.78, h * 0.26)
		var arm_ang := lerpf(0.22, 0.72, _arm_t)
		var tip := pivot + Vector2(-sin(arm_ang), cos(arm_ang)) * (dr * 1.05)
		draw_circle(pivot, 14.0, Color("#b8804c"))
		draw_line(pivot, tip, Color("#6e4c36"), 6.0, true)
		draw_circle(tip, 8.0, Color("#ef7c72"))

		# Speaker grille dots on right side (pulses gently when playing!)
		var pulse := 1.0 + (sin(_angle * 3.0) * 0.16 if is_playing else 0.0)
		var sc := Vector2(w * 0.80, h * 0.48)
		for row in range(-1, 2):
			for col in range(-1, 2):
				draw_circle(sc + Vector2(float(col) * 14.0, float(row) * 12.0), 3.6 * pulse, Color("#c7a27c"))


# ------------------------------------------------------------------------------
# 8. COLORFUL YARN VINYL DISC BUTTON (Song Crate Item!)
# ------------------------------------------------------------------------------
class YarnDiscButton extends Button:
	var disc_color: Color = Color("#ff9eb5")
	var unlocked: bool = true
	var is_current: bool = false
	var title_str: String = ""

	func _ready() -> void:
		custom_minimum_size = Vector2(138, 148)
		flat = true
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var lbl := UIFactory.make_label(title_str, 15, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true)
		lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		lbl.offset_top = -36
		lbl.offset_bottom = 0
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lbl)

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := 56.0
		var r := 48.0
		if is_current:
			draw_circle(Vector2(cx, cy), r + 7.0, Color(1.0, 0.84, 0.25, 0.85))
		draw_circle(Vector2(cx, cy + 4.0), r, Color(0.24, 0.16, 0.12, 0.22))
		var base := disc_color if unlocked else Color("#cfc5b8")
		draw_circle(Vector2(cx, cy), r, base)
		draw_arc(Vector2(cx, cy), r * 0.78, 0, TAU, 32, base.lightened(0.22), 2.4, true)
		draw_arc(Vector2(cx, cy), r * 0.56, 0, TAU, 28, base.darkened(0.18), 2.0, true)
		draw_circle(Vector2(cx, cy), r * 0.34, Color("#fff8ec"))
		if unlocked:
			draw_circle(Vector2(cx, cy), 6.0, Color("#5b3b2e"))
		else:
			# Little golden ribbon bow lock
			draw_rect(Rect2(cx - 10, cy - 6, 20, 15), Color("#e3ae4b"), true)
			draw_arc(Vector2(cx, cy - 6), 6.5, PI, TAU, 14, Color("#b88228"), 3.0, true)
