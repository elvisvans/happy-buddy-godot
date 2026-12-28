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

	var kind: String = "cottage" # cottage | balloon | treehouse | jukebox | quietbook | memory
	var label_text: String = ""
	var badge_text: String = ""
	var label_font_size: int = 18
	var badge_font_size: int = 15

	var _time: float = 0.0
	var _phase: float = 0.0
	var _hovered: bool = false
	var _shadow: FeltPuppets.GroundShadow
	var _art: LandmarkArt
	var _touch_fx: FeltPuppets.TouchLovePuff
	var _tag_lbl: Label
	var _badge_lbl: Label
	var _btn: Button

	func _ready() -> void:
		_phase = randf() * TAU

		_shadow = FeltPuppets.GroundShadow.new()
		_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_shadow.offset_bottom = -32
		_shadow.configure(0.89 if kind != "balloon" else 0.93, 0.80 if kind != "balloon" else 0.56, 0.22 if kind != "balloon" else 0.16)
		_shadow.set_surface_tone("grass")
		add_child(_shadow)

		_art = LandmarkArt.new()
		_art.kind = kind
		_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_art.offset_bottom = -32
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_art)

		_touch_fx = FeltPuppets.TouchLovePuff.new()
		_touch_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_touch_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_touch_fx)

		# Cozy stitched wooden/felt ribbon sign under the toy landmark
		var tag_center := CenterContainer.new()
		tag_center.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		tag_center.offset_top = -40
		tag_center.offset_bottom = 2
		tag_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tag_center)

		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pad_x := 10 if label_font_size <= 16 else 14
		var pad_y := 4 if label_font_size <= 16 else 5
		pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff7e6"), 18, 2, Color("#cfa77c"), 4, pad_x, pad_y, 3))
		UIFactory.add_stitch_to_panel(pill, Color("#fff7e6"), 18)
		tag_center.add_child(pill)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 5 if label_font_size <= 16 else 6)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(hb)

		_tag_lbl = UIFactory.make_label(label_text, label_font_size, UIFactory.COL_INK)
		_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(_tag_lbl)

		if badge_text != "":
			_badge_lbl = UIFactory.make_label(badge_text, badge_font_size, Color("#cf6a26"))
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
		_btn.mouse_entered.connect(func():
			_hovered = true
			pivot_offset = size * 0.5
			create_tween().tween_property(self, "scale", Vector2(1.07, 1.07), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
		_btn.mouse_exited.connect(func():
			_hovered = false
			pivot_offset = size * 0.5
			create_tween().tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE)
		)
		_btn.pressed.connect(func():
			pivot_offset = size * 0.5
			var tw := create_tween()
			tw.tween_property(self, "scale", Vector2(1.14, 0.88), 0.08)
			tw.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
			if is_instance_valid(_touch_fx):
				_touch_fx.burst(Vector2(size.x * 0.5, size.y * 0.36))
			activated.emit(global_position + size * 0.5)
		)
		add_child(_btn)

	func _process(delta: float) -> void:
		_time += delta
		var pt := _time + _phase
		_art.anim_time = pt
		var lift := 0.0
		if kind == "balloon":
			var bob := sin(pt * 1.75)
			_art.position.y = bob * 7.5 + (-5.0 if _hovered else 0.0)
			_art.position.x = sin(pt * 0.95) * 4.0
			_art.rotation_degrees = sin(pt * 1.25) * 3.8
			lift = clampf(0.45 + (-bob * 0.5 + 0.5) * 0.38, 0.25, 0.92)
		else:
			var sway := sin(pt * 2.0)
			_art.position.y = sway * 2.4 + (-4.0 if _hovered else 0.0)
			_art.rotation_degrees = sin(pt * 1.15) * 1.6
			lift = 0.28 if _hovered else clampf((-sway * 0.5 + 0.5) * 0.12, 0.0, 0.18)
		if is_instance_valid(_shadow):
			_shadow.set_dynamic(1.04 if _hovered else 1.0, lift)
		_art.pivot_offset = _art.size * 0.5
		_art.queue_redraw()


class LandmarkArt extends Control:
	const LANDMARK_PHOTOS := {
		"cottage": "res://assets/felt/landmarks/cottage.png",
		"balloon": "res://assets/felt/landmarks/balloon.png",
		"treehouse": "res://assets/felt/landmarks/treehouse.png",
		"jukebox": "res://assets/felt/landmarks/jukebox.png",
		"quietbook": "res://assets/felt/landmarks/quietbook.png",
	}

	var kind: String = "cottage"
	var anim_time: float = 0.0
	var _photo: TextureRect
	var _mem_cards: Array = []

	func _ready() -> void:
		if kind == "memory":
			_build_memory_cards()
			resized.connect(_layout_memory_cards)
			_layout_memory_cards()
			return
		var path: String = LANDMARK_PHOTOS.get(kind, "")
		var tex := UIFactory.load_tex(path)
		if tex:
			_photo = TextureRect.new()
			_photo.texture = tex
			_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_photo.offset_left = 4
			_photo.offset_right = -4
			_photo.offset_top = 4
			_photo.offset_bottom = -4
			_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_photo)

	func _build_memory_cards() -> void:
		var star_res := UIFactory.resolve_felt_path("res://assets/ui/star.svg")
		var brain_res := UIFactory.resolve_felt_path("res://assets/ui/brain.svg")
		var specs := [
			{"bg": Color("#d6ecff"), "rim": Color("#7cb2de"), "icon": brain_res["path"], "rot": -10.0},
			{"bg": Color("#fce6b4"), "rim": Color("#dfaa56"), "icon": star_res["path"], "rot": 9.0},
		]
		for spec in specs:
			var card := PanelContainer.new()
			card.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_theme_stylebox_override("panel", UIFactory.make_box(spec["bg"], 18, 3, spec["rim"], 5, 6, 6, 4))
			UIFactory.add_stitch_to_panel(card, spec["bg"], 18)
			card.rotation_degrees = float(spec["rot"])
			var cc := CenterContainer.new()
			cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cc.add_child(UIFactory.make_tex_rect(spec["icon"], Vector2(40, 40), true, 3.0))
			card.add_child(cc)
			add_child(card)
			_mem_cards.append(card)

	func _layout_memory_cards() -> void:
		if _mem_cards.size() < 2:
			return
		var w := size.x if size.x > 10.0 else 160.0
		var h := size.y if size.y > 10.0 else 156.0
		var cw := clampf(w * 0.44, 52.0, 96.0)
		var ch := clampf(h * 0.62, 60.0, 114.0)
		var c0: Control = _mem_cards[0]
		var c1: Control = _mem_cards[1]
		c0.size = Vector2(cw, ch)
		c0.pivot_offset = c0.size * 0.5
		c0.position = Vector2(w * 0.5 - cw * 0.82, h * 0.5 - ch * 0.54)
		c1.size = Vector2(cw, ch)
		c1.pivot_offset = c1.size * 0.5
		c1.position = Vector2(w * 0.5 - cw * 0.16, h * 0.5 - ch * 0.44)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var cx := w * 0.5
		var s := minf(w, h)
		# Delicate live ambient micro-accents over real needle-felted wool landmark plushies!
		if kind == "cottage":
			for sm_i in range(3):
				var ph := fmod(anim_time * 0.45 + float(sm_i) * 0.33, 1.0)
				var sm_pos := Vector2(cx + s * 0.24 + sin(ph * 5.0 + float(sm_i)) * 5.0, h * (0.14 - ph * 0.14))
				draw_circle(sm_pos, 5.5 + ph * 5.0, Color(1, 0.99, 0.95, sin(ph * PI) * 0.72))
		elif kind == "jukebox":
			var ny := h * 0.14 + sin(anim_time * 3.6) * 5.0
			draw_circle(Vector2(cx + s * 0.22, ny + 8.0), 5.5, Color("#ff7c9d", 0.9))
			draw_line(Vector2(cx + s * 0.22 + 4.5, ny + 8.0), Vector2(cx + s * 0.22 + 4.5, ny - 12.0), Color("#ff7c9d", 0.9), 3.0, true)
			draw_line(Vector2(cx + s * 0.22 + 4.5, ny - 12.0), Vector2(cx + s * 0.22 + 14.0, ny - 8.0), Color("#ff7c9d", 0.9), 3.4, true)
		elif kind in ["quietbook", "memory"]:
			var twinkle := 0.45 + 0.55 * (sin(anim_time * 3.2) * 0.5 + 0.5)
			var sp := Vector2(cx + s * 0.24, h * 0.18)
			var pts := PackedVector2Array()
			for i in range(8):
				var a := -PI * 0.5 + TAU * float(i) / 8.0
				var rr := (7.5 if i % 2 == 0 else 3.2) * twinkle
				pts.append(sp + Vector2(cos(a) * rr, sin(a) * rr))
			draw_colored_polygon(pts, Color(1.0, 0.90, 0.40, twinkle * 0.9))


