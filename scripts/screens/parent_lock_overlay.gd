class_name ParentLockOverlay
extends RefCounted

# Cozy Wool-Felt Parent Play-Limit Lock & 4-Digit PIN Pad
#   - Warm, non-scary "Buddy Nap Lock" screen when round or time limit is reached
#   - 4-digit PIN Pad for both arming/configuring the lock AND unlocking early
#   - Lives on a top-most _lock_layer above _modal_layer so toddlers cannot dismiss or bypass it

var _app: Control
var _nap_root: Control = null
var _nap_timer_lbl: Label = null
var _pin_root: Control = null
var _hold_root: Control = null
var _hold_active: bool = false
var _hold_elapsed: float = 0.0
var _hold_bar: ProgressBar = null
var _hold_status_lbl: Label = null
var _hold_done_cb: Callable = Callable()

const HOLD_REQUIRED_SEC := 3.0

func _init(app: Control) -> void:
	_app = app

func is_nap_visible() -> bool:
	return is_instance_valid(_nap_root) and _nap_root.visible

func is_pin_visible() -> bool:
	return is_instance_valid(_pin_root) and _pin_root.visible

func close_pin_modal() -> void:
	if is_instance_valid(_pin_root):
		_pin_root.queue_free()
	_pin_root = null
	_sync_layer_visibility()

func close_nap_lock() -> void:
	if is_instance_valid(_nap_root):
		_nap_root.queue_free()
	_nap_root = null
	_nap_timer_lbl = null
	_sync_layer_visibility()

func is_hold_visible() -> bool:
	return is_instance_valid(_hold_root) and _hold_root.visible

func close_hold_gate() -> void:
	_hold_active = false
	_hold_elapsed = 0.0
	_hold_done_cb = Callable()
	if is_instance_valid(_hold_root):
		_hold_root.queue_free()
	_hold_root = null
	_hold_bar = null
	_hold_status_lbl = null
	_sync_layer_visibility()

func _sync_layer_visibility() -> void:
	var layer: Control = _app._lock_layer
	if is_instance_valid(layer):
		layer.visible = is_instance_valid(_nap_root) or is_instance_valid(_pin_root) or is_instance_valid(_hold_root)

