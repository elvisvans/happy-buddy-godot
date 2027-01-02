class_name BuddyCottageScreen
extends RefCounted

# Buddy's Cozy Cottage (夥伴溫暖小屋)
# A calm, pressure-free wool-felt room that the child slowly decorates with earned & starter stickers:
# - 3 cozy zones (Sleep Nook / Table / Window), max 2 items per zone (never cluttered)
# - Positive learned-together milestones (grew a flower, wearing chosen hat, decorated room, treat, bubbles)
# - ZERO hunger, sickness, sadness, decay, or scolding prompts
# - Switching buddies preserves ALL learning progress & cottage decorations
# - All placements & positive milestones persist in save schema v4

const ZONE_SLOT_ANCHORS := {
	"window": [Vector2(0.28, 0.22), Vector2(0.72, 0.22)],
	"table":  [Vector2(0.24, 0.48), Vector2(0.76, 0.48)],
	"bed":    [Vector2(0.11, 0.72), Vector2(0.27, 0.76)],
}

var _app: Control
var selected_zone: String = "window"
var selected_slot: int = -1
var _room_stage: Control
var _cottage_buddy: FeltPuppets.FeltBuddy
var _slot_buttons: Dictionary = {} # "zone:idx" -> Button
var _bed_prop: TextureRect
var _grown_flower: TextureRect
var _milestone_pill: Control

func _init(app: Control) -> void:
	_app = app

func clear_refs() -> void:
	_room_stage = null
	_cottage_buddy = null
	_slot_buttons.clear()
	_bed_prop = null
	_grown_flower = null
	_milestone_pill = null