# ------------------------------------------------------------------------------
# 2. HANGING STITCHED WOOL-PLUSH STAR GARLAND (Replaces Polygon Score Pill!)
# ------------------------------------------------------------------------------
class StarGarland extends Control:
	var results: Array = []
	var _time: float = 0.0
	var _swing_idx: int = -1
	var _swing_amp: float = 0.0
	var _pop_idx: int = -1
	var _pop_t: float = 0.0

	static var _cream_star_tex: Texture2D = null

	static func _get_cream_star_tex(gold_tex: Texture2D) -> Texture2D:
		if _cream_star_tex != null:
			return _cream_star_tex
		if gold_tex == null:
			return null
		var img := gold_tex.get_image()
		if img == null:
			return null
		var copy := img.duplicate() as Image
		if copy.is_compressed():
			copy.decompress()
		copy.resize(96, 96, Image.INTERPOLATE_BILINEAR)
		for y in range(copy.get_height()):
			for x in range(copy.get_width()):
				var c := copy.get_pixel(x, y)
				if c.a > 0.01:
					var lum := clampf(c.r * 0.30 + c.g * 0.59 + c.b * 0.11, 0.0, 1.0)
					# Remap golden wool brightness into soft unlit warm cream merino wool
					var shade := lerpf(0.84, 1.0, lum)
					copy.set_pixel(x, y, Color(0.98 * shade, 0.94 * shade, 0.86 * shade, c.a))
		_cream_star_tex = ImageTexture.create_from_image(copy)
		return _cream_star_tex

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

	func _calc_star_radius(n: int, usable: float) -> float:
		var base_r := 18.0 if n <= 10 else (15.0 if n <= 15 else 13.0)
		if n <= 1:
			return base_r
		var max_r := (usable / maxf(1.0, float(n - 1))) * 0.46
		return minf(base_r, maxf(10.0, max_r))

	func get_slot_global_pos(index: int) -> Vector2:
		var n := maxi(1, results.size())
		var pad := minf(28.0, maxf(14.0, size.x * 0.08))
		var usable := maxf(40.0, size.x - pad * 2.0)
		var t := float(clampi(index, 0, n - 1)) / maxf(1.0, float(n - 1)) if n > 1 else 0.5
		var x := pad + t * usable
		var sag := sin(t * PI) * 14.0
		var star_r := _calc_star_radius(n, usable)
		return global_position + Vector2(x, 12.0 + sag + star_r + 3.0)

	func _process(delta: float) -> void:
		_time += delta
		var dirty := false
		if _swing_amp > 0.01:
			_swing_amp = maxf(0.0, _swing_amp - delta * 1.3)
			dirty = true
		if _pop_t > 0.01:
			_pop_t = maxf(0.0, _pop_t - delta * 2.2)
			dirty = true
		if dirty:
			queue_redraw()

	func _draw() -> void:
		var n := results.size()
		if n <= 0:
			return
		var pad := minf(28.0, maxf(14.0, size.x * 0.08))
		var usable := maxf(40.0, size.x - pad * 2.0)
		var gold_tex := UIFactory.load_tex("res://assets/felt/ui/star.png")
		var cream_tex := _get_cream_star_tex(gold_tex)

		# 1. Warm braided twine cord with soft shadow and twist highlights
		var cord_pts := PackedVector2Array()
		var cord_sh_pts := PackedVector2Array()
		var steps := 32
		for i in range(steps + 1):
			var t := float(i) / float(steps)
			var x := lerpf(6.0, size.x - 6.0, t)
			var y := 11.0 + sin(t * PI) * 14.0
			cord_pts.append(Vector2(x, y))
			cord_sh_pts.append(Vector2(x, y + 2.2))
		draw_polyline(cord_sh_pts, Color(0.28, 0.19, 0.14, 0.18), 5.0, true)
		draw_polyline(cord_pts, Color("#9e7047"), 4.2, true)
		for i in range(steps):
			var p0 := cord_pts[i]
			var p1 := cord_pts[i + 1]
			var strand_col := Color("#e4be92") if i % 2 == 0 else Color("#b9875b")
			var off := Vector2(0.0, -0.7 if i % 2 == 0 else 0.7)
			draw_line(p0 + off, p1 - off, strand_col, 2.0, true)
		# End felt/wood cord knots
		for end_pt in [cord_pts[0], cord_pts[cord_pts.size() - 1]]:
			draw_circle(end_pt + Vector2(0, 1.5), 5.2, Color(0.28, 0.19, 0.14, 0.22))
			draw_circle(end_pt, 4.8, Color("#c78f59"))
			draw_circle(end_pt + Vector2(-1.2, -1.2), 1.8, Color("#f2d5b2", 0.75))

		# 2. Hanging wool-plush stars with felt loops & wooden bead knots
		var star_r := _calc_star_radius(n, usable)
		for i in range(n):
			var t := float(i) / maxf(1.0, float(n - 1)) if n > 1 else 0.5
			var x := pad + t * usable
			var y_top := 11.0 + sin(t * PI) * 14.0
			var sway := sin(_time * 11.0) * 6.5 * _swing_amp if i == _swing_idx else 0.0
			var sc := Vector2(x + sway, y_top + star_r + 4.0)

			var r_state: String = str(results[i])
			var pop_mul := 1.0 + (sin(_pop_t * PI) * 0.55 if i == _pop_idx else 0.0)
			var cur_r := star_r * pop_mul

			# Felt hanging loop & vertical twine hanger
			var loop_top := Vector2(x, y_top)
			var loop_bot := Vector2(sc.x, sc.y - cur_r * 0.78)
			draw_line(loop_top, loop_bot, Color("#b08156"), 2.4, true)
			draw_arc(Vector2(sc.x, sc.y - cur_r * 0.84), 4.0, 0.0, TAU, 14, Color("#e8d3b5"), 2.0, true)

			# Warm wooden/felt bead knot on the braided cord
			var bead_col := Color("#f2b64e") if r_state == "right" else (Color("#eb9872") if r_state == "wrong" else Color("#cfa278"))
			draw_circle(loop_top + Vector2(0, 1.5), 4.6, Color(0.28, 0.19, 0.14, 0.22))
			draw_circle(loop_top, 4.4, bead_col)
			draw_circle(loop_top + Vector2(-1.1, -1.2), 1.6, Color(1.0, 0.97, 0.90, 0.75))

			# Joyful pop burst aura & mini sparkle puffs
			if i == _pop_idx and _pop_t > 0.04:
				draw_circle(sc, cur_r * 1.48, Color(1.0, 0.89, 0.34, _pop_t * 0.42))
				draw_arc(sc, cur_r * (1.2 + (1.0 - _pop_t) * 0.65), 0.0, TAU, 24, Color(1.0, 0.94, 0.55, _pop_t * 0.75), 2.5, true)
				for k in range(6):
					var ka := TAU * float(k) / 6.0 + _pop_t * 2.4
					var kp := sc + Vector2(cos(ka), sin(ka)) * (cur_r * (1.05 + (1.0 - _pop_t) * 0.85))
					draw_circle(kp, 3.2 * _pop_t, Color(1.0, 0.92, 0.45, _pop_t * 0.9))

			# State-specific warm aura & wool-plush star texture
			var star_sz := Vector2(cur_r * 2.15, cur_r * 2.15)
			var dst := Rect2(sc - star_sz * 0.5, star_sz)
			var sh_dst := Rect2(sc - star_sz * 0.5 + Vector2(0.0, 2.5), star_sz)

			if r_state == "right":
				draw_circle(sc, cur_r * 1.12, Color(1.0, 0.86, 0.32, 0.28))
				if gold_tex:
					draw_texture_rect(gold_tex, sh_dst, false, Color(0.26, 0.16, 0.10, 0.22))
					draw_texture_rect(gold_tex, dst, false, Color(1.04, 1.0, 0.94, 1.0))
				# Gentle golden stitch/sparkle glint on earned stars
				draw_circle(sc + Vector2(-cur_r * 0.36, -cur_r * 0.36), 2.4, Color(1.0, 0.99, 0.88, 0.85))
			elif r_state == "wrong":
				draw_circle(sc, cur_r * 1.02, Color(0.96, 0.65, 0.48, 0.18))
				var use_tex := cream_tex if cream_tex != null else gold_tex
				if use_tex:
					draw_texture_rect(use_tex, sh_dst, false, Color(0.26, 0.16, 0.10, 0.18))
					draw_texture_rect(use_tex, dst, false, Color("#f7ab84"))
			else:
				var use_tex := cream_tex if cream_tex != null else gold_tex
				if use_tex:
					draw_texture_rect(use_tex, sh_dst, false, Color(0.26, 0.16, 0.10, 0.14))
					draw_texture_rect(use_tex, dst, false, Color(1.0, 0.98, 0.94, 0.92))


