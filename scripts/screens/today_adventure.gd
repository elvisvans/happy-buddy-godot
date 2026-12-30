class_name TodayAdventure
extends RefCounted

# Today's Little Adventure (今日小冒險)
# Ties existing gameplay screens into a gentle 3-step daily rhythm for a 3.5-year-old:
#   Step 1: Discover (發現) — Existing PlaySessionScreen bilingual choice quiz (1-2 review + 1-2 new words)
#   Step 2: Hands-on (動手) — Existing PlaySessionScreen room Find-It / Flashlight / Peek-a-Boo / Counting
#   Step 3: Create & Say Goodnight (創作與道別) — Existing RewardsAndSettingsScreen Quiet-Book Sticker Canvas + Goodnight
# Zero countdown timer, zero scores, 3 visual footprints, same theme all day, pause & resume anytime.


class FootprintBadge extends Control:
	var state: String = "todo" # "done" | "active" | "todo"
	var step_idx: int = 1
	var compact: bool = false
	var _pulse_t: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if custom_minimum_size == Vector2.ZERO:
			custom_minimum_size = Vector2(22, 22) if compact else Vector2(44, 44)
		set_process(state == "active")

	func set_state(new_state: String) -> void:
		state = new_state
		set_process(state == "active" and not GameState.reduce_motion)
		scale = Vector2.ONE
		queue_redraw()

	func _process(delta: float) -> void:
		if state != "active" or GameState.reduce_motion:
			scale = Vector2.ONE
			return
		_pulse_t += delta
		pivot_offset = size * 0.5
		var s := 1.0 + sin(_pulse_t * 3.2) * 0.06
		scale = Vector2(s, s)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var r := minf(w, h) * 0.46
		var c := Vector2(w * 0.5, h * 0.5)

		var bg := Color("#f2e6d4")
		var rim := Color("#cbb598")
		var pad_col := Color("#c6ac8c")
		if state == "done":
			bg = Color("#9ee5b1")
			rim = Color("#3f9c64")
			pad_col = Color("#2f7e4e")
		elif state == "active":
			bg = Color("#ffd56b")
			rim = Color("#df7620")
			pad_col = Color("#b9510c")

		# Soft contact shadow + stitched felt disc
		draw_circle(c + Vector2(0, 2.0), r, Color(0.28, 0.18, 0.10, 0.16))
		draw_circle(c, r, bg)
		draw_arc(c, r, 0.0, TAU, 36, rim, 2.6 if not compact else 2.0, true)
		# Dashed wool stitch ring
		var dashes := 10
		for di in range(dashes):
			var a0 := float(di) / float(dashes) * TAU
			var a1 := a0 + (TAU / float(dashes)) * 0.48
			draw_arc(c, r * 0.80, a0, a1, 5, Color(1, 1, 1, 0.55), 1.3, true)

		# Cozy animal paw / footprint motif (main heel pad + 3 little toe beans — readable at 3 years old!)
		var tilt := -0.18 if (step_idx % 2 == 1) else 0.18
		var heel := c + Vector2(0.0, r * 0.18).rotated(tilt)
		draw_circle(heel, r * 0.30, pad_col)
		var toe_r := r * 0.145
		for off in [
			Vector2(-r * 0.30, -r * 0.18),
			Vector2(0.0, -r * 0.32),
			Vector2(r * 0.30, -r * 0.18),
		]:
			draw_circle(c + (off as Vector2).rotated(tilt), toe_r, pad_col)

		# Tiny golden shine dot on completed footprint
		if state == "done":
			draw_circle(c + Vector2(r * 0.46, -r * 0.46), r * 0.24, Color("#ffe36e"))
			draw_arc(c + Vector2(r * 0.46, -r * 0.46), r * 0.24, 0.0, TAU, 16, Color("#d97e1c"), 1.5, true)