func build_screen(host: Control) -> void:
	clear_refs()
	var prof: String = _app._layout_profile
	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (prof == "phone_land")

	var vb := VBoxContainer.new()
	vb.name = "BuddyCottageRoot"
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 4 if (is_ph_port or is_ph_land) else 6)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(vb)

	# --- TOP HEADER BAR: HOME + TITLE + JOYFUL OPTIONAL BUDDY ACTIVITIES ---
	var hdr := HBoxContainer.new()
	hdr.name = "CottageHeader"
	hdr.add_theme_constant_override("separation", 6 if is_ph_port else 8)
	vb.add_child(hdr)

	var btn_sz := 42 if (is_ph_port or is_ph_land) else 50
	var b_home := UIFactory.make_icon_circle_button("res://assets/ui/home.svg", "H", UIFactory.COL_CREAM, btn_sz)
	b_home.name = "BtnCottageHome"
	b_home.pressed.connect(func():
		AudioMgr.sfx_click()
		_app.show_screen("title")
	)
	hdr.add_child(b_home)

	var ani := GameData.get_animal(GameState.animal_id)
	var title_str := "%s · %s" % [_app._t("cottage_title"), _app._tp(str(ani["en"]), str(ani["zh"]))]
	if is_ph_port and GameState.lang == "both":
		title_str = GameData.fmt_zh("夥伴小屋", GameState.zh_script) + " · " + str(ani["zh"])
	var title_lbl := UIFactory.make_label(title_str, 15 if is_ph_port else (18 if is_ph_land else 23), UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	title_lbl.name = "CottageTitleLabel"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hdr.add_child(title_lbl)

	# Joyful optional actions: Dress Up, Treat, Bubbles, Grow Flower, Invite Buddy (ZERO hunger/sick meters!)
	var b_dress := UIFactory.make_icon_circle_button("res://assets/felt/items/hat.png", "D", Color("#fbd6e8"), btn_sz)
	b_dress.name = "BtnCottageWardrobe"
	b_dress.pressed.connect(func():
		AudioMgr.sfx_pick()
		WardrobeGacha.open_wardrobe_modal(_app, func():
			if not GameState.get_buddy_outfit(GameState.animal_id).is_empty():
				GameState.unlock_buddy_skill("picked_outfit")
			_app.show_screen("cottage", false)
		)
	)
	hdr.add_child(b_dress)

	var b_treat := UIFactory.make_icon_circle_button("res://assets/felt/items/cookie.png", "T", Color("#ffe7c2"), btn_sz)
	b_treat.name = "BtnCottageTreat"
	b_treat.pressed.connect(_on_cottage_treat)
	hdr.add_child(b_treat)

	var b_bubble := UIFactory.make_icon_circle_button("res://assets/felt/toys/soap_bubble.png", "B", Color("#d4f2ff"), btn_sz)
	b_bubble.name = "BtnCottageBubble"
	b_bubble.pressed.connect(_on_cottage_bubble)
	hdr.add_child(b_bubble)

	var b_flower := UIFactory.make_icon_circle_button("res://assets/felt/items/flower.png", "F", Color("#dcf7df"), btn_sz)
	b_flower.name = "BtnCottageFlower"
	b_flower.pressed.connect(_on_cottage_flower)
	hdr.add_child(b_flower)

	var b_switch := UIFactory.make_icon_circle_button("res://assets/ui/sparkles.svg", "S", Color("#fff2bd"), btn_sz)
	b_switch.name = "BtnCottageSwitchBuddy"
	b_switch.pressed.connect(func():
		AudioMgr.sfx_click()
		_open_buddy_switcher_modal()
	)
	hdr.add_child(b_switch)

	# --- LIVING WOOL-FELT COTTAGE ROOM DIORAMA (3 ZONES + BUDDY + LEARNED FLOWER) ---
	_room_stage = Control.new()
	_room_stage.name = "CottageRoomStage"
	_room_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_room_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_room_stage.clip_contents = true
	_room_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_room_stage)

	# Cozy wool plush bed prop in Sleep Nook (bottom-left floor)
	_bed_prop = UIFactory.make_tex_rect("res://assets/felt/items/bed.png", Vector2(118, 96), true)
	_bed_prop.name = "CottageBedProp"
	_bed_prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_room_stage.add_child(_bed_prop)

	# Optional blooming wool flower learned together (meadow_stage >= 1 or grew_flower!)
	if GameState.has_buddy_milestone("grew_flower"):
		_grown_flower = UIFactory.make_tex_rect("res://assets/felt/items/flower.png", Vector2(74, 74), true)
		_grown_flower.name = "CottageGrownFlower"
		_grown_flower.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_room_stage.add_child(_grown_flower)

	# Active Buddy sitting warmly on the braided rug in the center!
	_cottage_buddy = FeltPuppets.FeltBuddy.new()
	_cottage_buddy.name = "CottageBuddy"
	_cottage_buddy.setup(GameState.animal_id, "happy", true, true, "wood")
	_cottage_buddy.tapped.connect(func():
		AudioMgr.sfx_star()
		_cottage_buddy.play_hop()
		var bpos := _cottage_buddy.global_position + _cottage_buddy.size * 0.5
		_app._stage.burst_hearts(bpos, 9)
		_app._stage.burst_stars(bpos, 12, Color("#ffe066"))
		var cur_a := GameData.get_animal(GameState.animal_id)
		AudioMgr.speak_bilingual("Hi! Welcome to our cozy cottage!", "哈囉！歡迎來到%s的溫暖小屋！" % str(cur_a["zh"]))
	)
	_room_stage.add_child(_cottage_buddy)

	# 3 Zones x 2 Curated Decor Spots (Sleep Nook, Table, Window)
	for z in GameData.COTTAGE_ZONES:
		var zid: String = str(z["id"])
		var max_n: int = int(z.get("max_items", 2))
		var placed: Array = GameState.get_cottage_zone_items(zid)
		for si in range(max_n):
			var sid: String = str(placed[si]) if si < placed.size() else ""
			var slot_btn := _make_room_slot_button(zid, si, sid)
			_room_stage.add_child(slot_btn)
			_slot_buttons["%s:%d" % [zid, si]] = slot_btn

	# Positive Learned-Together Memories Strip (purely joyful skills — ZERO guilt/needs!)
	_milestone_pill = _build_positive_milestone_strip()
	_room_stage.add_child(_milestone_pill)

	_room_stage.resized.connect(_layout_room_elements)
	_app.call_deferred("_cottage_layout_room")

	# --- BOTTOM ZONE SELECTOR + UNLOCKED STICKER TRAY ---
	var tray := PanelContainer.new()
	tray.name = "CottageTrayPanel"
	tray.custom_minimum_size = Vector2(0, 144 if is_ph_land else (164 if is_ph_port else 172))
	tray.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.97, 0.91, 0.94), 26, 3, Color("#d8b690"), 5, 12, 8, 5))
	UIFactory.add_stitch_to_panel(tray, Color("#fcf4e6"), 26)
	vb.add_child(tray)

	var tvb := VBoxContainer.new()
	tvb.add_theme_constant_override("separation", 6)
	tray.add_child(tvb)

	# Zone tabs (Sleep Nook / Table / Window) + optional Put Away button for selected filled slot
	var zrow := HBoxContainer.new()
	zrow.name = "CottageZoneTabs"
	zrow.alignment = BoxContainer.ALIGNMENT_CENTER
	zrow.add_theme_constant_override("separation", 6 if is_ph_port else 10)
	tvb.add_child(zrow)

	var z_fsz := 12 if is_ph_port else (13 if is_ph_land else 15)
	if GameState.lang == "both":
		z_fsz = 11 if is_ph_port else 12
	var z_h := 36 if (is_ph_port or is_ph_land) else 40

	for z in GameData.COTTAGE_ZONES:
		var zid: String = str(z["id"])
		var cnt: int = GameState.get_cottage_zone_items(zid).size()
		var max_n: int = int(z.get("max_items", 2))
		var is_sel: bool = (selected_zone == zid)
		var z_name: String = _app._tp(str(z["en"]), str(z["zh"]))
		if is_ph_port and GameState.lang == "both":
			z_name = GameData.fmt_zh(str(z["zh"]), GameState.zh_script)
		var zb := UIFactory.make_pill_button("%s (%d/%d)" % [z_name, cnt, max_n], UIFactory.COL_YELLOW if is_sel else Color("#fffaf2"), str(z["icon"]), z_fsz, z_h)
		zb.name = "ZoneTab_" + zid
		var cap_zid: String = zid
		zb.pressed.connect(func():
			AudioMgr.sfx_click()
			selected_zone = cap_zid
			selected_slot = -1
			_app.show_screen("cottage", false)
		)
		zrow.add_child(zb)

	var cur_zone_items := GameState.get_cottage_zone_items(selected_zone)
	if selected_slot >= 0 and selected_slot < cur_zone_items.size():
		var rem_btn := UIFactory.make_pill_button(_app._t("cottage_remove_item"), Color("#fad8dc"), "", z_fsz, z_h)
		rem_btn.name = "BtnCottageRemoveSlot"
		var cap_z := selected_zone
		var cap_s := selected_slot
		rem_btn.pressed.connect(func():
			AudioMgr.sfx_cottage_remove()
			GameState.remove_cottage_sticker(cap_z, cap_s)
			selected_slot = -1
			_app.show_screen("cottage", false)
		)
		zrow.add_child(rem_btn)

	# Scrollable tray of ALL usable stickers (6 starter base felt stickers + earned collectible stickers!)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIFactory.style_scroll_container(scroll)
	tvb.add_child(scroll)

	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 10)
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll.add_child(srow)

	var st_btn_sz := Vector2(86, 76) if is_ph_land else (Vector2(92, 84) if is_ph_port else Vector2(102, 88))
	for st in GameData.all_stickers():
		if not GameState.is_sticker_unlocked(str(st["id"])):
			continue
		var sb := Button.new()
		sb.name = "CottageTraySticker_" + str(st["id"])
		sb.custom_minimum_size = st_btn_sz
		UIFactory.style_button(sb, Color("#fffaf0"), 18, Color("#e2c29c"), 13, 4, false)
		var is_felt := str(st["src"]).begins_with("res://assets/felt/")
		var img_sz := Vector2(st_btn_sz.x - 22.0, st_btn_sz.y - 18.0) if is_felt else Vector2(st_btn_sz.x - 14.0, st_btn_sz.y - 16.0)
		var img := UIFactory.make_tex_rect(str(st["src"]), img_sz, is_felt)
		img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		img.offset_left = -img_sz.x * 0.5
		img.offset_right = img_sz.x * 0.5
		img.offset_top = -img_sz.y * 0.5
		img.offset_bottom = img_sz.y * 0.5
		sb.add_child(img)

		var cap_st: Dictionary = st
		sb.pressed.connect(func():
			var ok := GameState.place_cottage_sticker(selected_zone, str(cap_st["id"]), selected_slot)
			if ok:
				AudioMgr.sfx_cottage_place()
				selected_slot = -1
				_app._stage.burst_stars(sb.global_position + sb.size * 0.5, 14, Color("#ffe066"))
				_app._stage.burst_hearts(sb.global_position + sb.size * 0.5, 6)
				AudioMgr.speak_bilingual(str(cap_st["en"]) + "!", str(cap_st["zh"]) + "！")
				_app.show_screen("cottage", false)
			else:
				AudioMgr.sfx_boing()
				_app._stage.show_floating_badge(sb.global_position + Vector2(sb.size.x * 0.5, -30.0), _app._t("cottage_zone_full"), Color("#fff0e4"), Color("#e89a72"), false)
		)
		srow.add_child(sb)