# ------------------------------------------------------------------------------
# 3. FLOATING WOOL-CLOUD SPEECH BUBBLE (With Stitched Tail & Mood Animations!)
# ------------------------------------------------------------------------------
class FeltSpeechBubble extends Control:
	signal speaker_tapped

	var show_left_tail: bool = false
	var max_bubble_width: float = 0.0
	var font_size: int = 23
	var speaker_size: int = 54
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
		_panel.minimum_size_changed.connect(_sync_layout)
		add_child(_panel)

		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 10 if speaker_size < 52 else 12)
		_panel.add_child(hb)

		_spk_btn = UIFactory.make_icon_circle_button("res://assets/ui/speaker.svg", "S", UIFactory.COL_YELLOW, speaker_size)
		_spk_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_spk_btn.pressed.connect(func():
			_spk_btn.pivot_offset = _spk_btn.size * 0.5
			var tw := create_tween()
			tw.tween_property(_spk_btn, "scale", Vector2(1.18, 0.86), 0.08)
			tw.tween_property(_spk_btn, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)
			speaker_tapped.emit()
		)
		hb.add_child(_spk_btn)

		_lbl = UIFactory.make_label("...", font_size, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		_lbl.custom_minimum_size = Vector2(200, 0)
		_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(_lbl)

	func _sync_layout() -> void:
		if not is_instance_valid(_panel):
			return
		var tail_pad := 18.0 if show_left_tail else 0.0
		_panel.position = Vector2(tail_pad, 0.0)
		_panel.reset_size()
		var pmin := _panel.get_combined_minimum_size()
		_panel.size = pmin
		custom_minimum_size = Vector2(pmin.x + tail_pad, pmin.y)
		queue_redraw()

	func _draw() -> void:
		if not show_left_tail or not is_instance_valid(_panel):
			return
		var cy := _panel.size.y * 0.52
		var tx := 22.0
		var sh_col := Color(0.24, 0.16, 0.12, 0.16)
		# Soft puffy wool-cloud speech tail (layered round felt puffs, zero sharp triangles!)
		var puffs := [
			[Vector2(tx + 3.0, cy + 1.0), 13.5],
			[Vector2(tx - 6.0, cy + 2.5), 9.2],
			[Vector2(tx - 15.0, cy + 4.5), 5.6],
		]
		for p in puffs:
			var pc: Vector2 = p[0]
			var pr: float = p[1]
			draw_circle(pc + Vector2(0.0, 3.2), pr + 2.2, sh_col)
		for p in puffs:
			var pc: Vector2 = p[0]
			var pr: float = p[1]
			draw_circle(pc + Vector2(0.0, 1.4), pr + 2.4, _tail_rim)
		for p in puffs:
			var pc: Vector2 = p[0]
			var pr: float = p[1]
			draw_circle(pc, pr, _tail_color)
			draw_circle(pc + Vector2(-pr * 0.25, -pr * 0.28), pr * 0.46, Color(1.0, 0.995, 0.98, 0.42))

	func set_prompt(txt: String, mood: String = "ask") -> void:
		if not is_instance_valid(_lbl) or not is_instance_valid(_panel):
			return
		# Gently step down font size on very long Level 3 / bilingual prompts so bubble stays compact
		var use_fsz := font_size
		if txt.length() > 86:
			use_fsz = maxi(15, font_size - 5)
		elif txt.length() > 48:
			use_fsz = maxi(17, font_size - 3)
		_lbl.add_theme_font_size_override("font_size", use_fsz)
		_lbl.text = txt

		var max_lbl_w := 560.0
		var tail_extra := 20.0 if show_left_tail else 0.0
		var chrome_w := float(speaker_size) + 64.0 + tail_extra
		if max_bubble_width > 160.0:
			max_lbl_w = minf(560.0, maxf(160.0, max_bubble_width - chrome_w))
		elif is_inside_tree():
			var vp_w := get_viewport_rect().size.x
			if vp_w > 120.0:
				max_lbl_w = minf(560.0, maxf(160.0, vp_w - chrome_w - 28.0))
		var min_lbl_w := minf(240.0, max_lbl_w)
		var f := _lbl.get_theme_font("font")
		var raw_w := (f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, use_fsz).x + 28.0) if f else (float(txt.length()) * float(use_fsz) + 40.0)
		var desired_w := clampf(raw_w, min_lbl_w, max_lbl_w)
		_lbl.custom_minimum_size = Vector2(desired_w, 0.0)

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
# 4. HANDCRAFTED ROUNDED HONEY-WOOD PLAY TABLE (Sculpted Bevel + Quilted Felt Mat!)
# ------------------------------------------------------------------------------
class WoodenToyTray extends Control:
	var top_lip_ratio: float = 0.26
	var side_margin: float = 26.0

	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()

	func _rounded_rect_pts(r: Rect2, rad: float) -> PackedVector2Array:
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
		return pts

	func _draw_rounded_rect(r: Rect2, rad: float, col: Color) -> void:
		draw_colored_polygon(_rounded_rect_pts(r, rad), col)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var margin_x := side_margin
		var tray_y := h * top_lip_ratio
		var tray_h := h * (0.96 - top_lip_ratio)

		# Soft multi-layer warm feathered cocoa tabletop shadow
		for sh_i in range(3):
			var pad := float(sh_i) * 5.0
			var al := 0.11 - float(sh_i) * 0.028
			_draw_rounded_rect(Rect2(margin_x - pad + 2.0, tray_y + 11.0 + float(sh_i) * 3.0, w - (margin_x - pad) * 2.0, tray_h + pad * 0.5), 34.0 + pad, Color(0.32, 0.19, 0.10, al))
		# Lower curved 3D wooden thickness lip + darker underside
		_draw_rounded_rect(Rect2(margin_x, tray_y + 10.0, w - margin_x * 2.0, tray_h - 4.0), 30.0, Color("#9a6031"))
		# Main warm honey-wood tabletop with rounded wooden corners + sculpted bevel
		var top_r := Rect2(margin_x, tray_y, w - margin_x * 2.0, tray_h - 11.0)
		_draw_rounded_rect(top_r, 30.0, Color("#d4985a"))
		_draw_rounded_rect(Rect2(top_r.position + Vector2(3, 2), top_r.size - Vector2(6, 7)), 27.0, Color("#dfa76c"))
		# Top-left studio bevel highlight & warm wood-grain ribbons
		draw_line(Vector2(margin_x + 38.0, tray_y + 5.5), Vector2(w - margin_x - 38.0, tray_y + 5.5), Color(1.0, 0.94, 0.80, 0.50), 3.2, true)
		for gi in range(4):
			var gy := tray_y + 14.0 + float(gi) * (tray_h * 0.20)
			if gy > top_r.end.y - 10.0:
				continue
			var g_pts := PackedVector2Array()
			for s in range(18):
				var t := float(s) / 17.0
				var gx := lerpf(margin_x + 28.0, w - margin_x - 28.0, t)
				g_pts.append(Vector2(gx, gy + sin(t * PI * 2.5 + float(gi) * 1.4) * 2.5))
			draw_polyline(g_pts, Color("#b97b42", 0.20), 2.0, true)

		# Soft recessed inner shadow around the felt mat cutout
		var mat_r := Rect2(margin_x + 18.0, tray_y + 13.0, w - (margin_x + 18.0) * 2.0, tray_h - 36.0)
		_draw_rounded_rect(Rect2(mat_r.position - Vector2(2, 2), mat_r.size + Vector2(4, 5)), 24.0, Color("#b57c48"))
		_draw_rounded_rect(Rect2(mat_r.position + Vector2(0, 2), mat_r.size), 22.0, Color("#d4b48f"))
		# Puffy quilted cream wool-felt inlay mat + soft center dome highlight
		_draw_rounded_rect(mat_r, 22.0, Color("#f7ebd6"))
		_draw_rounded_rect(Rect2(mat_r.position + Vector2(6, 5), mat_r.size - Vector2(18, 16)), 18.0, Color("#fff8eb", 0.72))
		# Subtle quilted diamond stitch dimples across the felt inlay
		var q_cols := Color("#e5d0b1", 0.42)
		var step_x := 64.0
		var step_y := 46.0
		var y_cur := mat_r.position.y + 24.0
		var row_i := 0
		while y_cur < mat_r.end.y - 18.0:
			var x_cur := mat_r.position.x + 28.0 + (step_x * 0.5 if row_i % 2 == 1 else 0.0)
			while x_cur < mat_r.end.x - 24.0:
				draw_circle(Vector2(x_cur, y_cur), 2.1, q_cols)
				x_cur += step_x
			y_cur += step_y
			row_i += 1
		# Cozy chunky two-tone yarn stitch border around felt mat
		var stitch_r := Rect2(mat_r.position + Vector2(8, 8), mat_r.size - Vector2(16, 16))
		var stitch_pts := _rounded_rect_pts(stitch_r, 16.0)
		UIFactory.draw_dashed_yarn_loop(self, stitch_pts, Color("#cca67d"), 8.5, 6.0, 2.4, true)

		# Domed wood & cream-felt side knobs
		for side_x in [margin_x + 2.0, w - margin_x - 2.0]:
			var hy := tray_y + tray_h * 0.44
			var kc := Vector2(side_x, hy)
			draw_circle(kc + Vector2(0, 4.5), 16.5, Color(0.28, 0.19, 0.14, 0.24))
			draw_circle(kc + Vector2(0, 2.5), 15.5, Color("#8f592c"))
			draw_circle(kc, 15.0, Color("#ce8e52"))
			draw_circle(kc + Vector2(-2.5, -3.5), 9.5, Color("#e8b47b", 0.65))
			draw_circle(kc, 6.2, Color("#f7ebd6"))
			draw_circle(kc + Vector2(-1.5, -1.5), 2.4, Color("#fffaf2", 0.85))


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
		_shadow.configure(0.89, 0.78, 0.23)
		_shadow.set_surface_tone("wood")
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
		var hint_hop := 0.0
		if not _dragging and not _pressed:
			hint_hop = -absf(sin(_bob_time * 5.2)) * 10.0 if _hint_level > 0 else 0.0
			_visual_wrap.position.y = sin(_bob_time * 2.4 + _bob_phase) * 3.5 + _hover_lift + hint_hop
		if is_instance_valid(_shadow):
			var lift_amt := 0.85 if _dragging else clampf((-_hover_lift - hint_hop) / 24.0, 0.0, 0.75)
			var sh_sc := 0.72 if _dragging else (0.94 if _hovered else 1.0)
			_shadow.set_dynamic(sh_sc, lift_amt)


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
		var pulse := 1.0 + sin(_t * 6.5) * 0.065
		var rx := size.x * 0.43 * pulse
		var ry := size.y * 0.14 * pulse
		var col := Color("#ffd23f") if hint_mode else Color("#ffbe55")

		# Soft multi-ring feathered wool glow
		for ring in [
			[1.16, 0.10],
			[1.00, 0.18],
			[0.80, 0.24],
		]:
			var scale_r: float = ring[0]
			var ring_a: float = ring[1]
			var g_pts := PackedVector2Array()
			for i in range(28):
				var a := TAU * float(i) / 28.0
				g_pts.append(Vector2(cx + cos(a) * rx * scale_r, cy + sin(a) * ry * scale_r))
			draw_colored_polygon(g_pts, Color(col.r, col.g, col.b, ring_a * _alpha))

		# Chunky dashed embroidery yarn stitches around the felt spotlight mat
		var st_pts := PackedVector2Array()
		for i in range(32):
			var a := TAU * float(i) / 32.0
			st_pts.append(Vector2(cx + cos(a) * rx * 0.96, cy + sin(a) * ry * 0.96))
		var yarn := Color(col.lightened(0.18).r, col.lightened(0.18).g, col.lightened(0.18).b, 0.88 * _alpha)
		UIFactory.draw_dashed_yarn_loop(self, st_pts, yarn, 7.5, 5.5, 2.5, true)


