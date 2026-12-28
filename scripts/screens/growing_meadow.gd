class_name GrowingMeadow
extends RefCounted

# Feature #4: Living Growing Wool-Felt Meadow Village (Stages 0..8) with Interactive Peek-a-Boo Critters!
# - Every completed round / unlocked prize visibly grows cozy wool-felt decorations on the Village Hub meadow
# - Tapping grown decorations plays a squish-bounce and pops out a peeking needle-felted critter!
# - Strictly positioned in open hillside margins (NEVER overlapping the 6 landmarks or 7 bottom buddies)

const PEEK_CRITTERS := ["ani-frog", "ani-fox", "ani-owl", "ani-panda", "ani-bee", "ani-butterfly"]

# 8 progressive wool-felt meadow milestones
# Positions use normalized viewport coordinates placed cleanly in open meadow side slopes & hill ridges
const MEADOW_PROPS := [
	{"stage": 1, "kind": "flowers",   "pos": Vector2(0.06, 0.58), "critter": "ani-bee"},
	{"stage": 2, "kind": "mushroom",  "pos": Vector2(0.94, 0.58), "critter": "ani-frog"},
	{"stage": 3, "kind": "butterfly", "pos": Vector2(0.11, 0.41), "critter": "ani-butterfly"},
	{"stage": 4, "kind": "pinwheel",  "pos": Vector2(0.06, 0.72), "critter": "ani-fox"},
	{"stage": 5, "kind": "tent",      "pos": Vector2(0.94, 0.72), "critter": "ani-panda"},
	{"stage": 6, "kind": "rainbow",   "pos": Vector2(0.50, 0.47), "critter": "ani-owl"},
	{"stage": 7, "kind": "bunting",   "pos": Vector2(0.50, 0.14), "critter": "ani-butterfly"},
	{"stage": 8, "kind": "star_tree", "pos": Vector2(0.89, 0.41), "critter": "ani-owl"},
]