func _make_room_slot_button(zid: String, slot_idx: int, sticker_id: String) -> Button:
	var b := Button.new()
	b.name = "CottageSlot_%s_%d" % [zid, slot_idx]
	b.set_meta("zone_id", zid)
	b.set_meta("slot_idx", slot_idx)
	b.set_meta("sticker_id", sticker_id)
	var is_sel_slot: bool = (selected_zone == zid and (selected_slot == slot_idx or (selected_slot == -1 and sticker_id == "")))
	var has_item: bool = (sticker_id != "")
	var bg := Color("#fff8e8") if has_item else (Color(1.0, 0.96, 0.80, 0.78) if is_sel_slot else Color(1.0, 0.98, 0.92, 0.48))
	var rim := Color("#e07c24") if (selected_zone == zid and selected_slot == slot_idx) else (Color("#e8a84a") if is_sel_slot else Color("#d2b48c"))
	UIFactory.style_button(b, bg, 20, rim, 13, 5 if has_item else 3, true)

	if has_item:
		var st := GameData.get_sticker(sticker_id)
		if not st.is_empty():
			var is_felt := str(st["src"]).begins_with("res://assets/felt/")
			var img := UIFactory.make_tex_rect(str(st["src"]), Vector2(72, 62) if is_felt else Vector2(82, 64), is_felt)
			img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			img.offset_left = 8; img.offset_right = -8; img.offset_top = 6; img.offset_bottom = -8
			b.add_child(img)
	else:
		var plus_lbl := UIFactory.make_label("+", 24, Color("#c99d68") if not is_sel_slot else Color("#d6721e"), HORIZONTAL_ALIGNMENT_CENTER, false)
		plus_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		plus_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		plus_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(plus_lbl)

	var cap_z := zid
	var cap_i := slot_idx
	var cap_sid := sticker_id
	b.pressed.connect(func():
		selected_zone = cap_z
		selected_slot = cap_i
		if cap_sid != "":
			var st_info := GameData.get_sticker(cap_sid)
			AudioMgr.sfx_star()
			_app._stage.burst_hearts(b.global_position + b.size * 0.5, 7)
			_app._stage.burst_stars(b.global_position + b.size * 0.5, 10, Color("#ffe066"))
			if not st_info.is_empty():
				AudioMgr.speak_bilingual(str(st_info["en"]) + "!", str(st_info["zh"]) + "！")
		else:
			AudioMgr.sfx_click()
		_app.show_screen("cottage", false)
	)
	return b