class GuideStarPointer extends Control:
	var _t: float = 0.0

	func _process(delta: float) -> void:
		if visible:
			_t += delta
			queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.46 + sin(_t * 7.5) * 6.5
		var glow_r := 22.0 + sin(_t * 7.5) * 2.5

		# Soft warm golden halo
		draw_circle(Vector2(cx, cy), glow_r, Color(1.0, 0.88, 0.30, 0.22))
		draw_circle(Vector2(cx, cy), glow_r * 0.72, Color(1.0, 0.94, 0.55, 0.28))

		# Soft rounded stitched felt teardrop/finger-cushion pointer below star (zero sharp triangles!)
		var raw_drop := PackedVector2Array([
			Vector2(cx - 10.5, cy + 7.0),
			Vector2(cx + 10.5, cy + 7.0),
			Vector2(cx + 2.5, cy + 27.0),
			Vector2(cx - 2.5, cy + 27.0),
		])
		var drop_pts := UIFactory.ShapeCanvas.round_polygon(raw_drop, 4.5, 5)
		var drop_back := UIFactory.ShapeCanvas.offset_polygon(drop_pts, 2.4, Vector2(cx, cy + 16.0))
		draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(drop_back, Vector2(0, 2.0)), Color(0.28, 0.19, 0.14, 0.20))
		draw_colored_polygon(drop_back, Color("#fff7e8"))
		draw_colored_polygon(drop_pts, Color("#f29d35"))
		draw_circle(Vector2(cx - 2.0, cy + 14.0), 4.0, Color("#ffc36b", 0.55))

		# Puffy wool-plush star from assets/felt/ui/star.png
		var star_tex := UIFactory.load_tex("res://assets/felt/ui/star.png")
		if star_tex:
			var ssz := Vector2(34.0, 34.0)
			draw_texture_rect(star_tex, Rect2(Vector2(cx, cy) - ssz * 0.5 + Vector2(0, 2.5), ssz), false, Color(0.26, 0.16, 0.10, 0.20))
			draw_texture_rect(star_tex, Rect2(Vector2(cx, cy) - ssz * 0.5, ssz), false, Color.WHITE)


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
		UIFactory.set_button_felt_icon(_btn, "play", 28)
		_btn.pressed.connect(func(): toggle_play_pressed.emit())
		add_child(_btn)

	func set_state(playing: bool, col: Color, title: String) -> void:
		is_playing = playing
		disc_color = col
		song_title = title
		if is_instance_valid(_btn):
			UIFactory.style_button(_btn, UIFactory.COL_PINK if playing else UIFactory.COL_GREEN, 34, Color(0, 0, 0, 0), 22, 5, true)
			UIFactory.set_button_felt_icon(_btn, "stop" if playing else "play", 26)
		queue_redraw()

	func _process(delta: float) -> void:
		if is_playing:
			_angle += delta * 2.4
			_arm_t = minf(1.0, _arm_t + delta * 4.5)
		else:
			_arm_t = maxf(0.0, _arm_t - delta * 4.5)
		queue_redraw()

	func _rounded_rect_pts(r: Rect2, rad: float) -> PackedVector2Array:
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
		return pts

	func _draw_rounded_rect(r: Rect2, rad: float, col: Color) -> void:
		draw_colored_polygon(_rounded_rect_pts(r, rad), col)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		# 1. Soft warm feathered cocoa floor shadow beneath record player (rounded, zero draw_rect!)
		for sh_i in range(4):
			var pad := float(sh_i) * 4.5
			var al := 0.10 - float(sh_i) * 0.02
			_draw_rounded_rect(Rect2(10.0 - pad, 14.0 + float(sh_i) * 2.5, w - 20.0 + pad * 2.0, h - 14.0 + pad * 0.5), 28.0 + pad, Color(0.32, 0.19, 0.10, al))

		# 2. Rounded stuffed honey-wood turntable cabinet + 3D lower lip + top bevel highlight
		_draw_rounded_rect(Rect2(8, 12, w - 16, h - 16), 26.0, Color("#a86f3d"))
		_draw_rounded_rect(Rect2(8, 6, w - 16, h - 22), 26.0, Color("#da9f64"))
		_draw_rounded_rect(Rect2(12, 8, w - 24, h - 28), 23.0, Color("#e4ad74"))
		draw_line(Vector2(34.0, 11.0), Vector2(w - 34.0, 11.0), Color(1.0, 0.94, 0.80, 0.48), 3.0, true)

		# 3. Recessed quilted cream wool-felt top deck + chunky yarn stitches
		var deck_r := Rect2(20, 18, w - 40, h - 44)
		_draw_rounded_rect(Rect2(deck_r.position - Vector2(2, 2), deck_r.size + Vector2(4, 4)), 20.0, Color("#b9814d"))
		_draw_rounded_rect(deck_r, 18.0, Color("#faeed9"))
		_draw_rounded_rect(Rect2(deck_r.position + Vector2(4, 4), deck_r.size - Vector2(12, 12)), 15.0, Color("#fff8ec", 0.72))
		var st_pts := _rounded_rect_pts(Rect2(deck_r.position + Vector2(7, 7), deck_r.size - Vector2(14, 14)), 13.0)
		UIFactory.draw_dashed_yarn_loop(self, st_pts, Color("#cca67d"), 7.0, 5.5, 2.1, true)

		# 4. Spinning wound-yarn vinyl disc on left-center of deck!
		var dc := Vector2(w * 0.40, h * 0.48)
		var dr := minf(w * 0.29, h * 0.36)
		draw_circle(dc + Vector2(2, 4), dr * 1.04, Color(0.24, 0.16, 0.12, 0.22))
		draw_circle(dc + Vector2(0, 2.0), dr, disc_color.darkened(0.22))
		draw_circle(dc, dr, disc_color)
		draw_circle(dc + Vector2(-dr * 0.12, -dr * 0.14), dr * 0.78, disc_color.lightened(0.12))
		# Wound-yarn groove rings spinning!
		for g in [0.86, 0.70, 0.54]:
			draw_arc(dc, dr * g, _angle, _angle + PI * 1.30, 28, disc_color.lightened(0.25), 2.8, true)
			draw_arc(dc, dr * g, _angle + PI * 1.45, _angle + PI * 1.92, 12, disc_color.darkened(0.20), 2.2, true)
		# Cream stitched center label + domed spindle
		draw_circle(dc, dr * 0.35, Color("#fff7e6"))
		var lbl_st := PackedVector2Array()
		for i in range(20):
			var a := TAU * float(i) / 20.0
			lbl_st.append(dc + Vector2(cos(a), sin(a)) * (dr * 0.27))
		UIFactory.draw_dashed_yarn_loop(self, lbl_st, disc_color.darkened(0.24), 4.5, 4.0, 1.8, true)
		draw_circle(dc + Vector2(0, 1.5), 6.2, Color(0.28, 0.19, 0.14, 0.22))
		draw_circle(dc, 6.0, Color("#5b3b2e"))
		draw_circle(dc + Vector2(-1.6, -1.6), 2.2, Color("#966f5d", 0.75))

		# 5. Soft rounded plush speaker grille pad + pulsing wool button dots
		var sc := Vector2(w * 0.80, h * 0.48)
		var spk_r := Rect2(sc.x - 26.0, sc.y - 24.0, 52.0, 48.0)
		_draw_rounded_rect(Rect2(spk_r.position + Vector2(0, 1.5), spk_r.size), 14.0, Color("#e4cfb2"))
		_draw_rounded_rect(spk_r, 14.0, Color("#f2e3cc"))
		var pulse := 1.0 + (sin(_angle * 3.0) * 0.16 if is_playing else 0.0)
		for row in range(-1, 2):
			for col in range(-1, 2):
				var dp := sc + Vector2(float(col) * 13.5, float(row) * 11.5)
				var dot_r := 3.8 * pulse
				draw_circle(dp + Vector2(0, 1.2), dot_r, Color(0.32, 0.20, 0.12, 0.22))
				draw_circle(dp, dot_r, Color("#c49a70"))
				draw_circle(dp + Vector2(-1.0, -1.0), dot_r * 0.36, Color("#f7e5cc", 0.8))

		# 6. Sculpted rounded needle-felted tonearm with shadow swinging onto record
		var pivot := Vector2(w * 0.78, h * 0.26)
		var arm_ang := lerpf(0.22, 0.72, _arm_t)
		var tip := pivot + Vector2(-sin(arm_ang), cos(arm_ang)) * (dr * 1.05)
		var sh_off := Vector2(2.0, 4.0)
		draw_circle(pivot + sh_off, 14.5, Color(0.28, 0.19, 0.14, 0.22))
		draw_line(pivot + sh_off, tip + sh_off, Color(0.28, 0.19, 0.14, 0.20), 8.0, true)
		draw_circle(tip + sh_off, 9.5, Color(0.28, 0.19, 0.14, 0.22))

		draw_circle(pivot, 14.5, Color("#b07642"))
		draw_circle(pivot, 11.0, Color("#d49a62"))
		draw_circle(pivot + Vector2(-2.5, -2.5), 4.2, Color("#f5d7b3", 0.65))
		draw_line(pivot, tip, Color("#6e4c36"), 7.2, true)
		draw_line(pivot + Vector2(-1.0, -1.0), tip + Vector2(-1.0, -1.0), Color("#9d755a", 0.65), 2.4, true)
		draw_circle(tip, 9.2, Color("#d6655c"))
		draw_circle(tip + Vector2(-1.2, -1.5), 7.6, Color("#f28b82"))
		draw_circle(tip + Vector2(-2.5, -3.0), 3.0, Color("#ffd1cb", 0.75))


