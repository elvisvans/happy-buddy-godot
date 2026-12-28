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
	var _shadow: FeltPuppets.GroundShadow
	var _machine_tex: TextureRect
	var _capsule_tex: TextureRect
	var _idle_tween: Tween
	var _btn: Button

	func _ready() -> void:
		if custom_minimum_size == Vector2.ZERO:
			custom_minimum_size = Vector2(198, 206)

		_shadow = FeltPuppets.GroundShadow.new()
		_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_shadow.configure(0.84, 0.90, 0.22)
		_shadow.set_surface_tone("grass")
		_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_shadow)

		_machine_tex = TextureRect.new()
		_machine_tex.name = "GachaMachinePlush"
		_machine_tex.texture = UIFactory.load_tex("res://assets/felt/landmarks/gacha_machine.png")
		_machine_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_machine_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_machine_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_machine_tex.material = UIFactory.make_plush_item_mat()
		_machine_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_machine_tex)

		_capsule_tex = TextureRect.new()
		_capsule_tex.name = "GachaCapsulePlush"
		_capsule_tex.texture = UIFactory.load_tex("res://assets/felt/landmarks/gacha_capsule.png")
		_capsule_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_capsule_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_capsule_tex.material = UIFactory.make_plush_item_mat()
		_capsule_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_capsule_tex.visible = false
		add_child(_capsule_tex)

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

		resized.connect(_sync_layout)
		call_deferred("_sync_layout")
		_start_idle_bob()

	func _sync_layout() -> void:
		var w := size.x if size.x > 40.0 else custom_minimum_size.x
		var h := size.y if size.y > 40.0 else custom_minimum_size.y
		if w < 40.0:
			w = 198.0
			h = 206.0
		pivot_offset = Vector2(w * 0.5, h * 0.5)
		if is_instance_valid(_machine_tex):
			_machine_tex.pivot_offset = Vector2(w * 0.5, h * 0.55)
		if is_instance_valid(_capsule_tex):
			var cap_sz := minf(w, h) * 0.24
			_capsule_tex.size = Vector2(cap_sz, cap_sz)
			_capsule_tex.pivot_offset = Vector2(cap_sz * 0.5, cap_sz * 0.5)
			if not _spinning:
				var s := minf(w, h)
				var ox := (w - s) * 0.5
				var oy := (h - s) * 0.5
				_capsule_tex.position = Vector2(ox + s * 0.507 - cap_sz * 0.5, oy + s * 0.850 - cap_sz * 0.5)

	func _start_idle_bob() -> void:
		if not is_instance_valid(_machine_tex):
			return
		if _idle_tween and _idle_tween.is_valid():
			_idle_tween.kill()
		_idle_tween = create_tween().set_loops()
		_idle_tween.tween_property(_machine_tex, "position:y", -3.0, 0.95).set_trans(Tween.TRANS_SINE)
		_idle_tween.tween_property(_machine_tex, "position:y", 2.0, 0.95).set_trans(Tween.TRANS_SINE)

	func spin() -> void:
		if _spinning or _done:
			return
		_spinning = true
		if _idle_tween and _idle_tween.is_valid():
			_idle_tween.kill()
		_sync_layout()
		AudioMgr.sfx_gacha_turn()

		var w := size.x if size.x > 40.0 else custom_minimum_size.x
		var h := size.y if size.y > 40.0 else custom_minimum_size.y
		var s := minf(w, h)
		var ox := (w - s) * 0.5
		var oy := (h - s) * 0.5
		var cap_sz := s * 0.24
		var chute_start := Vector2(ox + s * 0.507 - cap_sz * 0.5, oy + s * 0.835 - cap_sz * 0.5)
		var chute_end := Vector2(ox + s * 0.507 - cap_sz * 0.5, oy + s * 0.925 - cap_sz * 0.5)

		if is_instance_valid(_capsule_tex):
			_capsule_tex.position = chute_start
			_capsule_tex.scale = Vector2(0.25, 0.25)
			_capsule_tex.rotation_degrees = -18.0
			_capsule_tex.visible = false

		var tw := create_tween()
		# Springy wobble + shake as the wool gacha machine dispenses a capsule!
		tw.tween_property(_machine_tex, "rotation_degrees", -9.0, 0.14).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "scale", Vector2(1.08, 0.94), 0.14)
		tw.tween_property(_machine_tex, "rotation_degrees", 10.0, 0.16).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "scale", Vector2(0.95, 1.06), 0.16)
		tw.tween_property(_machine_tex, "rotation_degrees", -6.0, 0.14).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_machine_tex, "rotation_degrees", 0.0, 0.12).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "scale", Vector2(1.10, 0.92), 0.12)
		tw.tween_callback(func():
			AudioMgr.sfx_pop(3)
			if is_instance_valid(_capsule_tex):
				_capsule_tex.visible = true
		)
		# Wool capsule pops out of the chute!
		if is_instance_valid(_capsule_tex):
			tw.tween_property(_capsule_tex, "position", chute_end, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(_capsule_tex, "scale", Vector2(1.22, 1.22), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(_capsule_tex, "rotation_degrees", 12.0, 0.26)
			tw.parallel().tween_property(self, "scale", Vector2.ONE, 0.16)
		else:
			tw.tween_property(self, "scale", Vector2.ONE, 0.16)
		tw.tween_callback(func():
			_done = true
			opened.emit()
		)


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