func _build_positive_milestone_strip() -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "CottageMilestoneBar"
	p.add_theme_stylebox_override("panel", UIFactory.make_box(Color(1.0, 0.98, 0.92, 0.88), 18, 2, Color("#dec09a"), 3, 8, 5, 3))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 5)
	p.add_child(hb)

	var learned_any := false
	for m in GameState.get_buddy_positive_milestones():
		if not bool(m.get("learned", false)):
			continue
		learned_any = true
		var mb := Button.new()
		mb.name = "MilestoneChip_" + str(m["id"])
		mb.custom_minimum_size = Vector2(34, 34)
		UIFactory.style_button(mb, Color("#fff5cc"), 16, UIFactory.COL_ORANGE, 12, 2, false)
		var ic := UIFactory.make_tex_rect(str(m["icon"]), Vector2(24, 24), true)
		ic.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		ic.offset_left = -12; ic.offset_right = 12; ic.offset_top = -12; ic.offset_bottom = 12
		mb.add_child(ic)
		var cap_m: Dictionary = m
		mb.pressed.connect(func():
			AudioMgr.sfx_star()
			var txt: String = _app._tp(str(cap_m["en"]), str(cap_m["zh"]))
			_app._stage.show_floating_badge(mb.global_position + Vector2(16.0, 48.0), txt, Color("#fff4c4"), UIFactory.COL_ORANGE, false)
			AudioMgr.speak_bilingual(str(cap_m["en"]), str(cap_m["zh"]))
		)
		hb.add_child(mb)

	if not learned_any:
		var star_ic := UIFactory.make_tex_rect("res://assets/ui/star.svg", Vector2(18, 18), true, 1.5)
		hb.add_child(star_ic)
		hb.add_child(UIFactory.make_label(_app._t("cottage_skills_title"), 12, UIFactory.COL_INK_SOFT))
	return p