class MeadowDecorLayer extends Control:
	signal prop_peekaboo(critter_id: String)

	var meadow_stage: int = 0
	var active_props: Array[Control] = []
	var _app: Control
	var _ambient_draw: MeadowAmbientArt

	func configure(app_ref: Control, stage_level: int) -> void:
		_app = app_ref
		meadow_stage = clampi(stage_level, 0, 8)

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		# Non-interactive scenic wool rainbow (Stage 6+) & bunting flags (Stage 7+) painted softly in background
		_ambient_draw = MeadowAmbientArt.new()
		_ambient_draw.meadow_stage = meadow_stage
		_ambient_draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_ambient_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_ambient_draw)

		resized.connect(_rebuild_props)
		call_deferred("_rebuild_props")

	func _rebuild_props() -> void:
		for p in active_props:
			if is_instance_valid(p):
				p.queue_free()
		active_props.clear()

		var vp := size
		if vp.x < 100.0 or vp.y < 100.0:
			vp = get_viewport_rect().size
		if vp.x < 100.0:
			vp = Vector2(1024.0, 768.0)

		var prop_sz := 66.0 if vp.x >= 720.0 else 44.0
		var is_narrow := vp.x < 600.0

		# Stage 0: Show a tiny cute sprouting wool seedling on left slope so kids immediately discover the living meadow!
		if meadow_stage == 0:
			var seed_btn := MeadowPropButton.new()
			seed_btn.name = "MeadowProp_seedling"
			seed_btn.prop_kind = "seedling"
			seed_btn.size = Vector2(prop_sz, prop_sz)
			seed_btn.pivot_offset = seed_btn.size * 0.5
			seed_btn.position = Vector2(8.0, (vp.y * 0.62 if is_narrow else vp.y * 0.56) - prop_sz * 0.5)
			seed_btn.pressed.connect(func():
				AudioMgr.sfx_pick()
				_squish_prop(seed_btn)
				if is_instance_valid(_app):
					var c := seed_btn.global_position + seed_btn.size * 0.5
					_app._stage.burst_stars(c, 10, Color("#a8e3b3"))
					_app._stage.show_floating_badge(c + Vector2(60.0, -34.0), _app._t("meadow_seed_hint"), Color("#e8f8de"), Color("#6bb377"), false)
			)
			add_child(seed_btn)
			active_props.append(seed_btn)
			return

		var narrow_positions := {
			"flowers": Vector2(6.0, vp.y * 0.635),
			"mushroom": Vector2(vp.x - prop_sz - 6.0, vp.y * 0.635),
			"butterfly": Vector2(10.0, 74.0),
			"pinwheel": Vector2(vp.x - prop_sz - 10.0, 74.0),
			"tent": Vector2(6.0, vp.y * 0.545),
			"star_tree": Vector2(vp.x - prop_sz - 6.0, vp.y * 0.545),
		}

		for spec in MEADOW_PROPS:
			var req_stage: int = int(spec["stage"])
			if meadow_stage < req_stage:
				continue
			var kind: String = str(spec["kind"])
			if kind in ["rainbow", "bunting"]:
				# Rendered softly on _ambient_draw so they never crowd landmarks
				continue
			var norm_p: Vector2 = spec["pos"]
			var px: float = norm_p.x * vp.x - prop_sz * 0.5
			var py: float = clampf(norm_p.y * vp.y - prop_sz * 0.5, 88.0, vp.y - prop_sz - 140.0)
			if is_narrow and narrow_positions.has(kind):
				var np: Vector2 = narrow_positions[kind]
				px = np.x
				py = np.y
			else:
				if norm_p.x < 0.25:
					px = clampf(px, 6.0, maxf(6.0, vp.x * 0.14 - prop_sz * 0.5))
				elif norm_p.x > 0.75:
					px = clampf(px, minf(vp.x - prop_sz - 6.0, vp.x * 0.86 - prop_sz * 0.5), vp.x - prop_sz - 6.0)

			var prop := MeadowPropButton.new()
			prop.name = "MeadowProp_" + kind
			prop.prop_kind = kind
			prop.critter_id = str(spec["critter"])
			prop.size = Vector2(prop_sz, prop_sz)
			prop.pivot_offset = prop.size * 0.5
			prop.position = Vector2(px, py)
			var cap_prop: MeadowPropButton = prop
			prop.pressed.connect(func(): _on_prop_tapped(cap_prop))
			add_child(prop)
			active_props.append(prop)

	func _squish_prop(node: Control) -> void:
		if not is_instance_valid(node):
			return
		var tw := node.create_tween()
		tw.tween_property(node, "scale", Vector2(1.24, 0.82), 0.08)
		tw.tween_property(node, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_ELASTIC)

	func _on_prop_tapped(prop: MeadowPropButton) -> void:
		if not is_instance_valid(prop):
			return
		AudioMgr.sfx_pop(2)
		_squish_prop(prop)
		var cid: String = prop.critter_id
		prop_peekaboo.emit(cid)

		if not is_instance_valid(_app):
			return
		var cpos := prop.global_position + prop.size * 0.5
		_app._stage.burst_stars(cpos, 14, Color("#ffe066"))
		_app._stage.burst_hearts(cpos, 6)

		# Pop out an adorable needle-felted Peek-a-Boo critter right above the meadow prop!
		var critter := GameData.get_item(cid)
		var fx_layer: Control = _app._stage.get_fx_layer()
		if is_instance_valid(fx_layer) and not critter.is_empty():
			var peek := CenterContainer.new()
			peek.size = Vector2(72, 72)
			peek.pivot_offset = Vector2(36, 56)
			peek.mouse_filter = Control.MOUSE_FILTER_IGNORE
			peek.add_child(UIFactory.make_item_visual(critter, 62))
			peek.global_position = cpos - Vector2(36.0, 20.0)
			peek.scale = Vector2(0.25, 0.25)
			fx_layer.add_child(peek)

			var ptw := peek.create_tween()
			ptw.tween_property(peek, "global_position:y", cpos.y - 78.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			ptw.parallel().tween_property(peek, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			ptw.tween_property(peek, "rotation_degrees", -10.0, 0.18).set_trans(Tween.TRANS_SINE)
			ptw.tween_property(peek, "rotation_degrees", 10.0, 0.22).set_trans(Tween.TRANS_SINE)
			ptw.tween_property(peek, "rotation_degrees", 0.0, 0.16)
			ptw.tween_interval(0.55)
			ptw.tween_property(peek, "global_position:y", cpos.y - 16.0, 0.24).set_trans(Tween.TRANS_SINE)
			ptw.parallel().tween_property(peek, "modulate:a", 0.0, 0.24)
			ptw.finished.connect(peek.queue_free)

		var en_s := GameData.t("peekaboo_fmt", "en", GameState.zh_script) % str(critter.get("en", ""))
		var zh_s := GameData.t("peekaboo_fmt", "zh", GameState.zh_script) % str(critter.get("zh", ""))
		var badge_txt := en_s if GameState.lang == "en" else (zh_s if GameState.lang == "zh" else (zh_s + " / " + en_s))
		_app._stage.show_floating_badge(Vector2(clampf(cpos.x, 120.0, _app.get_viewport_rect().size.x - 120.0), maxf(86.0, cpos.y - 84.0)), badge_txt, Color("#fff4c4"), UIFactory.COL_ORANGE, false, true)
		AudioMgr.speak_bilingual(en_s, zh_s)


class MeadowAmbientArt extends Control:
	var meadow_stage: int = 0
	var _t: float = 0.0
	var _draw_acc: float = 0.0

	func _process(delta: float) -> void:
		if meadow_stage >= 7:
			_t += delta
			_draw_acc += delta
			if _draw_acc >= 0.05:
				_draw_acc = 0.0
				queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 100.0 or h < 100.0:
			return
		# Stage 6+: Soft pastel stitched wool rainbow arching gently across the middle hill sky
		if meadow_stage >= 6:
			var rc := Vector2(w * 0.5, h * 0.54)
			var base_r := minf(w * 0.42, h * 0.36)
			var bands := [
				Color("#ff9eb5", 0.26), Color("#ffd166", 0.26),
				Color("#9ee8b5", 0.26), Color("#8cd9ff", 0.26),
			]
			for bi in range(bands.size()):
				draw_arc(rc, base_r - float(bi) * 9.0, PI * 1.12, PI * 1.88, 36, bands[bi], 8.0, true)
		# Stage 7+: Festive warm pastel wool bunting flags strung high across the sky!
		if meadow_stage >= 7:
			var y_top := 56.0
			var pts := PackedVector2Array()
			var n_flags := 9
			for i in range(n_flags + 1):
				var f := float(i) / float(n_flags)
				pts.append(Vector2(lerpf(w * 0.14, w * 0.86, f), y_top + sin(f * PI) * 18.0))
			draw_polyline(pts, Color("#c79d6c", 0.65), 2.2, true)
			var fcols := [Color("#ff9eb5", 0.78), Color("#ffe066", 0.80), Color("#8cd9ff", 0.78), Color("#a8e3b3", 0.80)]
			for i in range(n_flags):
				var p0 := pts[i]
				var p1 := pts[i + 1]
				var mid := (p0 + p1) * 0.5
				var sway := sin(_t * 2.5 + float(i)) * 2.0
				var tri := PackedVector2Array([p0.lerp(p1, 0.20), p0.lerp(p1, 0.80), mid + Vector2(sway, 16.0)])
				draw_colored_polygon(tri, fcols[i % fcols.size()])


class MeadowPropButton extends Button:
	var prop_kind: String = "flowers"
	var critter_id: String = "ani-frog"
	var _t: float = 0.0
	var _wool_tex: Texture2D
	var _wool_top_tex: Texture2D

	func _ready() -> void:
		flat = true
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		material = FeltPuppets.get_plush_mat()
		_t = randf() * TAU
		match prop_kind:
			"seedling":
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/leaf.png")
			"flowers":
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/flower.png")
			"mushroom":
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/strawberry.png")
			"butterfly":
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/ani-butterfly.png")
			"pinwheel":
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/swing.png")
			"tent":
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/carousel.png")
			"star_tree":
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/tree.png")
				_wool_top_tex = UIFactory.load_tex("res://assets/felt/items/star-item.png")
			_:
				_wool_tex = UIFactory.load_tex("res://assets/felt/items/flower.png")

	func _process(delta: float) -> void:
		_t += delta
		# GPU-only breeze sway (zero per-frame CanvasItem redraw cost across all 6 meadow props!)
		pivot_offset = Vector2(size.x * 0.5, size.y * 0.84)
		rotation_degrees = sin(_t * 2.1) * (5.0 if prop_kind == "butterfly" else 3.2)

	func _draw_shadow(cx: float, cy: float, rx: float, ry: float) -> void:
		var pts := PackedVector2Array()
		for i in range(16):
			var a := TAU * float(i) / 16.0
			pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
		draw_colored_polygon(pts, Color(0.24, 0.16, 0.10, 0.22))

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var cx := w * 0.5
		_draw_shadow(cx, h * 0.86, w * 0.30, h * 0.10)

		# Use genuine studio needle-felted wool PNGs (drawn statically once -> silky 60 FPS on WebGL!)
		if _wool_tex != null:
			var pad := w * 0.08
			var rect := Rect2(pad, pad * 0.7, w - pad * 2.0, h - pad * 1.8)
			draw_texture_rect(_wool_tex, rect, false)
			if _wool_top_tex != null:
				var s_sz := w * 0.40
				var s_rect := Rect2(cx - s_sz * 0.5, h * 0.02, s_sz, s_sz)
				draw_texture_rect(_wool_top_tex, s_rect, false)
			return

		match prop_kind:
			"mushroom":
				# Puffy stitched wool-felt red-cap mushroom with 3D underside rim
				var stem := UIFactory.ShapeCanvas.round_polygon(PackedVector2Array([
					Vector2(cx - 10, h * 0.84), Vector2(cx - 8, h * 0.48),
					Vector2(cx + 8, h * 0.48), Vector2(cx + 10, h * 0.84),
				]), 4.0, 3)
				draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(stem, Vector2(0, 2.5)), Color("#d9c2a2"))
				draw_colored_polygon(stem, Color("#fff4df"))
				var cap := PackedVector2Array()
				for i in range(19):
					var a := PI + PI * float(i) / 18.0
					cap.append(Vector2(cx + cos(a) * w * 0.39, h * 0.56 + sin(a) * h * 0.37))
				draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(cap, Vector2(0, 3.0)), Color("#bf4a50"))
				draw_colored_polygon(cap, Color("#ef7278"))
				draw_circle(Vector2(cx - 10, h * 0.41), 5.2, Color("#fff7e8"))
				draw_circle(Vector2(cx + 9, h * 0.44), 4.6, Color("#fff7e8"))
				draw_circle(Vector2(cx + 1, h * 0.30), 4.0, Color("#fff7e8"))
				UIFactory.draw_dashed_yarn_loop(self, cap, Color("#fff2dd", 0.72), 5.0, 4.0, 1.6, true)
			"pinwheel":
				# Soft wooden dowel + stitched pastel 4-blade wool pinwheel
				draw_line(Vector2(cx, h * 0.86), Vector2(cx, h * 0.44), Color("#b58555"), 5.0, true)
				draw_line(Vector2(cx - 1, h * 0.85), Vector2(cx - 1, h * 0.45), Color("#deb587"), 2.0, true)
				var pc := Vector2(cx, h * 0.42)
				var bcols := [Color("#ff9eb5"), Color("#ffe066"), Color("#8cd9ff"), Color("#9ee8b5")]
				for i in range(4):
					var a := _t * 2.5 + TAU * float(i) / 4.0
					var tip := pc + Vector2(cos(a), sin(a)) * 21.0
					var side := pc + Vector2(cos(a + 0.78), sin(a + 0.78)) * 14.0
					var blade := PackedVector2Array([pc, tip, side])
					draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(blade, Vector2(0, 2.0)), bcols[i].darkened(0.20))
					draw_colored_polygon(blade, bcols[i])
				draw_circle(pc, 5.8, Color("#c78e4e"))
				draw_circle(pc, 4.5, Color("#fff8e8"))
			_:
				# Cozy striped needle-felted wool camping teepee with yarn stitching!
				var tri := UIFactory.ShapeCanvas.round_polygon(PackedVector2Array([
					Vector2(cx, h * 0.17), Vector2(cx - w * 0.39, h * 0.85), Vector2(cx + w * 0.39, h * 0.85)
				]), 5.0, 3)
				draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(tri, Vector2(0, 3.0)), Color("#c99d56"))
				draw_colored_polygon(tri, Color("#ffe39e"))
				var stripe := PackedVector2Array([Vector2(cx, h * 0.19), Vector2(cx - w * 0.16, h * 0.85), Vector2(cx + w * 0.16, h * 0.85)])
				draw_colored_polygon(stripe, Color("#f797ae"))
				var door := PackedVector2Array([Vector2(cx, h * 0.54), Vector2(cx - 10, h * 0.85), Vector2(cx + 10, h * 0.85)])
				draw_colored_polygon(door, Color("#6e4939"))
				UIFactory.draw_dashed_yarn_loop(self, tri, Color("#fff8ea", 0.78), 5.0, 4.0, 1.6, true)