# ------------------------------------------------------------------------------
# 8. COLORFUL YARN VINYL DISC BUTTON (Wound-Yarn Texture + Plush Lock!)
# ------------------------------------------------------------------------------
class YarnDiscButton extends Button:
	var disc_color: Color = Color("#ff9eb5")
	var unlocked: bool = true
	var is_current: bool = false
	var title_str: String = ""

	func _ready() -> void:
		custom_minimum_size = Vector2(138, 148)
		flat = true
		material = FeltPuppets.get_plush_mat()
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func():
			pivot_offset = Vector2(size.x * 0.5, 56.0)
			create_tween().tween_property(self, "scale", Vector2(1.10, 1.10), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
		mouse_exited.connect(func():
			pivot_offset = Vector2(size.x * 0.5, 56.0)
			create_tween().tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_SINE)
		)

		var lbl := UIFactory.make_label(title_str, 15, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true)
		lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		lbl.offset_top = -36
		lbl.offset_bottom = 0
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lbl)

		if not unlocked:
			var lock_icon := UIFactory.make_tex_rect("res://assets/felt/ui/lock.png", Vector2(36, 36))
			lock_icon.size = Vector2(36, 36)
			lock_icon.position = Vector2(138.0 * 0.5 - 18.0, 56.0 - 18.0)
			add_child(lock_icon)

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := 56.0
		var r := 48.0
		var c := Vector2(cx, cy)
		if is_current:
			draw_circle(c, r + 7.5, Color(1.0, 0.84, 0.25, 0.45))
			var halo_pts := PackedVector2Array()
			for i in range(28):
				var a := TAU * float(i) / 28.0
				halo_pts.append(c + Vector2(cos(a), sin(a)) * (r + 4.5))
			UIFactory.draw_dashed_yarn_loop(self, halo_pts, Color("#f7be38"), 7.0, 5.0, 2.8, true)
		# Soft warm feathered vinyl shadow
		for si in range(3):
			draw_circle(Vector2(cx, cy + 5.0 + float(si) * 2.0), r + float(si) * 3.0, Color(0.32, 0.19, 0.10, 0.10 - float(si) * 0.025))
		var base := disc_color if unlocked else Color("#d2c6b8")
		draw_circle(c + Vector2(0, 2.0), r, base.darkened(0.20))
		draw_circle(c, r, base)
		# Top-left studio wool highlight
		draw_circle(c + Vector2(-r * 0.14, -r * 0.16), r * 0.78, Color(base.lightened(0.14).r, base.lightened(0.14).g, base.lightened(0.14).b, 0.55))
		# Concentric wound-yarn highlight & groove texture
		for ring in [0.85, 0.71, 0.57, 0.44]:
			draw_arc(c, r * ring, -PI * 0.85, PI * 0.15, 22, base.lightened(0.24), 2.5, true)
			draw_arc(c, r * ring, PI * 0.20, PI * 1.10, 20, base.darkened(0.18), 2.1, true)
		# Cream stitched center label
		draw_circle(c, r * 0.35, Color("#fff8ec"))
		var lbl_pts := PackedVector2Array()
		for i in range(20):
			var a := TAU * float(i) / 20.0
			lbl_pts.append(c + Vector2(cos(a), sin(a)) * (r * 0.29))
		UIFactory.draw_dashed_yarn_loop(self, lbl_pts, base.darkened(0.22), 4.0, 3.5, 1.7, true)
		if unlocked:
			draw_circle(c + Vector2(0, 1.5), 6.2, Color(0.28, 0.19, 0.14, 0.22))
			draw_circle(c, 6.0, Color("#5b3b2e"))
			draw_circle(c + Vector2(-1.6, -1.6), 2.2, Color("#966f5d", 0.75))