func layout_room() -> void:
	_layout_room_elements()

func _layout_room_elements() -> void:
	if not is_instance_valid(_room_stage):
		return
	var rsz := _room_stage.size
	if rsz.x < 100.0 or rsz.y < 100.0:
		var vp: Vector2 = _app.get_viewport_rect().size
		rsz = Vector2(maxf(320.0, vp.x - 32.0), maxf(220.0, vp.y - 240.0))

	var is_ph_port: bool = _app._is_phone_port()
	var is_ph_land: bool = (_app._layout_profile == "phone_land")

	var slot_w := 74.0 if is_ph_port else (74.0 if is_ph_land else 96.0)
	var slot_h := 66.0 if is_ph_port else (62.0 if is_ph_land else 80.0)

	# 1. Cozy wool bed prop in Sleep Nook
	if is_instance_valid(_bed_prop):
		var bw := 92.0 if (is_ph_port or is_ph_land) else 128.0
		var bh := bw * 0.78
		_bed_prop.size = Vector2(bw, bh)
		_bed_prop.position = Vector2(clampf(rsz.x * 0.17 - bw * 0.5, 6.0, rsz.x - bw - 6.0), clampf(rsz.y * 0.84 - bh * 0.5, 6.0, rsz.y - bh - 6.0))

	# 2. Active Buddy seated warmly in the center on the braided rug
	if is_instance_valid(_cottage_buddy):
		var b_dim := 118.0 if is_ph_land else (136.0 if is_ph_port else 174.0)
		_cottage_buddy.size = Vector2(b_dim, b_dim)
		_cottage_buddy.position = Vector2((rsz.x - b_dim) * 0.5, clampf(rsz.y * 0.74 - b_dim * 0.5, 10.0, rsz.y - b_dim - 6.0))

	# 3. Grown wool flower beside the rug (positive milestone visual!)
	if is_instance_valid(_grown_flower):
		var f_dim := 56.0 if (is_ph_port or is_ph_land) else 76.0
		_grown_flower.size = Vector2(f_dim, f_dim)
		_grown_flower.position = Vector2(clampf(rsz.x * 0.77 - f_dim * 0.5, 6.0, rsz.x - f_dim - 6.0), clampf(rsz.y * 0.80 - f_dim * 0.5, 6.0, rsz.y - f_dim - 6.0))

	# 4. 6 Curated Zone Slots (2 Window, 2 Table, 2 Sleep Nook)
	for zid in ZONE_SLOT_ANCHORS:
		var pts: Array = ZONE_SLOT_ANCHORS[zid]
		for si in range(pts.size()):
			var key := "%s:%d" % [zid, si]
			var sb: Button = _slot_buttons.get(key, null) as Button
			if is_instance_valid(sb):
				var norm: Vector2 = pts[si]
				sb.size = Vector2(slot_w, slot_h)
				sb.position = Vector2(
					clampf(norm.x * rsz.x - slot_w * 0.5, 6.0, maxf(6.0, rsz.x - slot_w - 6.0)),
					clampf(norm.y * rsz.y - slot_h * 0.5, 6.0, maxf(6.0, rsz.y - slot_h - 6.0))
				)

	# 5. Learned-Together Milestone Strip tucked neatly at top-right of room
	if is_instance_valid(_milestone_pill):
		var msz := _milestone_pill.get_combined_minimum_size()
		_milestone_pill.size = msz
		_milestone_pill.position = Vector2(maxf(8.0, rsz.x - msz.x - 8.0), 6.0)

func _on_cottage_treat() -> void:
	AudioMgr.sfx_pick()
	AudioMgr.sfx_star()
	GameState.unlock_buddy_skill("shared_treat")
	if is_instance_valid(_cottage_buddy):
		_cottage_buddy.play_celebrate_dance("eat")
		var bpos := _cottage_buddy.global_position + _cottage_buddy.size * 0.5
		_app._stage.burst_reaction(bpos, "eat", 2)
		_app._stage.show_floating_badge(bpos + Vector2(0, -86.0), _app._t("cottage_treat_say"), Color("#fff4c4"), UIFactory.COL_ORANGE, false)
	AudioMgr.speak_bilingual(GameData.t("cottage_treat_say", "en", GameState.zh_script), GameData.t("cottage_treat_say", "zh", GameState.zh_script))
	_refresh_milestones_in_place()