class AdventureFootprints extends Control:
	var active_step: int = 1 # 1..3 (or 0 when all done)
	var completed_steps: int = 0 # 0..3
	var step_states: Array[String] = ["active", "todo", "todo"]
	var compact: bool = false
	var _row: HBoxContainer
	var _badges: Array[FootprintBadge] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rebuild()

	func configure(p_active_step: int, p_step1_done: bool, p_step2_done: bool, p_step3_done: bool, p_compact: bool = false) -> void:
		compact = p_compact
		active_step = p_active_step
		var dones := [p_step1_done, p_step2_done, p_step3_done]
		completed_steps = int(p_step1_done) + int(p_step2_done) + int(p_step3_done)
		step_states.clear()
		for i in range(3):
			var s_num := i + 1
			if dones[i]:
				step_states.append("done")
			elif s_num == active_step:
				step_states.append("active")
			else:
				step_states.append("todo")
		if is_inside_tree():
			_rebuild()

	func _rebuild() -> void:
		for ch in get_children():
			ch.queue_free()
		_badges.clear()

		var b_sz := Vector2(22, 22) if compact else Vector2(46, 46)
		var dot_sz := Vector2(9, 8) if compact else Vector2(22, 12)
		custom_minimum_size = Vector2(b_sz.x * 3.0 + dot_sz.x * 2.0 + (8.0 if compact else 20.0), b_sz.y + 4.0)

		_row = HBoxContainer.new()
		_row.name = "FootprintsRow"
		_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_row.add_theme_constant_override("separation", 3 if compact else 6)
		_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_row)

		for i in range(3):
			var fp := FootprintBadge.new()
			fp.name = "Footprint_%d" % (i + 1)
			fp.step_idx = i + 1
			fp.compact = compact
			fp.custom_minimum_size = b_sz
			fp.state = step_states[i] if i < step_states.size() else "todo"
			_row.add_child(fp)
			_badges.append(fp)

			if i < 2:
				var trail := TrailDots.new()
				trail.lit = (step_states[i] == "done")
				trail.custom_minimum_size = dot_sz
				trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_row.add_child(trail)


class TrailDots extends Control:
	var lit: bool = false

	func _draw() -> void:
		var cy := size.y * 0.5
		var col := Color("#5bb87d") if lit else Color("#d2bea2")
		draw_circle(Vector2(size.x * 0.28, cy), 2.8, col)
		draw_circle(Vector2(size.x * 0.72, cy), 2.8, col)


# ==============================================================================
# STEP 1 PLANNER: 1-2 REVIEW WORDS (FROM VOCAB HISTORY) + 1-2 NEW WORDS
# ==============================================================================
static func build_step1_plan(theme: Dictionary, animal_id: String) -> Array[Dictionary]:
	var review_pool: Array = (theme.get("review_items", []) as Array).duplicate()
	var new_pool: Array = (theme.get("new_items", []) as Array).duplicate()

	# Inspect vocab_mastery across active languages to prioritize real seen/practiced words for review
	var seen_counts := {}
	var active_langs: Array[String] = []
	if GameState.lang == "zh" or GameState.lang == "both":
		active_langs.append("zh")
	if GameState.lang == "en" or GameState.lang == "both":
		active_langs.append("en")
	for lk in active_langs:
		var lm = GameState.vocab_mastery.get(lk, {})
		if lm is Dictionary:
			for iid in lm:
				var rec = lm[iid]
				if rec is Dictionary:
					seen_counts[str(iid)] = maxi(int(seen_counts.get(str(iid), 0)), int(rec.get("seen", 0)))

	# 1. Select 1-2 review words (seen words from theme first, else any seen word in ITEMS, else theme familiar words)
	var chosen_review: Array[String] = []
	for rid in review_pool:
		var s := str(rid)
		if int(seen_counts.get(s, 0)) > 0 and GameData.ITEMS.has(s) and not (s in chosen_review):
			chosen_review.append(s)
		if chosen_review.size() >= 2:
			break
	if chosen_review.is_empty():
		# Check if child has any seen word from the theme's new pool or overall vocab
		for iid in seen_counts:
			if int(seen_counts[iid]) > 0 and GameData.ITEMS.has(iid) and not (iid in chosen_review):
				var it_def: Dictionary = GameData.ITEMS[iid]
				if str(it_def.get("type", "svg")) == "svg":
					chosen_review.append(iid)
					break
	for rid in review_pool:
		if chosen_review.size() >= 2:
			break
		var s := str(rid)
		if GameData.ITEMS.has(s) and not (s in chosen_review):
			chosen_review.append(s)

	# Keep 1 or 2 review words so total is 3 (1 review + 2 new, or 2 review + 1 new)
	var target_review := 2 if chosen_review.size() >= 2 else 1
	chosen_review = chosen_review.slice(0, target_review)

	# 2. Select 1-2 new words (unseen words from theme["new_items"] first, never repeating review words)
	var chosen_new: Array[String] = []
	var target_new := 3 - chosen_review.size()
	for nid in new_pool:
		var s := str(nid)
		if int(seen_counts.get(s, 0)) == 0 and GameData.ITEMS.has(s) and not (s in chosen_review) and not (s in chosen_new):
			chosen_new.append(s)
		if chosen_new.size() >= target_new:
			break
	for nid in new_pool:
		if chosen_new.size() >= target_new:
			break
		var s := str(nid)
		if GameData.ITEMS.has(s) and not (s in chosen_review) and not (s in chosen_new):
			chosen_new.append(s)

	var all_theme_items: Array[String] = []
	for x in review_pool:
		if GameData.ITEMS.has(str(x)) and not (str(x) in all_theme_items):
			all_theme_items.append(str(x))
	for x in new_pool:
		if GameData.ITEMS.has(str(x)) and not (str(x) in all_theme_items):
			all_theme_items.append(str(x))

	var plan: Array[Dictionary] = []
	for iid in chosen_review:
		plan.append(_make_discover_round(iid, "review", theme, animal_id, all_theme_items))
	for iid in chosen_new:
		plan.append(_make_discover_round(iid, "new", theme, animal_id, all_theme_items))
	return plan

