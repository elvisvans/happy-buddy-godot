class_name WardrobeGacha
extends RefCounted

# Feature #3:
#   1. FeltGachaMachine — Tactile Japanese wool-felt capsule gacha dispenser on Celebrate screen!
#      Tap or crank the golden wood handle -> capsules tumble -> wool capsule pops out & cracks open!
#   2. Buddy Wardrobe Modal — Dress up ALL 7 buddies with permanent multi-slot wool accessories
#      (Head / Face / Neck) that persist across every screen & reload!


class FeltGachaMachine extends Control:
	signal opened

	var _spinning: bool = false
	var _done: bool = false
	var _t: float = 0.0
	var _tumble_t: float = 0.0
	var _crank_deg: float = 0.0
	var _pop_t: float = 0.0
	var _btn: Button

	const CAPSULE_COLS := [
		Color("#ff9ec4"), Color("#ffe066"), Color("#8cd9ff"),
		Color("#9ee8b5"), Color("#cfb4ff"), Color("#ffb57a"),
	]

	func _ready() -> void:
		custom_minimum_size = Vector2(198, 206)
		material = FeltPuppets.get_plush_mat()

		_btn = Button.new()
		_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_btn.flat = true
		_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_btn.pressed.connect(spin)
		add_child(_btn)

	func spin() -> void:
		if _spinning or _done:
			return
		_spinning = true
		AudioMgr.sfx_gacha_turn()
		pivot_offset = size * 0.5

		var tw := create_tween()
		# Crank turns + cabinet wiggles excitedly while 6 wool capsules tumble!
		tw.tween_property(self, "_crank_deg", 180.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "scale", Vector2(1.08, 0.94), 0.14)
		tw.parallel().tween_property(self, "_tumble_t", 1.0, 0.45)
		tw.tween_property(self, "_crank_deg", 360.0, 0.22).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "scale", Vector2(0.96, 1.06), 0.14)
		tw.tween_callback(func(): AudioMgr.sfx_pop(3))
		# Wool capsule drops out chute and pops!
		tw.tween_property(self, "_pop_t", 1.0, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "scale", Vector2(1.12, 0.92), 0.14)
		tw.tween_property(self, "scale", Vector2.ONE, 0.12)
		tw.tween_callback(func():
			_done = true
			opened.emit()
		)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _rounded_rect_pts(x0: float, y0: float, x1: float, y1: float, r: float) -> PackedVector2Array:
		var raw := PackedVector2Array([
			Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)
		])
		return UIFactory.ShapeCanvas.round_polygon(raw, r, 5)

	func _draw() -> void:
		var w := size.x if size.x > 40.0 else 198.0
		var h := size.y if size.y > 40.0 else 206.0
		var cx := w * 0.5
		var bob := sin(_t * 3.0) * (2.5 if not _spinning else 0.0)

		# Warm grounded wool contact shadow
		var sh := PackedVector2Array()
		for i in range(28):
			var a := TAU * float(i) / 28.0
			sh.append(Vector2(cx + cos(a) * w * 0.36, h * 0.94 + sin(a) * h * 0.055))
		draw_colored_polygon(sh, Color(0.28, 0.19, 0.14, 0.22))

		# 1. Cozy Coral-Red Wool-Felt Lower Cabinet
		var bx0 := w * 0.19
		var bx1 := w * 0.81
		var by0 := h * 0.50 + bob
		var by1 := h * 0.91 + bob
		var body_pts := _rounded_rect_pts(bx0, by0, bx1, by1, 20.0)
		draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(body_pts, Vector2(0, 4.0)), Color("#c45b68"))
		draw_colored_polygon(body_pts, Color("#f28b97"))
		UIFactory.draw_dashed_yarn_loop(self, _rounded_rect_pts(bx0 + 7, by0 + 7, bx1 - 7, by1 - 7, 14.0), Color("#fff5e6", 0.80), 6.0, 4.5, 2.0, true)

		# 2. Clear Glossy Rounded Dome filled with 6 Puffy Wool Capsules
		var dome_c := Vector2(cx, h * 0.33 + bob)
		var dome_r := minf(w, h) * 0.28
		draw_circle(dome_c + Vector2(0, 3.0), dome_r + 4.0, Color("#d4b48f"))
		draw_circle(dome_c, dome_r + 3.0, Color("#fff7e8"))
		draw_circle(dome_c, dome_r - 2.0, Color("#e8f6ff", 0.85))

		# 6 plump 3D two-tone wool-felt gacha capsules inside dome
		var base_offsets := [
			Vector2(-21, 16), Vector2(0, 21), Vector2(21, 16),
			Vector2(-15, -4), Vector2(15, -3), Vector2(0, -17),
		]
		for i in range(6):
			var off: Vector2 = base_offsets[i]
			if _spinning:
				var ang := _t * 11.0 + float(i) * 1.15
				off = Vector2(cos(ang) * 20.0, sin(ang * 1.3) * 17.0)
			else:
				off.y += sin(_t * 2.8 + float(i)) * 1.8
			var cp := dome_c + off
			var cr := 12.2
			var col: Color = CAPSULE_COLS[i]
			# Subtle drop shadow + cream bottom sphere
			draw_circle(cp + Vector2(0, 2.0), cr, Color(0.32, 0.22, 0.16, 0.18))
			draw_circle(cp, cr, Color("#fff8ea"))
			# Crisp top pastel hemisphere dome
			var hemi := PackedVector2Array()
			for si in range(15):
				var a := PI + PI * float(si) / 14.0
				hemi.append(cp + Vector2(cos(a) * cr, sin(a) * cr))
			draw_colored_polygon(hemi, col)
			# Center capsule seam + specular highlight
			draw_line(cp + Vector2(-cr + 1.0, 0.0), cp + Vector2(cr - 1.0, 0.0), col.darkened(0.22), 1.8, true)
			draw_circle(cp + Vector2(-3.8, -4.4), 3.0, Color(1, 1, 1, 0.78))

		# Dome glass specular highlight + cozy coral lid cap
		draw_arc(dome_c, dome_r - 7.0, -PI * 0.85, -PI * 0.42, 14, Color(1, 1, 1, 0.78), 4.5, true)
		var lid_pts := _rounded_rect_pts(cx - dome_r * 0.54, dome_c.y - dome_r - 9.0, cx + dome_r * 0.54, dome_c.y - dome_r + 8.0, 8.0)
		draw_colored_polygon(lid_pts, Color("#f28b97"))
		draw_circle(Vector2(cx, dome_c.y - dome_r - 11.0), 8.5, Color("#ffe066"))

		# 3. Cream Belly Plate + Spinning Golden Wooden Crank Dial
		var dial_c := Vector2(cx, h * 0.65 + bob)
		draw_circle(dial_c + Vector2(0, 2.5), 22.0, Color("#c78e4e"))
		draw_circle(dial_c, 22.0, Color("#fff5dc"))
		var rad := deg_to_rad(_crank_deg)
		var dir := Vector2(cos(rad), sin(rad))
		draw_line(dial_c - dir * 15.0, dial_c + dir * 15.0, Color("#e8a846"), 9.0, true)
		draw_circle(dial_c, 6.5, Color("#ffd15c"))

		# 4. Bottom Chute + Popping Surprise Capsule!
		var chute := _rounded_rect_pts(cx - 22.0, h * 0.79 + bob, cx + 22.0, h * 0.89 + bob, 8.0)
		draw_colored_polygon(chute, Color("#734242"))
		if _pop_t > 0.02:
			var pop_y := lerpf(h * 0.83, h * 0.90, _pop_t)
			var pop_r := 13.0 + _pop_t * 6.0
			draw_circle(Vector2(cx, pop_y), pop_r, Color("#ffe066"))
			draw_circle(Vector2(cx - 4.0, pop_y - 4.0), 4.5, Color(1, 1, 1, 0.78))