func open_hold_then_pin_gate(on_pass: Callable) -> void:
	close_hold_gate()
	close_pin_modal()
	var layer: Control = _app._lock_layer
	if not is_instance_valid(layer):
		return
	layer.visible = true

	var root_box := Control.new()
	root_box.name = "ParentHoldGateRoot"
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root_box)
	_hold_root = root_box
	_hold_done_cb = on_pass
	_hold_elapsed = 0.0
	_hold_active = false

	var dim := ColorRect.new()
	dim.color = Color(0.18, 0.13, 0.11, 0.70)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root_box.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.add_child(center)

	var vp_w: float = _app.get_viewport_rect().size.x
	var is_ph: bool = _app._is_phone_port()
	var card_w := clampf(vp_w - 36.0, 310.0, 420.0)
	var card := PanelContainer.new()
	card.name = "ParentHoldGateCard"
	card.custom_minimum_size = Vector2(card_w, 0)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 28, 3, UIFactory.COL_ORANGE, 8, 24, 20, 6))
	UIFactory.add_stitch_to_panel(card, UIFactory.COL_CREAM, 28)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	vb.add_child(UIFactory.make_label(_app._t("gate_kicker"), 16, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	vb.add_child(UIFactory.make_label(_app._t("gate_title"), 21 if is_ph else 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))

	_hold_bar = ProgressBar.new()
	_hold_bar.name = "HoldProgressBar"
	_hold_bar.min_value = 0.0
	_hold_bar.max_value = HOLD_REQUIRED_SEC
	_hold_bar.value = 0.0
	_hold_bar.show_percentage = false
	_hold_bar.custom_minimum_size = Vector2(card_w - 64.0, 18.0)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color("#ecdcc8")
	bg_sb.corner_radius_top_left = 9; bg_sb.corner_radius_top_right = 9
	bg_sb.corner_radius_bottom_left = 9; bg_sb.corner_radius_bottom_right = 9
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = Color("#f0944d")
	fill_sb.corner_radius_top_left = 9; fill_sb.corner_radius_top_right = 9
	fill_sb.corner_radius_bottom_left = 9; fill_sb.corner_radius_bottom_right = 9
	_hold_bar.add_theme_stylebox_override("background", bg_sb)
	_hold_bar.add_theme_stylebox_override("fill", fill_sb)
	vb.add_child(_hold_bar)

	_hold_status_lbl = UIFactory.make_label("", 15, Color("#c06224"), HORIZONTAL_ALIGNMENT_CENTER, true, true)
	_hold_status_lbl.visible = false
	vb.add_child(_hold_status_lbl)

	var hold_cc := CenterContainer.new()
	vb.add_child(hold_cc)
	var hold_btn := UIFactory.make_pill_button(_app._t("gate_hold_btn"), UIFactory.COL_YELLOW, "", 19, 60)
	hold_btn.name = "BtnHold3Sec"
	hold_btn.custom_minimum_size = Vector2(minf(280.0, card_w - 56.0), 60)
	hold_btn.button_down.connect(func():
		AudioMgr.sfx_click()
		_hold_active = true
		if is_instance_valid(_hold_status_lbl):
			_hold_status_lbl.visible = true
	)
	hold_btn.button_up.connect(func():
		_hold_active = false
		_hold_elapsed = 0.0
		if is_instance_valid(_hold_bar):
			_hold_bar.value = 0.0
		if is_instance_valid(_hold_status_lbl):
			_hold_status_lbl.visible = false
	)
	hold_cc.add_child(hold_btn)

	var cancel_cc := CenterContainer.new()
	vb.add_child(cancel_cc)
	var cancel_btn := UIFactory.make_pill_button(_app._t("gate_cancel"), Color("#f5ebdd"), "", 16, 42)
	cancel_btn.name = "HoldCancelBtn"
	cancel_btn.pressed.connect(func(): AudioMgr.sfx_click(); close_hold_gate())
	cancel_cc.add_child(cancel_btn)

func tick_hold_gate(delta: float) -> void:
	if not _hold_active or not is_instance_valid(_hold_root):
		return
	_hold_elapsed += delta
	if is_instance_valid(_hold_bar):
		_hold_bar.value = minf(_hold_elapsed, HOLD_REQUIRED_SEC)
	var rem := maxf(0.0, HOLD_REQUIRED_SEC - _hold_elapsed)
	if is_instance_valid(_hold_status_lbl):
		_hold_status_lbl.text = _app._t("gate_holding_fmt").replace("%.1f", "%.1f" % rem)
	if _hold_elapsed >= HOLD_REQUIRED_SEC:
		var cb := _hold_done_cb
		AudioMgr.sfx_pick()
		close_hold_gate()
		open_pin_modal("verify", _app._t("pin_title_unlock"), cb)

func show_nap_lock() -> void:
	if is_instance_valid(_nap_root):
		refresh_nap_countdown()
		return
	var layer: Control = _app._lock_layer
	if not is_instance_valid(layer):
		return
	var root_box := Control.new()
	root_box.name = "CozyNapLockRoot"
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root_box)
	_nap_root = root_box
	layer.visible = true

	if AudioMgr.music_on:
		AudioMgr.stop_music()
	AudioMgr.stop_speech()
	AudioMgr.speak_bilingual("Good night! Let's rest and play again soon!", "晚安！休息一下再一起玩喔！")

	var dim := ColorRect.new()
	dim.color = Color(0.11, 0.14, 0.25, 0.90)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root_box.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.add_child(center)

	var vp_w: float = _app.get_viewport_rect().size.x
	var is_ph: bool = _app._is_phone_port()
	var card_w := clampf(vp_w - 36.0, 320.0, 520.0)
	var card := PanelContainer.new()
	card.name = "CozyNapLockCard"
	card.custom_minimum_size = Vector2(card_w, 0)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff9ee"), 32, 3, Color("#8fa9d8"), 10, 24, 22, 6))
	UIFactory.add_stitch_to_panel(card, Color("#fff9ee"), 32)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var b_center := CenterContainer.new()
	vb.add_child(b_center)
	var buddy := FeltPuppets.FeltBuddy.new()
	buddy.custom_minimum_size = Vector2(148, 144) if is_ph else Vector2(168, 164)
	buddy.setup(GameState.animal_id, "sleepy", false, true, "grass")
	b_center.add_child(buddy)

	vb.add_child(UIFactory.make_label(_app._t("nap_title"), 22 if is_ph else 28, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true))
	vb.add_child(UIFactory.make_label(_app._t("nap_sub"), 15 if is_ph else 18, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true))

	var pill := PanelContainer.new()
	pill.custom_minimum_size = Vector2(card_w - 52.0, 0)
	pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#eaf2ff"), 22, 2, Color("#9bb6e3"), 4, 18, 10, 4))
	var p_cc := CenterContainer.new()
	p_cc.add_child(pill)
	vb.add_child(p_cc)

	_nap_timer_lbl = UIFactory.make_label("", 20 if is_ph else 22, Color("#2f548c"), HORIZONTAL_ALIGNMENT_CENTER, true, true)
	_nap_timer_lbl.name = "NapCountdownLabel"
	_nap_timer_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pill.add_child(_nap_timer_lbl)
	refresh_nap_countdown()

	var btn_cc := CenterContainer.new()
	vb.add_child(btn_cc)
	var unlock_btn := UIFactory.make_pill_button(_app._t("nap_btn_unlock"), UIFactory.COL_YELLOW, "", 17 if is_ph else 19, 52)
	unlock_btn.name = "BtnParentUnlock"
	unlock_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		open_pin_modal("verify", _app._t("pin_title_unlock"), func():
			GameState.unlock_play_limit(false)
			close_nap_lock()
			AudioMgr.sfx_star()
			_app.show_screen("title", false)
		)
	)
	btn_cc.add_child(unlock_btn)

	card.scale = Vector2(0.86, 0.86)
	card.pivot_offset = Vector2(card_w * 0.5, 220.0)
	card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func refresh_nap_countdown() -> void:
	if not is_instance_valid(_nap_timer_lbl):
		return
	var rem: int = GameState.cooldown_remaining_seconds()
	if rem < 0:
		_nap_timer_lbl.text = _app._t("nap_wait_manual")
	elif rem == 0:
		close_nap_lock()
		AudioMgr.sfx_star()
	else:
		var mmss: String = GameState.format_mm_ss(rem)
		_nap_timer_lbl.text = _app._t("nap_wait_fmt").replace("%s", mmss)