# ------------------------------------------------------------------------------
# 9. STITCHED WOOL-FELT MEMORY MATCH CARD (2 / 3 / 6 Pair Responsive Cushions!)
# ------------------------------------------------------------------------------
class FeltMemoryCard extends Control:
	signal card_tapped(idx: int)

	var card_index: int = 0
	var item_data: Dictionary = {}
	var flipped: bool = false
	var matched: bool = false
	var label_text: String = ""
	var pair_count: int = 2
	var surface_tone: String = "grass"

	var _shadow: FeltPuppets.GroundShadow
	var _match_halo: Control
	var _card_pivot: Control
	var _back_face: PanelContainer
	var _front_face: PanelContainer
	var _btn: Button
	var _flip_tween: Tween
	var _action_tween: Tween
	var _hovered: bool = false

	static func size_for_pairs(pairs: int) -> Vector2:
		if pairs <= 2:
			return Vector2(176, 168)
		if pairs <= 3:
			return Vector2(166, 156)
		return Vector2(146, 126)

	func setup(p_index: int, p_item: Dictionary, p_label: String = "", p_pair_count: int = 2, p_surface_tone: String = "grass", p_card_size: Vector2 = Vector2.ZERO) -> void:
		card_index = p_index
		item_data = p_item
		label_text = p_label
		pair_count = p_pair_count
		surface_tone = p_surface_tone
		custom_minimum_size = p_card_size if (p_card_size.x > 0.0 and p_card_size.y > 0.0) else size_for_pairs(pair_count)
		if is_inside_tree():
			_rebuild_card()

	func _ready() -> void:
		if custom_minimum_size == Vector2.ZERO:
			custom_minimum_size = size_for_pairs(pair_count)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		resized.connect(_sync_pivot)
		_rebuild_card()

	func _sync_pivot() -> void:
		if is_instance_valid(_card_pivot):
			_card_pivot.pivot_offset = _card_pivot.size * 0.5

	func _rebuild_card() -> void:
		for ch in get_children():
			ch.queue_free()

		var min_dim := minf(custom_minimum_size.x, custom_minimum_size.y)
		var is_compact := min_dim <= 130.0 or custom_minimum_size.y <= 134.0
		var is_medium := not is_compact and (min_dim <= 160.0 or custom_minimum_size.y <= 160.0)
		var star_sz := int(clampf(min_dim * 0.40, 42.0, 82.0))
		var art_sz := int(clampf(min_dim * 0.54, 58.0, 108.0))
		var font_sz := 14 if min_dim <= 122.0 else (15 if is_compact else (17 if is_medium else 19))

		_shadow = FeltPuppets.GroundShadow.new()
		_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_shadow.configure(0.92, 0.80, 0.20)
		_shadow.set_surface_tone(surface_tone)
		_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_shadow)

		_match_halo = _MemoryMatchHalo.new()
		_match_halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_match_halo.visible = matched
		_match_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_match_halo)

		_card_pivot = Control.new()
		_card_pivot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_card_pivot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_card_pivot)

		# Face-down pastel wool-felt cushion with cream stitched seam & centered felt star
		_back_face = PanelContainer.new()
		_back_face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_back_face.offset_bottom = -8
		_back_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_back_face.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fce6b4"), 24, 3, Color("#e2b36b"), 6, 10, 10, 5))
		UIFactory.add_stitch_to_panel(_back_face, Color("#f7d89c"), 24)
		var back_cc := CenterContainer.new()
		back_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var star_path: String = UIFactory.resolve_felt_path("res://assets/ui/star.svg")["path"]
		back_cc.add_child(UIFactory.make_tex_rect(star_path, Vector2(star_sz, star_sz), true, 3.2))
		_back_face.add_child(back_cc)
		_card_pivot.add_child(_back_face)

		# Face-up cream pillow cushion with warm gold/orange stitched rim + wool-felt item + clean label
		_front_face = PanelContainer.new()
		_front_face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_front_face.offset_bottom = -8
		_front_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_apply_front_style()

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2 if is_compact else 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_front_face.add_child(vb)

		var art_cc := CenterContainer.new()
		art_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_cc.add_child(UIFactory.make_item_visual(item_data, art_sz, 4.2))
		vb.add_child(art_cc)

		var txt := label_text if label_text != "" else str(item_data.get("en", ""))
		if txt != "":
			var lbl := UIFactory.make_label(txt, font_sz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, false)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vb.add_child(lbl)

		_card_pivot.add_child(_front_face)

		_btn = Button.new()
		_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_btn.flat = true
		_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_btn.mouse_entered.connect(func():
			_hovered = true
			if not flipped and not matched and is_instance_valid(_card_pivot):
				_sync_pivot()
				create_tween().tween_property(_card_pivot, "scale", Vector2(1.05, 1.05), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if is_instance_valid(_shadow):
					_shadow.set_dynamic(1.04, 0.20)
		)
		_btn.mouse_exited.connect(func():
			_hovered = false
			if not flipped and not matched and is_instance_valid(_card_pivot):
				_sync_pivot()
				create_tween().tween_property(_card_pivot, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)
				if is_instance_valid(_shadow):
					_shadow.set_dynamic(1.0, 0.0)
		)
		_btn.pressed.connect(func():
			card_tapped.emit(card_index)
		)
		add_child(_btn)

		_sync_faces()
		call_deferred("_sync_pivot")

	func _apply_front_style() -> void:
		if not is_instance_valid(_front_face):
			return
		if matched:
			_front_face.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#f1fce9"), 24, 4, Color("#56b870"), 6, 10, 8, 5))
			UIFactory.add_stitch_to_panel(_front_face, Color("#cfeec0"), 24)
		else:
			_front_face.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fffaf0"), 24, 3, Color("#f0ad4e"), 6, 10, 8, 5))
			UIFactory.add_stitch_to_panel(_front_face, Color("#f4e2c2"), 24)

	func _sync_faces() -> void:
		var show_front := flipped or matched
		if is_instance_valid(_back_face):
			_back_face.visible = not show_front
		if is_instance_valid(_front_face):
			_front_face.visible = show_front
		if is_instance_valid(_match_halo):
			_match_halo.visible = matched

	func set_flipped(val: bool, animate: bool = true) -> void:
		flipped = val
		if not is_inside_tree() or not animate or not is_instance_valid(_card_pivot):
			_sync_faces()
			if is_instance_valid(_card_pivot):
				_card_pivot.scale = Vector2.ONE
				_card_pivot.rotation_degrees = 0.0
			return
		if _flip_tween and _flip_tween.is_valid():
			_flip_tween.kill()
		_sync_pivot()
		_flip_tween = create_tween()
		_flip_tween.tween_property(_card_pivot, "scale:x", 0.05, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_flip_tween.tween_callback(_sync_faces)
		_flip_tween.tween_property(_card_pivot, "scale:x", 1.0, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func set_matched(val: bool) -> void:
		matched = val
		_apply_front_style()
		_sync_faces()
		if matched and is_inside_tree() and is_instance_valid(_card_pivot):
			if _action_tween and _action_tween.is_valid():
				_action_tween.kill()
			_sync_pivot()
			_card_pivot.rotation_degrees = 0.0
			_action_tween = create_tween()
			_action_tween.tween_property(_card_pivot, "scale", Vector2(1.16, 1.16), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_action_tween.tween_property(_card_pivot, "scale", Vector2(0.96, 0.96), 0.09).set_trans(Tween.TRANS_SINE)
			_action_tween.tween_property(_card_pivot, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	func play_mismatch_wobble() -> void:
		if not is_inside_tree() or not is_instance_valid(_card_pivot):
			return
		if _action_tween and _action_tween.is_valid():
			_action_tween.kill()
		_sync_pivot()
		_action_tween = create_tween()
		_action_tween.tween_property(_card_pivot, "scale", Vector2(1.09, 0.91), 0.07).set_trans(Tween.TRANS_QUAD)
		_action_tween.parallel().tween_property(_card_pivot, "rotation_degrees", -7.5, 0.07)
		_action_tween.tween_property(_card_pivot, "scale", Vector2(0.94, 1.07), 0.08).set_trans(Tween.TRANS_SINE)
		_action_tween.parallel().tween_property(_card_pivot, "rotation_degrees", 7.5, 0.08)
		_action_tween.tween_property(_card_pivot, "scale", Vector2(1.03, 0.97), 0.07).set_trans(Tween.TRANS_SINE)
		_action_tween.parallel().tween_property(_card_pivot, "rotation_degrees", -3.5, 0.07)
		_action_tween.tween_property(_card_pivot, "scale", Vector2.ONE, 0.08).set_trans(Tween.TRANS_SINE)
		_action_tween.parallel().tween_property(_card_pivot, "rotation_degrees", 0.0, 0.08)


class _MemoryMatchHalo extends Control:
	var _t: float = 0.0

	func _process(delta: float) -> void:
		if visible:
			_t += delta
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y - 8.0
		if w <= 10.0 or h <= 10.0:
			return
		var pulse := 0.55 + 0.45 * sin(_t * 4.2)
		var c := Vector2(w * 0.5, h * 0.5)
		var rx := w * 0.54
		var ry := h * 0.54
		var pts_outer := PackedVector2Array()
		var pts_inner := PackedVector2Array()
		for i in range(28):
			var a := TAU * float(i) / 28.0
			pts_outer.append(c + Vector2(cos(a) * rx, sin(a) * ry))
			pts_inner.append(c + Vector2(cos(a) * (rx * 0.88), sin(a) * (ry * 0.88)))
		draw_colored_polygon(pts_outer, Color(0.45, 0.86, 0.54, 0.16 + 0.10 * pulse))
		draw_colored_polygon(pts_inner, Color(1.0, 0.88, 0.38, 0.18 + 0.12 * pulse))