# ==============================================================================
# BUDDY WARDROBE MODAL (Dress Up Any of the 7 Buddies Permanently!)
# ==============================================================================
static func open_wardrobe_modal(app: Control, on_closed: Callable = Callable()) -> void:
	app._clear_modal()
	app._active_playboard_kind = ""
	app._modal_layer.visible = true

	var is_ph_port: bool = app._is_phone_port()
	var is_ph_land: bool = (app._layout_profile == "phone_land")
	var vp: Vector2 = app.get_viewport_rect().size

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.56)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	app._modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	app._modal_layer.add_child(center)

	var board_w := minf(840.0, vp.x - (18.0 if is_ph_port else 36.0))
	var board_h := minf(760.0 if app._is_portrait() else 600.0, vp.y - (32.0 if is_ph_port else 42.0))
	var board := PanelContainer.new()
	board.name = "WardrobeModal"
	board.custom_minimum_size = Vector2(board_w, board_h)
	board.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fcf4e6"), 34, 4, Color("#cf9e6e"), 10, 14 if is_ph_port else 22, 12 if is_ph_port else 16, 8))
	UIFactory.add_stitch_to_panel(board, Color("#fcf4e6"), 34)
	center.add_child(board)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8 if (is_ph_port or is_ph_land) else 10)
	board.add_child(vb)

	# --- HEADER ---
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var close_sz := 44 if (is_ph_port or is_ph_land) else 48
	var close_b := UIFactory.make_icon_circle_button("", "", Color("#f5e8d6"), close_sz)
	UIFactory.set_button_felt_icon(close_b, "close", 20 if is_ph_port else 22)
	close_b.pressed.connect(func():
		AudioMgr.sfx_click()
		app._close_modal()
		if on_closed.is_valid():
			on_closed.call()
	)
	hdr.add_child(close_b)

	var title_vb := VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 1)
	title_vb.add_child(UIFactory.make_label(app._t("wardrobe_title"), 20 if is_ph_port else 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true))
	title_vb.add_child(UIFactory.make_label(app._t("wardrobe_sub"), 12 if is_ph_port else 14, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true))
	hdr.add_child(title_vb)

	var prog := PanelContainer.new()
	prog.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_YELLOW, 18, 2, UIFactory.COL_ORANGE, 3, 10, 5, 3))
	prog.add_child(UIFactory.make_label(GameState.accessory_progress(), 15 if is_ph_port else 17, UIFactory.COL_INK))
	hdr.add_child(prog)

	# --- LIVE DRESSED-UP BUDDY PREVIEW + TAKE OFF BUTTON ---
	var prev_row := HBoxContainer.new()
	prev_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prev_row.add_theme_constant_override("separation", 16)
	vb.add_child(prev_row)

	var prev_dim := 124 if (is_ph_port or is_ph_land) else 156
	var preview_holder := Control.new()
	preview_holder.custom_minimum_size = Vector2(prev_dim, prev_dim)
	prev_row.add_child(preview_holder)

	var mat := PlaySessionScreen.FeltSeatMat.new()
	mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_holder.add_child(mat)

	var preview_pup := FeltPuppets.FeltBuddy.new()
	preview_pup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_pup.setup(GameState.animal_id, "happy", true, true, "wood")
	preview_pup.tapped.connect(func():
		AudioMgr.sfx_star()
		var ppos := preview_pup.global_position + preview_pup.size * 0.5
		app._stage.burst_hearts(ppos, 8)
		app._stage.burst_stars(ppos, 10, Color("#ffe066"))
	)
	preview_holder.add_child(preview_pup)

	var ctrl_vb := VBoxContainer.new()
	ctrl_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_vb.add_theme_constant_override("separation", 8)
	prev_row.add_child(ctrl_vb)

	var cur_ani := GameData.get_animal(GameState.animal_id)
	ctrl_vb.add_child(UIFactory.make_label(app._tp(cur_ani["en"], cur_ani["zh"]), 20 if is_ph_port else 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false))

	var b_clear := UIFactory.make_pill_button(app._t("wardrobe_clear"), Color("#fad8dc"), "", 15 if is_ph_port else 17, 44)
	b_clear.pressed.connect(func():
		AudioMgr.sfx_click()
		GameState.clear_buddy_outfit(GameState.animal_id)
		open_wardrobe_modal(app, on_closed)
	)
	ctrl_vb.add_child(b_clear)

	# --- SCROLLABLE 10-ACCESSORY WOOL GRID (2 FREE + 8 GACHA UNLOCKABLE) ---
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	vb.add_child(scroll)

	var gcenter := CenterContainer.new()
	gcenter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(gcenter)

	var grid := GridContainer.new()
	grid.columns = 2 if is_ph_port else 5
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	gcenter.add_child(grid)

	var cur_outfit := GameState.get_buddy_outfit(GameState.animal_id)
	var tile_sz := Vector2(180, 114) if is_ph_port else Vector2(140, 120)
	for acc in GameData.all_accessories():
		var acc_id: String = str(acc["id"])
		var unlocked := GameState.is_accessory_unlocked(acc_id)
		var slot_k: String = str(acc["slot"])
		var is_worn := (str(cur_outfit.get(slot_k, "")) == acc_id)

		var btn := Button.new()
		btn.name = "WardrobeAcc_" + acc_id
		btn.custom_minimum_size = tile_sz
		var bg := UIFactory.COL_YELLOW if is_worn else (Color("#fffaf0") if unlocked else Color(0.94, 0.91, 0.85, 0.72))
		var rim := Color("#d96b18") if is_worn else (Color("#dec29c") if unlocked else Color("#cbbba6"))
		UIFactory.style_button(btn, bg, 22, rim, 15, 6 if is_worn else 4, true)

		var cv := VBoxContainer.new()
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 6; cv.offset_right = -6; cv.offset_top = 8; cv.offset_bottom = -8
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(cv)

		var ic := CenterContainer.new()
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if unlocked:
			var acc_img := UIFactory.make_tex_rect(str(acc.get("src", "")), Vector2(58, 58), true)
			ic.add_child(acc_img)
		else:
			var lock_ic := UIFactory.make_tex_rect("res://assets/ui/lock.svg", Vector2(42, 42), true, 2.5)
			lock_ic.modulate = Color(1, 1, 1, 0.65)
			ic.add_child(lock_ic)
		cv.add_child(ic)

		var lbl_txt: String = app._tp(acc["en"], acc["zh"]) if unlocked else "???"
		var lbl := UIFactory.make_label(lbl_txt, 14 if is_ph_port else 15, UIFactory.COL_INK if unlocked else UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(lbl)

		var cap_acc: Dictionary = acc
		btn.pressed.connect(func():
			if not unlocked:
				AudioMgr.sfx_wrong()
				app._stage.show_floating_badge(btn.global_position + btn.size * 0.5, app._t("wardrobe_locked_hint"), Color("#fff0e4"), Color("#e89a72"), false)
				return
			var worn_now := GameState.toggle_buddy_accessory(GameState.animal_id, str(cap_acc["id"]))
			if worn_now:
				AudioMgr.sfx_star()
			else:
				AudioMgr.sfx_click()
			if worn_now:
				app._stage.burst_stars(preview_pup.global_position + preview_pup.size * 0.5, 14, Color("#ffe066"))
				AudioMgr.speak_bilingual(str(cap_acc["en"]) + "!", str(cap_acc["zh"]) + "！")
			open_wardrobe_modal(app, on_closed)
		)
		grid.add_child(btn)