func _on_cottage_bubble() -> void:
	AudioMgr.sfx_sparkle()
	AudioMgr.sfx_pop(2)
	GameState.unlock_buddy_skill("bubble_play")
	if is_instance_valid(_cottage_buddy):
		_cottage_buddy.play_celebrate_dance("wash")
		var bpos := _cottage_buddy.global_position + _cottage_buddy.size * 0.5
		_app._stage.burst_reaction(bpos, "wash", 2)
		_app._stage.show_floating_badge(bpos + Vector2(0, -86.0), _app._t("cottage_bubble_say"), Color("#e0f6ff"), Color("#56a8d6"), false)
	AudioMgr.speak_bilingual(GameData.t("cottage_bubble_say", "en", GameState.zh_script), GameData.t("cottage_bubble_say", "zh", GameState.zh_script))
	_refresh_milestones_in_place()

func _on_cottage_flower() -> void:
	AudioMgr.sfx_celebrate()
	AudioMgr.sfx_star()
	GameState.unlock_buddy_skill("grew_flower")
	if is_instance_valid(_cottage_buddy):
		_cottage_buddy.play_hop()
		var bpos := _cottage_buddy.global_position + _cottage_buddy.size * 0.5
		_app._stage.burst_stars(bpos, 18, Color("#ffe066"))
		_app._stage.burst_hearts(bpos, 8)
		_app._stage.show_floating_badge(bpos + Vector2(0, -86.0), _app._t("cottage_flower_say"), Color("#e3f8e6"), Color("#4da66b"), false)
	AudioMgr.speak_bilingual(GameData.t("cottage_flower_say", "en", GameState.zh_script), GameData.t("cottage_flower_say", "zh", GameState.zh_script))
	_app.show_screen("cottage", false)

func _refresh_milestones_in_place() -> void:
	if not is_instance_valid(_room_stage):
		return
	if is_instance_valid(_milestone_pill):
		_milestone_pill.queue_free()
	_milestone_pill = _build_positive_milestone_strip()
	_room_stage.add_child(_milestone_pill)
	_layout_room_elements()

func _open_buddy_switcher_modal() -> void:
	_app._clear_modal()
	_app._modal_layer.visible = true

	var dim := ColorRect.new()
	dim.color = Color(0.20, 0.14, 0.11, 0.56)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_app._modal_layer.add_child(center)

	var vp: Vector2 = _app.get_viewport_rect().size
	var board := PanelContainer.new()
	board.name = "CottageBuddySwitcherModal"
	board.custom_minimum_size = Vector2(minf(680.0, vp.x - 24.0), 0)
	board.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fcf4e6"), 30, 4, UIFactory.COL_ORANGE, 10, 18, 16, 8))
	UIFactory.add_stitch_to_panel(board, Color("#fcf4e6"), 30)
	center.add_child(board)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	board.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var close_b := UIFactory.make_icon_circle_button("", "", Color("#f5e8d6"), 44)
	UIFactory.set_button_felt_icon(close_b, "close", 20)
	close_b.pressed.connect(func(): AudioMgr.sfx_click(); _app._close_modal())
	hdr.add_child(close_b)
	var tl := UIFactory.make_label(_app._t("cottage_buddy_switch"), 21, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tl)
	var sp := Control.new(); sp.custom_minimum_size = Vector2(44, 44); hdr.add_child(sp)

	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 10)
	vb.add_child(flow)

	for a in GameData.ANIMALS:
		var aid: String = str(a["id"])
		var is_act := (aid == GameState.animal_id)
		var btn := UIFactory.make_pill_button(_app._tp(str(a["en"]), str(a["zh"])), UIFactory.COL_YELLOW if is_act else Color("#fffaf0"), "", 16, 48)
		btn.name = "SwitchBuddy_" + aid
		var cap_a: Dictionary = a
		btn.pressed.connect(func():
			AudioMgr.sfx_pick()
			GameState.switch_active_buddy(str(cap_a["id"]))
			_app._close_modal()
			AudioMgr.speak_bilingual("Hi! I'm %s!" % str(cap_a["en"]), "哈囉！我是%s！" % str(cap_a["zh"]))
			_app.show_screen("cottage", false)
		)
		flow.add_child(btn)