func open_pin_modal(mode: String, title_text: String, on_success: Callable) -> void:
	close_pin_modal()
	var layer: Control = _app._lock_layer
	if not is_instance_valid(layer):
		return
	layer.visible = true

	var root_box := Control.new()
	root_box.name = "ParentPinModalRoot"
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root_box)
	_pin_root = root_box

	var dim := ColorRect.new()
	dim.color = Color(0.16, 0.12, 0.10, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root_box.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.add_child(center)

	var vp_w: float = _app.get_viewport_rect().size.x
	var is_ph: bool = _app._is_phone_port()
	var card_w := clampf(vp_w - 36.0, 310.0, 410.0)
	var card := PanelContainer.new()
	card.name = "ParentPinCard"
	card.custom_minimum_size = Vector2(card_w, 0)
	card.add_theme_stylebox_override("panel", UIFactory.make_box(UIFactory.COL_CREAM, 28, 3, UIFactory.COL_ORANGE, 8, 22, 18, 6))
	UIFactory.add_stitch_to_panel(card, UIFactory.COL_CREAM, 28)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var title_lbl := UIFactory.make_label(title_text, 20 if is_ph else 23, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
	title_lbl.name = "PinTitleLabel"
	vb.add_child(title_lbl)

	var hint_txt: String = _app._t("pin_default_hint") if (mode == "verify" and GameState.parent_pin == "1234") else ""
	var hint_lbl := UIFactory.make_label(hint_txt, 14 if is_ph else 15, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true, true)
	hint_lbl.name = "PinHintLabel"
	hint_lbl.visible = hint_txt != ""
	vb.add_child(hint_lbl)

	# 4 stitched PIN dots
	var dots_row := HBoxContainer.new()
	dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dots_row.add_theme_constant_override("separation", 12)
	vb.add_child(dots_row)
	var dot_lbls: Array[Label] = []
	for _i in range(4):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(46, 46)
		slot.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fffdf8"), 16, 2, Color("#d4b494"), 3, 6, 4, 3))
		var dl := UIFactory.make_label("", 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER)
		slot.add_child(dl)
		dots_row.add_child(slot)
		dot_lbls.append(dl)

	var state := {"entered": "", "stage": 1, "first_pin": ""}

	var update_dots := func() -> void:
		var s: String = str(state["entered"])
		for i in range(4):
			dot_lbls[i].text = "•" if i < s.length() else ""

	var shake_card := func() -> void:
		var base_x := card.position.x
		var tw := card.create_tween()
		tw.tween_property(card, "position:x", base_x - 10.0, 0.05)
		tw.tween_property(card, "position:x", base_x + 10.0, 0.05)
		tw.tween_property(card, "position:x", base_x - 6.0, 0.04)
		tw.tween_property(card, "position:x", base_x, 0.04)

	var on_digit := func(d: String) -> void:
		if str(state["entered"]).length() >= 4:
			return
		AudioMgr.sfx_click()
		state["entered"] = str(state["entered"]) + d
		update_dots.call()
		if str(state["entered"]).length() < 4:
			return

		var code: String = str(state["entered"])
		if mode == "verify":
			if GameState.verify_parent_pin(code):
				AudioMgr.sfx_pick()
				close_pin_modal()
				if on_success.is_valid():
					on_success.call()
			else:
				AudioMgr.sfx_boing()
				state["entered"] = ""
				update_dots.call()
				hint_lbl.text = _app._t("pin_wrong")
				hint_lbl.add_theme_color_override("font_color", Color("#c94a38"))
				hint_lbl.visible = true
				shake_card.call()
		else: # "set_pin" two-step confirmation
			if int(state["stage"]) == 1:
				state["first_pin"] = code
				state["stage"] = 2
				state["entered"] = ""
				update_dots.call()
				title_lbl.text = _app._t("pin_title_new2")
				hint_lbl.visible = false
				AudioMgr.sfx_pick()
			else:
				if code == str(state["first_pin"]):
					GameState.set_parent_pin(code)
					AudioMgr.sfx_star()
					close_pin_modal()
					if on_success.is_valid():
						on_success.call()
				else:
					AudioMgr.sfx_boing()
					state["stage"] = 1
					state["first_pin"] = ""
					state["entered"] = ""
					update_dots.call()
					title_lbl.text = _app._t("pin_title_new1")
					hint_lbl.text = _app._t("pin_mismatch")
					hint_lbl.add_theme_color_override("font_color", Color("#c94a38"))
					hint_lbl.visible = true
					shake_card.call()

	# 3x4 numeric keypad
	var grid_cc := CenterContainer.new()
	vb.add_child(grid_cc)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid_cc.add_child(grid)

	var btn_w := 74 if is_ph else 84
	var btn_h := 50 if is_ph else 54
	var keys := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "DEL"]
	for k in keys:
		var ck: String = k
		var col := Color("#fffaf2") if ck.is_valid_int() else Color("#f4e3ce")
		var b := UIFactory.make_pill_button(ck, col, "", 18 if ck == "DEL" else 22, btn_h)
		b.name = "PinKey_" + ("Clear" if ck == "C" else ("Back" if ck == "DEL" else ck))
		b.custom_minimum_size = Vector2(btn_w, btn_h)
		b.pressed.connect(func():
			if ck == "C":
				AudioMgr.sfx_click()
				state["entered"] = ""
				update_dots.call()
			elif ck == "DEL":
				AudioMgr.sfx_click()
				var cur: String = str(state["entered"])
				if cur.length() > 0:
					state["entered"] = cur.substr(0, cur.length() - 1)
					update_dots.call()
			else:
				on_digit.call(ck)
		)
		grid.add_child(b)

	var cancel_cc := CenterContainer.new()
	vb.add_child(cancel_cc)
	var cancel_btn := UIFactory.make_pill_button(_app._t("gate_cancel"), Color("#f5ebdd"), "", 16, 42)
	cancel_btn.name = "PinCancelBtn"
	cancel_btn.pressed.connect(func(): AudioMgr.sfx_click(); close_pin_modal())
	cancel_cc.add_child(cancel_btn)
