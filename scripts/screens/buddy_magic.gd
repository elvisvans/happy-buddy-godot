class_name BuddyMagic
extends RefCounted

# Buddy Love Meter (3-Heart Gauge), 7 Distinct Buddy Signature Tricks & Surprise Friend Cameos!
# - Filling 3 hearts unlocks your buddy's unique handcrafted wool-felt signature spectacle
# - Another wool-felt friend pops in from the edge waving ("小狗來找小貓玩囉!") and can be tapped for giggles!

const MAX_HEARTS := 3

const TRICK_KEYS := {
	"bunny": "trick_bunny",
	"cat": "trick_cat",
	"dog": "trick_dog",
	"dino": "trick_dino",
	"shark": "trick_shark",
	"bear": "trick_bear",
	"pig": "trick_pig",
}


class LoveMeter extends PanelContainer:
	var hearts: int = 0
	var _icons: Array[TextureRect] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff5df"), 20, 2, Color("#f2a8b8"), 4, 10, 5, 3))
		UIFactory.add_stitch_to_panel(self, Color("#fff5df"), 20)

		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 5)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(hb)

		for _i in range(MAX_HEARTS):
			var tr := UIFactory.make_tex_rect("res://assets/felt/ui/heart.png", Vector2(24, 24))
			tr.pivot_offset = Vector2(12, 12)
			tr.modulate = Color(0.88, 0.80, 0.76, 0.36)
			hb.add_child(tr)
			_icons.append(tr)
		_refresh_visuals(-1)

	func set_hearts(n: int, animate_new: bool = true) -> void:
		var clamped := clampi(n, 0, MAX_HEARTS)
		var prev := hearts
		hearts = clamped
		_refresh_visuals((clamped - 1) if (animate_new and clamped > prev) else -1)

	func _refresh_visuals(pop_idx: int) -> void:
		for i in range(_icons.size()):
			var ic := _icons[i]
			if not is_instance_valid(ic):
				continue
			var filled := (i < hearts)
			ic.modulate = Color(1.0, 1.0, 1.0, 1.0) if filled else Color(0.88, 0.80, 0.76, 0.34)
			if i == pop_idx and filled:
				ic.scale = Vector2(0.55, 0.55)
				var tw := ic.create_tween()
				tw.tween_property(ic, "scale", Vector2(1.42, 1.42), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(ic, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)


class WoolYarnBallProp extends Control:
	var ball_color: Color = Color("#ff8eb0"):
		set(v):
			ball_color = v
			if is_instance_valid(_tex_rect):
				_tex_rect.modulate = v.lerp(Color.WHITE, 0.22)
	var _tex_rect: TextureRect

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tex_rect = TextureRect.new()
		_tex_rect.name = "YarnBallPlush"
		_tex_rect.texture = UIFactory.load_tex("res://assets/felt/toys/yarn_ball.png")
		_tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex_rect.modulate = ball_color.lerp(Color.WHITE, 0.22)
		_tex_rect.material = UIFactory.make_plush_item_mat()
		_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_tex_rect)


class HeartWaterRing extends Control:
	var ring_color: Color = Color("#ff9ec4"):
		set(v):
			ring_color = v
			if is_instance_valid(_tex_rect):
				_tex_rect.modulate = Color.WHITE.lerp(v, 0.45)
	var _tex_rect: TextureRect

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tex_rect = TextureRect.new()
		_tex_rect.name = "HeartPuffPlush"
		_tex_rect.texture = UIFactory.load_tex("res://assets/felt/toys/heart_puff.png")
		_tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex_rect.modulate = Color.WHITE.lerp(ring_color, 0.45)
		_tex_rect.material = UIFactory.make_plush_item_mat()
		_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_tex_rect)