static func _make_discover_round(item_id: String, tag: String, theme: Dictionary, animal_id: String, theme_items: Array[String]) -> Dictionary:
	# Reuse a real Level-1 round from GameData.ROUNDS if one directly targets item_id!
	var fallback_match: Dictionary = {}
	for r in GameData.ROUNDS:
		var corr: Array = r.get("correct", [])
		if not (item_id in corr):
			continue
		if r.has("animals") and not (animal_id in r["animals"]):
			continue
		var mn := int(r.get("min_level", 1))
		if mn == 1:
			var out: Dictionary = r.duplicate(true)
			out["correct"] = [item_id]
			out["adventure_tag"] = tag
			return out
		elif fallback_match.is_empty():
			fallback_match = r
	if not fallback_match.is_empty():
		var out2: Dictionary = fallback_match.duplicate(true)
		out2["correct"] = [item_id]
		out2["adventure_tag"] = tag
		return out2

	# Clean toddler-friendly bilingual fallback round using real theme items as distractors
	var it := GameData.get_item(item_id)
	var wrongs: Array = []
	for cand in theme_items:
		if cand != item_id and not (cand in wrongs):
			wrongs.append(cand)
	for extra in ["apple", "ball", "hat", "sun", "car", "book"]:
		if wrongs.size() >= 4:
			break
		if extra != item_id and not (extra in wrongs) and GameData.ITEMS.has(extra):
			wrongs.append(extra)
	var p_en := "{name} wants the %s! Can you find it?" % str(it.get("en", item_id))
	var p_zh := "{name}想要「%s」，幫幫忙找出來吧！" % str(it.get("zh", item_id))
	if tag == "new":
		p_en = "Let's learn a new word: %s!" % str(it.get("en", item_id))
		p_zh = "一起認識新朋友：「%s」在哪裡？" % str(it.get("zh", item_id))
	return {
		"id": "adv-s1-%s-%s" % [str(theme.get("id", "day")), item_id],
		"category": str(theme.get("discover_cat", "food")),
		"min_level": 1,
		"max_level": 1,
		"feeling": "happy",
		"prompt_en": p_en,
		"prompt_zh": p_zh,
		"praise_en": "Yay! %s!" % str(it.get("en", item_id)),
		"praise_zh": "好棒！是%s！" % str(it.get("zh", item_id)),
		"correct": [item_id],
		"wrong": wrongs,
		"adventure_tag": tag,
	}


# ==============================================================================
# COMPACT VILLAGE HUB QUICK STRIP (SMALL UNOBTRUSIVE ADVENTURE PILL + BUDDY COTTAGE!)
# ==============================================================================
static func build_hub_hero_banner(app: Control) -> Control:
	var prof: String = app._layout_profile
	var is_ph_port: bool = app._is_phone_port()
	var is_ph_land: bool = (prof == "phone_land")

	var adv: Dictionary = GameState.ensure_today_adventure()
	var theme: Dictionary = GameState.get_today_adventure_theme()
	var done1: bool = bool(adv.get("step1_done", false))
	var done2: bool = bool(adv.get("step2_done", false))
	var done3: bool = bool(adv.get("step3_done", false))
	var all_done: bool = bool(adv.get("completed", false)) or (done1 and done2 and done3)
	var next_step: int = GameState.get_adventure_next_step()

	var wrap := CenterContainer.new()
	wrap.name = "TodayAdventureWrap"
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var row := HBoxContainer.new()
	row.name = "TodayAdventureBanner"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6 if is_ph_port else 10)
	wrap.add_child(row)

	var pill_h := 38.0 if (is_ph_port or is_ph_land) else 44.0
	var adv_w := 236.0 if is_ph_port else (270.0 if is_ph_land else 310.0)
	var map_sz := 38 if (is_ph_port or is_ph_land) else 44
	var cot_w := 160.0 if is_ph_port else (178.0 if is_ph_land else 206.0)
	var ic_sz := 22 if (is_ph_port or is_ph_land) else 26
	var fsz := 12 if (is_ph_port or is_ph_land) else 14
	if GameState.lang == "both":
		fsz = 11 if is_ph_port else 12

	# 1. Compact Today's Adventure pill (tiny, neat, zero visual clutter!)
	var hero_btn := Button.new()
	hero_btn.name = "BtnTodayAdventure"
	hero_btn.custom_minimum_size = Vector2(adv_w, pill_h)
	var bg_col := Color("#e2f8e6") if all_done else Color("#fff2c9")
	var rim_col := Color("#4aa86d") if all_done else Color("#e69538")
	UIFactory.style_button(hero_btn, bg_col, 22, rim_col, fsz, 4, true)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.offset_left = 10
	hbox.offset_right = -10
	hbox.offset_top = 2
	hbox.offset_bottom = -4
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_btn.add_child(hbox)

	var th_img := UIFactory.make_tex_rect(str(theme.get("icon", "res://assets/felt/items/sun.png")), Vector2(ic_sz, ic_sz), true)
	th_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(th_img)

	var short_title: String = app._t("adv_title")
	if GameState.lang == "both":
		short_title = GameData.fmt_zh("小冒險", GameState.zh_script) if is_ph_port else GameData.fmt_zh("今日小冒險", GameState.zh_script)
	var hl := UIFactory.make_label(short_title, fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	hl.name = "AdventureThemeTitle"
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(hl)

	var fps := AdventureFootprints.new()
	fps.name = "HubAdventureFootprints"
	fps.configure(0 if all_done else next_step, done1, done2, done3, true)
	hbox.add_child(fps)

	hero_btn.pressed.connect(func():
		AudioMgr.sfx_pick()
		var cur_adv := GameState.ensure_today_adventure()
		var is_fin := bool(cur_adv.get("completed", false))
		if is_fin:
			open_adventure_map_modal(app)
		else:
			app.start_adventure_step(GameState.get_adventure_next_step())
	)
	row.add_child(hero_btn)

	# 2. Compact Adventure 3-Step Map circle button
	var map_btn := UIFactory.make_icon_circle_button("res://assets/ui/sparkles.svg", "M", Color("#fff7e2"), map_sz)
	map_btn.name = "BtnAdventureMap"
	map_btn.pressed.connect(func():
		AudioMgr.sfx_click()
		open_adventure_map_modal(app)
	)
	row.add_child(map_btn)

	# 3. Cozy Buddy Cottage entry pill (夥伴小屋)
	var cot_btn := Button.new()
	cot_btn.name = "BtnBuddyCottage"
	cot_btn.custom_minimum_size = Vector2(cot_w, pill_h)
	UIFactory.style_button(cot_btn, Color("#ffeadf"), 22, Color("#de8c64"), fsz, 4, true)

	var chb := HBoxContainer.new()
	chb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chb.offset_left = 10
	chb.offset_right = -10
	chb.offset_top = 2
	chb.offset_bottom = -4
	chb.alignment = BoxContainer.ALIGNMENT_CENTER
	chb.add_theme_constant_override("separation", 6)
	chb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cot_btn.add_child(chb)

	var c_ic := UIFactory.make_tex_rect("res://assets/felt/items/bed.png", Vector2(ic_sz, ic_sz), true)
	c_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chb.add_child(c_ic)

	var c_title: String = app._t("btn_cottage")
	if GameState.lang == "both":
		c_title = GameData.fmt_zh("夥伴小屋", GameState.zh_script)
	var clbl := UIFactory.make_label(c_title, fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	clbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	clbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chb.add_child(clbl)

	var cbadge := PanelContainer.new()
	cbadge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cbadge.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff9eb"), 11, 1, Color("#de8c64"), 1, 6, 1, 1))
	var cbadge_lbl := UIFactory.make_label(GameState.cottage_progress(), 11 if is_ph_port else 12, Color("#9e4e24"))
	cbadge_lbl.name = "HubCottageProgressLabel"
	cbadge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cbadge.add_child(cbadge_lbl)
	chb.add_child(cbadge)

	cot_btn.pressed.connect(func():
		AudioMgr.sfx_pick()
		GameState.leave_adventure()
		app.show_screen("cottage")
	)
	row.add_child(cot_btn)

	return wrap


# ==============================================================================
# VISUAL 3-STEP ADVENTURE MAP MODAL (CONTINUE OR RE-CHOOSE ANY STEP / RESTART)
# ==============================================================================
static func open_adventure_map_modal(app: Control) -> void:
	app._clear_modal()
	app._active_playboard_kind = ""
	app._modal_layer.visible = true

	var is_ph_port: bool = app._is_phone_port()
	var is_ph_land: bool = (app._layout_profile == "phone_land")
	var vp: Vector2 = app.get_viewport_rect().size

	var adv: Dictionary = GameState.ensure_today_adventure()
	var theme: Dictionary = GameState.get_today_adventure_theme()
	var done1: bool = bool(adv.get("step1_done", false))
	var done2: bool = bool(adv.get("step2_done", false))
	var done3: bool = bool(adv.get("step3_done", false))
	var all_done: bool = bool(adv.get("completed", false)) or (done1 and done2 and done3)
	var next_step: int = GameState.get_adventure_next_step()

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.56)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	app._modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	app._modal_layer.add_child(center)

	var board_w := minf(760.0, vp.x - (18.0 if is_ph_port else 36.0))
	var board := PanelContainer.new()
	board.name = "AdventureMapModal"
	board.custom_minimum_size = Vector2(board_w, 0)
	board.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fcf4e6"), 34, 4, Color("#e09844"), 10, 16 if is_ph_port else 24, 14 if is_ph_land else 18, 8))
	UIFactory.add_stitch_to_panel(board, Color("#fcf4e6"), 34)
	center.add_child(board)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8 if is_ph_land else 12)
	board.add_child(vb)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var close_sz := 44 if (is_ph_port or is_ph_land) else 48
	var close_b := UIFactory.make_icon_circle_button("", "", Color("#f5e8d6"), close_sz)
	UIFactory.set_button_felt_icon(close_b, "close", 20)
	close_b.pressed.connect(func(): AudioMgr.sfx_click(); app._close_modal())
	hdr.add_child(close_b)

	var mid_h := VBoxContainer.new()
	mid_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var th_lbl := "%s · %s" % [app._t("adv_title"), app._tp(str(theme.get("en", "")), str(theme.get("zh", "")))]
	mid_h.add_child(UIFactory.make_label(th_lbl, 19 if is_ph_port else 24, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true))
	var ani := GameData.get_animal(GameState.animal_id)
	var story_en := str(theme.get("story_en", "")).replace("{name}", str(ani["en"]))
	var story_zh := str(theme.get("story_zh", "")).replace("{name}", str(ani["zh"]))
	mid_h.add_child(UIFactory.make_label(app._tp(story_en, story_zh), 13 if is_ph_port else 15, UIFactory.COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, true))
	hdr.add_child(mid_h)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(close_sz, close_sz)
	hdr.add_child(sp)

	# 3 Visual Footprints centered
	var fp_cc := CenterContainer.new()
	vb.add_child(fp_cc)
	var fps := AdventureFootprints.new()
	fps.name = "MapAdventureFootprints"
	fps.configure(0 if all_done else next_step, done1, done2, done3, false)
	fp_cc.add_child(fps)

	# 3 Big Visual Tappable Step Cards (allows resuming OR picking any step directly!)
	var step_row := HBoxContainer.new()
	step_row.alignment = BoxContainer.ALIGNMENT_CENTER
	step_row.add_theme_constant_override("separation", 8 if is_ph_port else 14)
	vb.add_child(step_row)

	var s2_kind := str((theme.get("step2", {}) as Dictionary).get("kind", "find"))
	var s2_icon := "res://assets/felt/covers/flashlight.png" if s2_kind == "flashlight" else ("res://assets/felt/covers/curtain.png" if s2_kind == "peekaboo" else ("res://assets/ui/numbers.svg" if s2_kind == "count" else "res://assets/felt/ui/magnifier.png"))
	var step_specs := [
		[1, app._t("adv_step1"), str(theme.get("icon", "res://assets/felt/items/sun.png")), true, done1],
		[2, app._t("adv_step2"), s2_icon, s2_icon.begins_with("res://assets/felt/"), done2],
		[3, app._t("adv_step3"), "res://assets/felt/items/moon.png", true, done3],
	]
	var card_w := 134 if is_ph_port else (186 if is_ph_land else 204)
	var card_h := 132 if is_ph_port else (118 if is_ph_land else 146)

	for spec in step_specs:
		var snum: int = spec[0]
		var sname: String = spec[1]
		var sicon: String = spec[2]
		var is_plush: bool = bool(spec[3])
		var is_done: bool = bool(spec[4])
		var is_cur: bool = (not all_done and snum == next_step)

		var scard := Button.new()
		scard.name = "AdvStepCard_%d" % snum
		scard.custom_minimum_size = Vector2(card_w, card_h)
		var cbg := Color("#dff5e4") if is_done else (Color("#fff2c2") if is_cur else Color("#fffaf0"))
		var crim := Color("#4aa86d") if is_done else (UIFactory.COL_ORANGE if is_cur else Color("#dcc4a4"))
		UIFactory.style_button(scard, cbg, 24, crim, 15, 6 if is_cur else 4, true)

		var scv := VBoxContainer.new()
		scv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scv.offset_left = 8; scv.offset_right = -8; scv.offset_top = 8; scv.offset_bottom = -8
		scv.alignment = BoxContainer.ALIGNMENT_CENTER
		scv.add_theme_constant_override("separation", 4)
		scv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scard.add_child(scv)

		var ic_cc := CenterContainer.new()
		ic_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ico_sz := 48 if (is_ph_port or is_ph_land) else 62
		ic_cc.add_child(UIFactory.make_tex_rect(sicon, Vector2(ico_sz, ico_sz), is_plush))
		scv.add_child(ic_cc)

		var slbl := UIFactory.make_label(sname, 14 if is_ph_port else 16, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		slbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scv.add_child(slbl)

		var cap_snum: int = snum
		scard.pressed.connect(func():
			AudioMgr.sfx_pick()
			app._close_modal()
			app.start_adventure_step(cap_snum)
		)
		step_row.add_child(scard)

	# Bottom Actions: Continue (exact paused step) + Restart from Step 1 (same theme!)
	var act_row := HFlowContainer.new()
	act_row.alignment = FlowContainer.ALIGNMENT_CENTER
	act_row.add_theme_constant_override("h_separation", 12)
	act_row.add_theme_constant_override("v_separation", 8)
	vb.add_child(act_row)

	var cont_txt: String = app._t("adv_start_btn") if (not done1 and not done2 and not done3) else (app._t("adv_restart") if all_done else app._fmt_num("adv_continue_fmt", next_step))
	var b_cont := UIFactory.make_pill_button(cont_txt, UIFactory.COL_YELLOW, "res://assets/felt/ui/play.png", 17 if is_ph_port else 19, 52)
	b_cont.name = "BtnAdvContinue"
	b_cont.pressed.connect(func():
		AudioMgr.sfx_pick()
		app._close_modal()
		if all_done:
			GameState.reset_today_adventure_steps()
			app.start_adventure_step(1)
		else:
			app.start_adventure_step(next_step)
	)
	act_row.add_child(b_cont)

	if done1 or done2 or done3:
		var b_rst := UIFactory.make_pill_button(app._t("adv_restart"), Color("#f5ebdd"), "", 15 if is_ph_port else 17, 48)
		b_rst.name = "BtnAdvRestart"
		b_rst.pressed.connect(func():
			AudioMgr.sfx_click()
			app._close_modal()
			GameState.reset_today_adventure_steps()
			app.start_adventure_step(1)
		)
		act_row.add_child(b_rst)