class FriendCameo extends Control:
	signal friend_tapped(friend_id: String)

	const CAMEO_SIDES: Array[String] = ["left", "right", "bottom", "top_corner"]

	var friend_id: String = "dog"
	var host_id: String = "cat"
	var banner_text: String = ""
	var entry_side: String = "right"
	var entry_pos: Vector2 = Vector2.ZERO
	var _forced_side: String = ""
	var _pup: FeltPuppets.FeltBuddy
	var _stage: FeltStage
	var _dismissed: bool = false

	func configure(fid: String, hid: String, txt: String, stage_ref: FeltStage, side_override: String = "") -> void:
		friend_id = fid
		host_id = hid
		banner_text = txt
		_stage = stage_ref
		_forced_side = side_override

	func _ready() -> void:
		var vp := get_viewport_rect().size
		if vp.x < 100.0 or vp.y < 100.0:
			vp = Vector2(1024.0, 768.0)
		var p_dim := 168.0 if vp.x >= 680.0 else 128.0
		var box_w := p_dim + 48.0
		var box_h := p_dim + 68.0
		size = Vector2(box_w, box_h)
		pivot_offset = size * 0.5
		z_index = 35
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		entry_side = _forced_side if _forced_side in CAMEO_SIDES else CAMEO_SIDES[randi() % CAMEO_SIDES.size()]

		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 6)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(vb)

		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_theme_stylebox_override("panel", UIFactory.make_box(Color("#fff4d2"), 20, 3, UIFactory.COL_ORANGE, 5, 14, 6, 4))
		UIFactory.add_stitch_to_panel(pill, Color("#fff4d2"), 20)
		var lbl := UIFactory.make_label(banner_text, 15 if vp.x < 680.0 else 18, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(lbl)

		var holder := Control.new()
		holder.custom_minimum_size = Vector2(p_dim, p_dim)
		holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

		_pup = FeltPuppets.FeltBuddy.new()
		_pup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_pup.setup(friend_id, "happy", true, true, "grass")
		_pup.set_dance_mode(true)
		_pup.tapped.connect(func():
			AudioMgr.sfx_star()
			_pup.play_hop()
			if is_instance_valid(_stage):
				var ppos := _pup.global_position + _pup.size * 0.5
				_stage.burst_hearts(ppos, 10)
				_stage.burst_stars(ppos, 14, Color("#ffe066"))
			friend_tapped.emit(friend_id)
		)
		holder.add_child(_pup)

		if entry_side == "top_corner":
			# Buddy peeks from top edge with banner neatly tucked below!
			vb.add_child(holder)
			vb.add_child(pill)
		else:
			vb.add_child(pill)
			vb.add_child(holder)

		# Compute randomized off-screen start & on-screen peek spot for the chosen edge!
		var start_p := Vector2.ZERO
		var end_p := Vector2.ZERO
		var tilt_deg := 0.0
		match entry_side:
			"left":
				var ry := randf_range(vp.y * 0.18, maxf(vp.y * 0.20, vp.y * 0.52 - box_h * 0.35))
				start_p = Vector2(-box_w - 24.0, ry)
				end_p = Vector2(10.0, ry)
				tilt_deg = 8.0
			"right":
				var ry := randf_range(vp.y * 0.18, maxf(vp.y * 0.20, vp.y * 0.52 - box_h * 0.35))
				start_p = Vector2(vp.x + 24.0, ry)
				end_p = Vector2(vp.x - box_w - 10.0, ry)
				tilt_deg = -8.0
			"bottom":
				var on_left := (randf() < 0.5)
				var rx := randf_range(10.0, maxf(14.0, vp.x * 0.16)) if on_left else randf_range(maxf(14.0, vp.x - box_w - vp.x * 0.16), maxf(16.0, vp.x - box_w - 10.0))
				start_p = Vector2(rx, vp.y + 24.0)
				end_p = Vector2(rx, maxf(88.0, vp.y - box_h - 14.0))
				tilt_deg = 6.0 if on_left else -6.0
			_: # "top_corner"
				var on_left := (randf() < 0.5)
				var rx := randf_range(12.0, maxf(16.0, vp.x * 0.16)) if on_left else randf_range(maxf(16.0, vp.x - box_w - vp.x * 0.16), maxf(18.0, vp.x - box_w - 12.0))
				start_p = Vector2(rx, -box_h - 24.0)
				end_p = Vector2(rx, 68.0)
				tilt_deg = -6.0 if on_left else 6.0

		entry_pos = end_p
		position = start_p
		rotation_degrees = tilt_deg * 1.4

		var stay_sec := randf_range(2.4, 3.3)
		var tw := create_tween()
		tw.tween_property(self, "position", end_p, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "rotation_degrees", tilt_deg, 0.36).set_trans(Tween.TRANS_BACK)
		tw.tween_interval(stay_sec)
		tw.tween_property(self, "position", start_p, 0.32).set_trans(Tween.TRANS_SINE)
		tw.finished.connect(queue_free)

	func dismiss() -> void:
		_dismissed = true
		if is_instance_valid(self):
			queue_free()


static func pick_friend_id(current_id: String, last_friend_id: String = "") -> String:
	var others: Array[String] = []
	for a in GameData.ANIMALS:
		var aid: String = str(a["id"])
		if aid != current_id and aid != last_friend_id:
			others.append(aid)
	if others.is_empty():
		for a in GameData.ANIMALS:
			var aid: String = str(a["id"])
			if aid != current_id:
				others.append(aid)
	if others.is_empty():
		return "dog" if current_id != "dog" else "bunny"
	return others[randi() % others.size()]

static func play_signature_trick(app: Control, animal_id: String, buddy: FeltPuppets.FeltBuddy, avoid_rects: Array = []) -> void:
	if not is_instance_valid(app):
		return
	var stage: FeltStage = app._stage
	if not is_instance_valid(stage):
		return
	var fx_layer: Control = stage.get_fx_layer()
	var vp := app.get_viewport_rect().size
	if vp.x < 100.0:
		vp = Vector2(1024.0, 768.0)
	var bpos := (buddy.global_position + buddy.size * 0.5) if is_instance_valid(buddy) else (vp * 0.5)

	AudioMgr.sfx_giggle_chime()
	stage.punch_zoom(0.05)
	stage.burst_sunburst(bpos, Color("#ff9ec4"), 165.0)
	stage.burst_hearts(bpos, 16)
	stage.burst_stars(bpos, 22, Color("#ffe066"))

	var trick_key: String = TRICK_KEYS.get(animal_id, "love_full")
	var trick_txt: String = app._t(trick_key)
	stage.show_floating_badge(Vector2(vp.x * 0.5, 86.0), trick_txt, Color("#ffd9ec"), Color("#e86399"), true, true, avoid_rects)

	if is_instance_valid(buddy):
		buddy.play_combo_hop()

	if not is_instance_valid(fx_layer):
		return

	match animal_id:
		"bunny":
			# 3 spinning wool carrots hopping joyfully in rainbow arcs!
			var carrot := GameData.get_item("carrot")
			for i in range(3):
				var prop := CenterContainer.new()
				prop.size = Vector2(72, 72)
				prop.pivot_offset = Vector2(36, 36)
				prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
				prop.add_child(UIFactory.make_item_visual(carrot, 62))
				var start_p := bpos + Vector2((float(i) - 1.0) * 56.0, 10.0) - Vector2(36, 36)
				prop.global_position = start_p
				fx_layer.add_child(prop)
				var tw := prop.create_tween()
				tw.tween_interval(float(i) * 0.12)
				tw.tween_property(prop, "global_position:y", start_p.y - 120.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(prop, "rotation_degrees", 360.0, 0.68)
				tw.tween_property(prop, "global_position:y", start_p.y + 18.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(prop, "modulate:a", 0.0, 0.34)
				tw.finished.connect(prop.queue_free)
		"cat":
			# Bouncing pink wool yarn ball rolling across stage!
			var yarn := WoolYarnBallProp.new()
			yarn.size = Vector2(68, 68)
			yarn.pivot_offset = Vector2(34, 34)
			var y_base := bpos.y + 42.0
			yarn.global_position = Vector2(maxf(20.0, bpos.x - 160.0), y_base)
			fx_layer.add_child(yarn)
			var ytw := yarn.create_tween()
			ytw.tween_property(yarn, "global_position:x", minf(vp.x - 88.0, bpos.x + 210.0), 1.05).set_trans(Tween.TRANS_SINE)
			ytw.parallel().tween_property(yarn, "rotation_degrees", 540.0, 1.05)
			ytw.tween_property(yarn, "modulate:a", 0.0, 0.22)
			ytw.finished.connect(yarn.queue_free)
		"dog":
			# Spinning golden wool bone toss!
			var bone := GameData.get_item("bone")
			var prop := CenterContainer.new()
			prop.size = Vector2(82, 82)
			prop.pivot_offset = Vector2(41, 41)
			prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
			prop.add_child(UIFactory.make_item_visual(bone, 70))
			prop.global_position = bpos + Vector2(-41.0, -24.0)
			fx_layer.add_child(prop)
			var dtw := prop.create_tween()
			dtw.tween_property(prop, "global_position:y", bpos.y - 165.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			dtw.parallel().tween_property(prop, "rotation_degrees", 540.0, 0.78)
			dtw.tween_property(prop, "global_position:y", bpos.y - 24.0, 0.40).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			dtw.tween_property(prop, "modulate:a", 0.0, 0.24)
			dtw.finished.connect(prop.queue_free)
		"dino":
			# Axolotl blows 5 floating pastel heart water-rings!
			for i in range(5):
				var ring := HeartWaterRing.new()
				ring.ring_color = Color("#ff9ec4") if i % 2 == 0 else Color("#8be2ff")
				ring.size = Vector2(54, 54)
				ring.pivot_offset = Vector2(27, 27)
				var sp := bpos + Vector2(randf_range(-42.0, 42.0), -10.0) - Vector2(27, 27)
				ring.global_position = sp
				ring.scale = Vector2(0.35, 0.35)
				fx_layer.add_child(ring)
				var rtw := ring.create_tween()
				rtw.tween_interval(float(i) * 0.13)
				rtw.tween_property(ring, "global_position", sp + Vector2(randf_range(-34.0, 34.0), -138.0), 0.95).set_trans(Tween.TRANS_SINE)
				rtw.parallel().tween_property(ring, "scale", Vector2(1.35, 1.35), 0.55).set_trans(Tween.TRANS_BACK)
				rtw.parallel().tween_property(ring, "modulate:a", 0.0, 0.95)
				rtw.finished.connect(ring.queue_free)
			stage.burst_bubbles(bpos, 22)
		"shark":
			# Baby Shark joyful aqua wave splash bubbles!
			stage.burst_bubbles(bpos + Vector2(-42.0, 10.0), 18)
			stage.burst_bubbles(bpos + Vector2(42.0, 10.0), 18)
			stage.burst_shockwave(bpos, Color("#6fd2ff"), 185.0, 5.5)
		"bear":
			# Warm golden honey star orbit burst!
			stage.burst_shockwave(bpos, Color("#ffcf56"), 175.0, 5.5)
			stage.burst_hearts(bpos + Vector2(0, -18.0), 20)
			stage.burst_stars(bpos, 26, Color("#ffd15c"))
		_:
			# Piggy rainbow pastel bubbles & giggle confetti!
			stage.burst_bubbles(bpos, 26)
			stage.burst_confetti(vp.x)

static func spawn_friend_cameo(app: Control, host_layer: Control, last_friend_id: String = "", side_override: String = "") -> FriendCameo:
	if not is_instance_valid(app) or not is_instance_valid(host_layer):
		return null
	var host_id: String = GameState.animal_id
	var fid := pick_friend_id(host_id, last_friend_id)
	var f_ani := GameData.get_animal(fid)
	var h_ani := GameData.get_animal(host_id)
	var en_s := GameData.t("cameo_fmt", "en", GameState.zh_script) % [f_ani["en"], h_ani["en"]]
	var zh_s := GameData.t("cameo_fmt", "zh", GameState.zh_script) % [f_ani["zh"], h_ani["zh"]]
	var txt: String = en_s if GameState.lang == "en" else (zh_s if GameState.lang == "zh" else (zh_s + "\n" + en_s))

	var cameo := FriendCameo.new()
	cameo.configure(fid, host_id, txt, app._stage, side_override)
	host_layer.add_child(cameo)
	return cameo
