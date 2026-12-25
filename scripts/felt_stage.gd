class_name FeltStage
extends Control

# Living Wool-Felt 2D Diorama World + Interactive Sky/Clouds + Global Finger-Tap Ripples
# + Parabolic Item-Fly-to-Buddy Animations + Shockwaves + Sunbursts + Comic Sticker Pop-Ups!

var _bg_cur: TextureRect
var _bg_next: TextureRect
var _room_deco: Control
var _sunbeam: ColorRect
var _sky_toys: Control
var _ambient_motes: AmbientMotes
var _fx_layer: Control
var _tap_fx: TapRippleLayer
var _wipe_rect: ColorRect
var _wipe_mat: ShaderMaterial
var _sunbeam_mat: ShaderMaterial

var _cur_scene_key: String = ""
var _bg_time: float = 0.0
var _night_tint_val: float = 0.0
var _cam_zoom: float = 1.0
var _cam_pivot := Vector2(0.5, 0.5)
var _parallax_target := Vector2.ZERO
var _parallax_cur := Vector2.ZERO
var _shake_offset := Vector2.ZERO

const SCENE_TEXTURES := {
	"meadow": "res://assets/felt/scenes/meadow.jpg",
	"playroom": "res://assets/felt/scenes/playroom.jpg",
	"room_home": "res://assets/felt/scenes/room_home.jpg",
	"room_kitchen": "res://assets/felt/scenes/room_kitchen.jpg",
	"room_playground": "res://assets/felt/scenes/room_playground.jpg",
	"room_zoo": "res://assets/felt/scenes/room_zoo.jpg",
	# Styled wool-felt variations for the other 5 Find rooms (zero flat SVGs!)
	"room_closet": "res://assets/felt/scenes/room_home.jpg",
	"room_street": "res://assets/felt/scenes/room_playground.jpg",
	"room_picnic": "res://assets/felt/scenes/meadow.jpg",
	"room_weather": "res://assets/felt/scenes/room_playground.jpg",
	"room_classroom": "res://assets/felt/scenes/room_kitchen.jpg",
}

const SCENE_TINTS := {
	"room_closet": Color("#f3e6ff"),
	"room_street": Color("#f5f7ff"),
	"room_picnic": Color("#fff4e8"),
	"room_weather": Color("#e4f6ff"),
	"room_classroom": Color("#fff8e3"),
}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_bg_cur = _make_bg_rect()
	add_child(_bg_cur)
	_bg_next = _make_bg_rect()
	_bg_next.modulate.a = 0.0
	add_child(_bg_next)

	_room_deco = RoomFeltProps.new()
	_room_deco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_room_deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_room_deco)

	# Interactive clickable Sun & Clouds on the Meadow title/pick screens
	_sky_toys = Control.new()
	_sky_toys.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky_toys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sky_toys)
	_build_interactive_sky_toys()

	# Warm diagonal sunbeam & sleepy twilight shader
	_sunbeam = ColorRect.new()
	_sunbeam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sunbeam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s_sh := load("res://shaders/sunbeam_atmosphere.gdshader") as Shader
	if s_sh:
		_sunbeam_mat = ShaderMaterial.new()
		_sunbeam_mat.shader = s_sh
		_sunbeam.material = _sunbeam_mat
	add_child(_sunbeam)

	_ambient_motes = AmbientMotes.new()
	_ambient_motes.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ambient_motes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ambient_motes)

func create_overlay_layers(parent: Control) -> void:
	# Top-most FX layer (flying items, floating comic stickers, shockwaves, sunbursts, confetti, tap ripples, felt wipe curtain)
	_fx_layer = Control.new()
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_fx_layer)

	_tap_fx = TapRippleLayer.new()
	_tap_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tap_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_tap_fx)

	_wipe_rect = ColorRect.new()
	_wipe_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wipe_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w_sh := load("res://shaders/felt_wipe.gdshader") as Shader
	if w_sh:
		_wipe_mat = ShaderMaterial.new()
		_wipe_mat.shader = w_sh
		_wipe_mat.set_shader_parameter("progress", 0.0)
		_wipe_rect.material = _wipe_mat
	parent.add_child(_wipe_rect)

func _make_bg_rect() -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _build_interactive_sky_toys() -> void:
	# Tappable glowing felt Sun (top-right area of meadow sky)
	var sun_btn := Button.new()
	sun_btn.flat = true
	sun_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sun_btn.offset_left = -280
	sun_btn.offset_top = 34
	sun_btn.offset_right = -140
	sun_btn.offset_bottom = 170
	sun_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	sun_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	sun_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	sun_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	sun_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	sun_btn.pressed.connect(func():
		AudioMgr.sfx_star()
		if is_instance_valid(_tap_fx):
			var c := sun_btn.global_position + sun_btn.size * 0.5
			_tap_fx.burst_sunburst(c, Color("#ffe066"), 110.0)
			_tap_fx.burst_stars(c, 16, Color("#ffd84d"))
	)
	_sky_toys.add_child(sun_btn)

	# Tappable puffy Cloud (top-left area of meadow sky)
	var cloud_btn := Button.new()
	cloud_btn.flat = true
	cloud_btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	cloud_btn.offset_left = 100
	cloud_btn.offset_top = 42
	cloud_btn.offset_right = 330
	cloud_btn.offset_bottom = 185
	cloud_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	cloud_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	cloud_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	cloud_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	cloud_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	cloud_btn.pressed.connect(func():
		AudioMgr.sfx_pick()
		if is_instance_valid(_tap_fx):
			var c := cloud_btn.global_position + cloud_btn.size * 0.5
			_tap_fx.burst_dust_puff(c, Color("#fffaf0"), 12)
			_tap_fx.burst_stars(c, 12, Color("#9ad8ff"))
	)
	_sky_toys.add_child(cloud_btn)

func set_scene(scene_key: String, instant: bool = false) -> void:
	if scene_key == _cur_scene_key and _bg_cur.texture != null:
		return
	_cur_scene_key = scene_key
	var path: String = SCENE_TEXTURES.get(scene_key, SCENE_TEXTURES["meadow"])
	var tint: Color = SCENE_TINTS.get(scene_key, Color.WHITE)
	var tex := UIFactory.load_tex(path)

	_sky_toys.visible = (scene_key == "meadow")
	if _room_deco is RoomFeltProps:
		_room_deco.room_key = scene_key
		_room_deco.queue_redraw()

	if instant or _bg_cur.texture == null:
		_bg_cur.texture = tex
		_bg_cur.modulate = tint
		_bg_next.modulate.a = 0.0
	else:
		_bg_next.texture = tex
		_bg_next.modulate = Color(tint.r, tint.g, tint.b, 0.0)
		var tw := create_tween()
		tw.tween_property(_bg_next, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE)
		tw.finished.connect(func():
			_bg_cur.texture = tex
			_bg_cur.modulate = tint
			_bg_next.modulate.a = 0.0
		)

func set_night_mood(is_sleepy: bool) -> void:
	if _sunbeam_mat == null:
		return
	var target: float = 0.85 if is_sleepy else 0.0
	if is_equal_approx(_night_tint_val, target):
		_sunbeam_mat.set_shader_parameter("night_tint", target)
		return
	var tw := create_tween()
	tw.tween_method(func(v: float):
		_night_tint_val = v
		_sunbeam_mat.set_shader_parameter("night_tint", v)
	, _night_tint_val, target, 0.45)

func play_wipe_transition(mid_callback: Callable) -> void:
	if _wipe_mat == null:
		mid_callback.call()
		return
	var tw := create_tween()
	tw.tween_method(func(v: float): _wipe_mat.set_shader_parameter("progress", v), 0.0, 1.0, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(mid_callback)
	tw.tween_method(func(v: float): _wipe_mat.set_shader_parameter("progress", v), 1.0, 0.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	if not is_instance_valid(_tap_fx):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tap_fx.add_ripple(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_tap_fx.add_ripple(event.position)

func set_parallax(norm_offset: Vector2) -> void:
	_parallax_target = norm_offset.clamp(Vector2(-1, -1), Vector2(1, 1)) * 18.0

func punch_zoom(strength: float = 0.055) -> void:
	var tw := create_tween()
	tw.tween_property(self, "_cam_zoom", 1.0 + strength, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_cam_zoom", 1.0, 0.32).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func micro_shake(strength: float = 7.0) -> void:
	var tw := create_tween()
	tw.tween_property(self, "_shake_offset", Vector2(-strength, strength * 0.35), 0.045)
	tw.tween_property(self, "_shake_offset", Vector2(strength * 0.85, -strength * 0.25), 0.05)
	tw.tween_property(self, "_shake_offset", Vector2(-strength * 0.45, 0.0), 0.05)
	tw.tween_property(self, "_shake_offset", Vector2.ZERO, 0.06)

func zoom_transition_at(global_pt: Vector2, mid_callback: Callable) -> void:
	var vp := get_viewport_rect().size
	_cam_pivot = Vector2(clampf(global_pt.x / maxf(1.0, vp.x), 0.15, 0.85), clampf(global_pt.y / maxf(1.0, vp.y), 0.15, 0.85))
	var tw := create_tween()
	tw.tween_property(self, "_cam_zoom", 1.26, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if _wipe_mat != null:
		tw.parallel().tween_method(func(v: float): _wipe_mat.set_shader_parameter("progress", v), 0.0, 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		_cam_zoom = 1.12
		_cam_pivot = Vector2(0.5, 0.5)
		mid_callback.call()
	)
	tw.tween_property(self, "_cam_zoom", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _wipe_mat != null:
		tw.parallel().tween_method(func(v: float): _wipe_mat.set_shader_parameter("progress", v), 1.0, 0.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func burst_reaction(origin: Vector2, reaction: String, combo: int = 1) -> void:
	if not is_instance_valid(_tap_fx):
		return
	punch_zoom(0.05 + minf(0.03, float(combo - 1) * 0.008))
	_tap_fx.burst_sunburst(origin, Color("#ffe166") if combo < 3 else Color("#ff9eb5"), 155.0 + minf(40.0, float(combo) * 8.0))
	_tap_fx.burst_shockwave(origin, Color("#ffd84d"), 150.0, 6.0)
	if combo >= 2:
		_tap_fx.burst_shockwave(origin, Color("#ff8cb0"), 195.0, 4.5)
	match reaction:
		"eat":
			_tap_fx.burst_crumbs(origin, 14)
			_tap_fx.burst_hearts(origin, 12)
			_tap_fx.burst_stars(origin, 16, Color("#ffb84d"))
		"drink":
			_tap_fx.burst_bubbles(origin, 22)
			_tap_fx.burst_stars(origin, 12, Color("#8ce0ff"))
		"wash":
			_tap_fx.burst_bubbles(origin, 30)
			_tap_fx.burst_stars(origin, 14, Color("#a8eeff"))
		"hug":
			_tap_fx.burst_hearts(origin, 22)
			_tap_fx.burst_stars(origin, 12, Color("#ff94b2"))
		"sleep":
			_tap_fx.burst_stars(origin, 20, Color("#b9a8ff"))
		_:
			_tap_fx.burst_stars(origin, 24 + mini(14, combo * 3), Color("#ffe066"))
			_tap_fx.burst_hearts(origin, 8)

func burst_shockwave(origin: Vector2, col: Color = Color("#ffd84d"), max_r: float = 120.0, thick: float = 5.0) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_shockwave(origin, col, max_r, thick)

func burst_sunburst(origin: Vector2, col: Color = Color("#ffe066"), max_r: float = 140.0) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_sunburst(origin, col, max_r)

func burst_dust_puff(origin: Vector2, col: Color = Color("#ffdfd3"), count: int = 10) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_dust_puff(origin, col, count)

func emit_drag_sparkle(pos: Vector2, col: Color = Color("#ffe066")) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.emit_sparkle_dot(pos, col)

func emit_music_note(origin: Vector2) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.emit_note(origin)

func get_fx_layer() -> Control:
	return _fx_layer

func burst_confetti(width_px: float) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_confetti(width_px, 75)

func burst_stars(origin: Vector2, count: int = 18, col: Color = Color("#ffe066")) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_stars(origin, count, col)

# Elastic Hand-Stitched Comic Sticker Pop-Up (e.g. "好棒！★", "3 連勝！", "哎呀~ ?")
func show_floating_badge(origin: Vector2, text_str: String, fill_col: Color = Color("#ffe26a"), rim_col: Color = Color("#e08b28"), is_big: bool = true) -> void:
	if not is_instance_valid(_fx_layer):
		return
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_stylebox_override("panel", UIFactory.make_box(fill_col, 24, 3, rim_col, 5, 18 if is_big else 14, 8 if is_big else 6, 4))
	var lbl := UIFactory.make_label(text_str, 26 if is_big else 20, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, false)
	badge.add_child(lbl)
	_fx_layer.add_child(badge)

	# Measure & center cleanly over origin
	var approx_w := clampf(float(text_str.length()) * (22.0 if is_big else 17.0) + 46.0, 120.0, 320.0)
	var approx_h := 56.0 if is_big else 44.0
	badge.size = Vector2(approx_w, approx_h)
	badge.pivot_offset = Vector2(approx_w * 0.5, approx_h * 0.5)
	var vp := get_viewport_rect().size
	var px := clampf(origin.x - approx_w * 0.5, 18.0, vp.x - approx_w - 18.0)
	var py := clampf(origin.y - approx_h * 0.5, 58.0, vp.y - approx_h - 24.0)
	badge.global_position = Vector2(px, py)
	badge.scale = Vector2(0.25, 0.25)
	badge.rotation_degrees = randf_range(-9.0, 9.0)

	var tw := create_tween()
	tw.tween_property(badge, "scale", Vector2(1.16, 1.16), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(badge, "global_position:y", py - 34.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(badge, "scale", Vector2.ONE, 0.12)
	tw.tween_interval(0.62 if is_big else 0.58)
	tw.tween_property(badge, "global_position:y", py - 76.0, 0.34).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(badge, "modulate:a", 0.0, 0.34)
	tw.parallel().tween_property(badge, "scale", Vector2(0.85, 0.85), 0.34)
	tw.finished.connect(func():
		if is_instance_valid(badge):
			badge.queue_free()
	)

# Parabolic Item-Fly-to-Buddy animation with Sparkle Yarn Trail!
func fly_item_to_target(item: Dictionary, start_pos: Vector2, end_pos: Vector2, on_arrive: Callable) -> void:
	if not is_instance_valid(_fx_layer):
		on_arrive.call()
		return
	var flyer := CenterContainer.new()
	flyer.custom_minimum_size = Vector2(124, 124)
	flyer.size = Vector2(124, 124)
	flyer.pivot_offset = Vector2(62, 62)
	flyer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flyer.add_child(UIFactory.make_item_visual(item, 112))
	flyer.global_position = start_pos - Vector2(62, 62)
	_fx_layer.add_child(flyer)

	var mid := (start_pos + end_pos) * 0.5 + Vector2(0, -155.0)
	var trail_tick := [0.0]
	var tw := create_tween()
	tw.tween_method(func(t: float):
		if not is_instance_valid(flyer):
			return
		var a := start_pos.lerp(mid, t)
		var b := mid.lerp(end_pos, t)
		var cur_c := a.lerp(b, t)
		flyer.global_position = cur_c - Vector2(62, 62)
		var sc := 1.0 + sin(t * PI) * 0.40 - t * 0.24
		flyer.scale = Vector2(sc, sc)
		flyer.rotation_degrees = sin(t * PI * 2.5) * 18.0
		if t - trail_tick[0] >= 0.065:
			trail_tick[0] = t
			if is_instance_valid(_tap_fx):
				_tap_fx.emit_sparkle_dot(cur_c, Color("#ffe066"))
	, 0.0, 1.0, 0.44).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.finished.connect(func():
		if is_instance_valid(flyer):
			flyer.queue_free()
		on_arrive.call()
	)

func fly_star_to_hud(start_pos: Vector2, end_pos: Vector2, on_land: Callable = Callable()) -> void:
	if not is_instance_valid(_fx_layer):
		if on_land.is_valid():
			on_land.call()
		return
	var st := UIFactory.make_tex_rect("res://assets/ui/star.svg", Vector2(50, 50))
	st.size = Vector2(50, 50)
	st.pivot_offset = Vector2(25, 25)
	st.global_position = start_pos - Vector2(25, 25)
	_fx_layer.add_child(st)
	var mid := (start_pos + end_pos) * 0.5 + Vector2(0, -70.0)
	var trail_tick := [0.0]
	var tw := create_tween()
	tw.tween_method(func(t: float):
		if not is_instance_valid(st):
			return
		var a := start_pos.lerp(mid, t)
		var b := mid.lerp(end_pos, t)
		var cur := a.lerp(b, t)
		st.global_position = cur - Vector2(25, 25)
		st.rotation_degrees = t * 420.0
		var sc := lerpf(1.15, 0.62, t)
		st.scale = Vector2(sc, sc)
		if t - trail_tick[0] >= 0.08:
			trail_tick[0] = t
			if is_instance_valid(_tap_fx):
				_tap_fx.emit_sparkle_dot(cur, Color("#ffd84d"))
	, 0.0, 1.0, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.finished.connect(func():
		if is_instance_valid(st):
			st.queue_free()
		if is_instance_valid(_tap_fx):
			_tap_fx.burst_shockwave(end_pos, Color("#ffd84d"), 48.0, 3.5)
			_tap_fx.burst_stars(end_pos, 12, Color("#ffd84d"))
		if on_land.is_valid():
			on_land.call()
	)

func _process(delta: float) -> void:
	_bg_time += delta
	_parallax_cur = _parallax_cur.lerp(_parallax_target, clampf(delta * 5.0, 0.0, 1.0))
	var z: float = (1.035 + sin(_bg_time * 0.36) * 0.010) * _cam_zoom
	_bg_cur.pivot_offset = Vector2(_bg_cur.size.x * _cam_pivot.x, _bg_cur.size.y * _cam_pivot.y)
	_bg_cur.scale = Vector2(z, z)
	_bg_cur.position = -_parallax_cur + _shake_offset
	_room_deco.position = -_parallax_cur * 1.15 + _shake_offset


# Handcrafted stitched wool-felt extra room details for Closet, Street, Picnic, Weather & Classroom!
class RoomFeltProps extends Control:
	var room_key: String = ""

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if room_key == "room_street":
			var road := Rect2(0, h * 0.62, w, h * 0.24)
			draw_rect(road, Color("#8b94a3"), true)
			draw_line(Vector2(0, h * 0.625), Vector2(w, h * 0.625), Color("#f6efe4"), 4.0)
			draw_line(Vector2(0, h * 0.855), Vector2(w, h * 0.855), Color("#f6efe4"), 4.0)
			for i in range(0, 12):
				var rx := float(i) * (w / 10.0) + 18.0
				draw_rect(Rect2(rx, h * 0.725, w * 0.055, 10.0), Color("#fff5cf"), true)
		elif room_key == "room_picnic":
			var q := Rect2(w * 0.14, h * 0.56, w * 0.72, h * 0.32)
			draw_rect(q, Color("#fff5e6"), true)
			var cols := 8
			var rows := 4
			var cw := q.size.x / float(cols)
			var ch := q.size.y / float(rows)
			for r in range(rows):
				for c in range(cols):
					if (r + c) % 2 == 0:
						draw_rect(Rect2(q.position.x + c * cw, q.position.y + r * ch, cw, ch), Color(0.95, 0.56, 0.58, 0.55), true)
			draw_rect(q, Color("#e87a7a"), false, 5.0)
		elif room_key == "room_weather":
			var center := Vector2(w * 0.5, h * 0.68)
			var r_cols := [Color("#ff8a8a"), Color("#ffbe76"), Color("#ffe57f"), Color("#8de29b"), Color("#7ec8f8"), Color("#c39ef8")]
			for i in range(r_cols.size()):
				var rad := minf(w, h) * (0.46 - float(i) * 0.032)
				draw_arc(center, rad, PI, TAU, 48, Color(r_cols[i].r, r_cols[i].g, r_cols[i].b, 0.72), 18.0, true)
		elif room_key == "room_classroom":
			var cb := Rect2(w * 0.22, h * 0.14, w * 0.56, h * 0.34)
			draw_rect(Rect2(cb.position - Vector2(10, 10), cb.size + Vector2(20, 20)), Color("#c48b58"), true)
			draw_rect(cb, Color("#3f6f58"), true)
			draw_rect(Rect2(cb.position + Vector2(8, 8), cb.size - Vector2(16, 16)), Color(0.95, 0.94, 0.85, 0.45), false, 2.5)
		elif room_key == "room_closet":
			draw_rect(Rect2(w * 0.14, h * 0.24, w * 0.72, 12.0), Color("#b57e52"), true)
			draw_circle(Vector2(w * 0.14, h * 0.24 + 6.0), 11.0, Color("#9a653d"))
			draw_circle(Vector2(w * 0.86, h * 0.24 + 6.0), 11.0, Color("#9a653d"))


class AmbientMotes extends Control:
	var _motes: Array = []

	func _ready() -> void:
		for _i in range(22):
			_motes.append({
				"x": randf(),
				"y": randf(),
				"r": randf_range(2.2, 5.2),
				"spd": randf_range(0.012, 0.032),
				"ph": randf() * TAU,
			})

	func _process(delta: float) -> void:
		for m in _motes:
			m["y"] -= m["spd"] * delta
			m["ph"] += delta * 1.4
			if m["y"] < -0.04:
				m["y"] = 1.04
				m["x"] = randf()
		queue_redraw()

	func _draw() -> void:
		for m in _motes:
			var px: float = (float(m["x"]) + sin(float(m["ph"])) * 0.018) * size.x
			var py: float = float(m["y"]) * size.y
			var al: float = 0.22 + 0.18 * sin(float(m["ph"]) * 1.5)
			draw_circle(Vector2(px, py), float(m["r"]), Color(1.0, 0.97, 0.84, al))


class TapRippleLayer extends Control:
	var _ripples: Array = []
	var _sunbursts: Array = []
	var _particles: Array = []

	func add_ripple(pos: Vector2) -> void:
		var cols := [Color("#ffd859"), Color("#ff9bb8"), Color("#8ad4ff"), Color("#9ee5a8"), Color("#d6b5ff")]
		var c: Color = cols[randi() % cols.size()]
		_ripples.append({"pos": pos, "life": 0.42, "max_life": 0.42, "col": c, "max_r": 62.0, "thick": 4.2, "dashed": true})
		for _i in range(6):
			var a := randf() * TAU
			var spd := randf_range(55.0, 145.0)
			_particles.append({
				"kind": "star", "pos": pos, "vel": Vector2(cos(a), sin(a)) * spd,
				"life": randf_range(0.32, 0.52), "max_life": 0.52, "sz": randf_range(5.0, 9.0), "col": c
			})

	func burst_shockwave(pos: Vector2, col: Color, max_r: float = 120.0, thick: float = 5.5) -> void:
		_ripples.append({"pos": pos, "life": 0.52, "max_life": 0.52, "col": col, "max_r": max_r, "thick": thick, "dashed": true})
		_ripples.append({"pos": pos, "life": 0.36, "max_life": 0.36, "col": Color("#fff8e0"), "max_r": max_r * 0.72, "thick": thick * 0.7, "dashed": false})

	func burst_sunburst(pos: Vector2, col: Color, max_r: float = 145.0) -> void:
		_sunbursts.append({"pos": pos, "life": 0.95, "max_life": 0.95, "col": col, "max_r": max_r, "rot": randf() * TAU})

	func emit_sparkle_dot(pos: Vector2, col: Color) -> void:
		var cols := [col, Color("#fff3b0"), Color("#ff9eb5"), Color("#8ce0ff")]
		_particles.append({
			"kind": "star", "pos": pos + Vector2(randf_range(-10, 10), randf_range(-10, 10)),
			"vel": Vector2(randf_range(-38, 38), randf_range(-52, 16)),
			"life": randf_range(0.30, 0.50), "max_life": 0.50, "sz": randf_range(5.5, 10.5), "col": cols[randi() % cols.size()]
		})

	func burst_dust_puff(origin: Vector2, col: Color, count: int = 10) -> void:
		for _i in range(count):
			var a := randf() * TAU
			var spd := randf_range(45.0, 130.0)
			_particles.append({
				"kind": "puff", "pos": origin + Vector2(randf_range(-16, 16), randf_range(-12, 12)),
				"vel": Vector2(cos(a), sin(a)) * spd - Vector2(0, 24.0),
				"life": randf_range(0.45, 0.75), "max_life": 0.75, "sz": randf_range(10.0, 20.0), "col": col
			})

	func burst_crumbs(origin: Vector2, count: int = 14) -> void:
		var cols := [Color("#e09f5a"), Color("#ffd27d"), Color("#c97e42"), Color("#fff0cc")]
		for _i in range(count):
			var a := randf_range(-PI * 0.9, -PI * 0.1)
			var spd := randf_range(85.0, 210.0)
			_particles.append({
				"kind": "crumb", "pos": origin + Vector2(randf_range(-18, 18), randf_range(-6, 10)),
				"vel": Vector2(cos(a), sin(a)) * spd,
				"life": randf_range(0.45, 0.75), "max_life": 0.75, "sz": randf_range(4.5, 8.5), "col": cols[randi() % cols.size()]
			})

	func burst_stars(origin: Vector2, count: int, main_col: Color) -> void:
		var cols := [main_col, Color("#ffe066"), Color("#ff94b2"), Color("#8ce0ff"), Color("#a4eb9e")]
		for _i in range(count):
			var a := randf() * TAU
			var spd := randf_range(95.0, 285.0)
			_particles.append({
				"kind": "star", "pos": origin, "vel": Vector2(cos(a), sin(a)) * spd - Vector2(0, 85.0),
				"life": randf_range(0.55, 0.98), "max_life": 0.98, "sz": randf_range(8.5, 16.0), "col": cols[randi() % cols.size()]
			})

	func burst_hearts(origin: Vector2, count: int) -> void:
		var cols := [Color("#ff7b9c"), Color("#ffa5be"), Color("#ff5c8a"), Color("#ffd0dc")]
		for _i in range(count):
			var a := randf_range(-PI * 0.9, -PI * 0.1)
			var spd := randf_range(70.0, 205.0)
			_particles.append({
				"kind": "heart", "pos": origin + Vector2(randf_range(-24, 24), randf_range(-12, 12)),
				"vel": Vector2(cos(a), sin(a)) * spd,
				"life": randf_range(0.75, 1.30), "max_life": 1.30, "sz": randf_range(9.5, 16.0), "col": cols[randi() % cols.size()]
			})

	func burst_bubbles(origin: Vector2, count: int) -> void:
		for _i in range(count):
			var a := randf_range(-PI * 0.95, -PI * 0.05)
			var spd := randf_range(65.0, 195.0)
			_particles.append({
				"kind": "bubble", "pos": origin + Vector2(randf_range(-28, 28), randf_range(-16, 16)),
				"vel": Vector2(cos(a), sin(a)) * spd,
				"life": randf_range(0.75, 1.35), "max_life": 1.35, "sz": randf_range(7.5, 17.0), "col": Color("#85d4ff")
			})

	func emit_note(origin: Vector2) -> void:
		var cols := [Color("#ff7b9c"), Color("#ffd04d"), Color("#6ad0f5"), Color("#86e095"), Color("#c39ef8")]
		_particles.append({
			"kind": "note",
			"pos": origin + Vector2(randf_range(-16, 16), 0),
			"vel": Vector2(randf_range(-42.0, 42.0), randf_range(-115.0, -70.0)),
			"life": 1.45, "max_life": 1.45, "sz": randf_range(10.0, 15.0),
			"col": cols[randi() % cols.size()]
		})

	func burst_confetti(width_px: float, count: int) -> void:
		var cols := [Color("#ff6b8b"), Color("#ffd93d"), Color("#6bcb77"), Color("#56abff"), Color("#c77dff"), Color("#ff9f43")]
		for _i in range(count):
			_particles.append({
				"kind": "confetti",
				"pos": Vector2(randf_range(20.0, maxf(100.0, width_px - 20.0)), randf_range(-160.0, -10.0)),
				"vel": Vector2(randf_range(-65.0, 65.0), randf_range(125.0, 265.0)),
				"life": randf_range(2.3, 3.8), "max_life": 3.8, "sz": randf_range(9.0, 16.0), "col": cols[randi() % cols.size()]
			})

	func _process(delta: float) -> void:
		if _ripples.is_empty() and _sunbursts.is_empty() and _particles.is_empty():
			return
		var kr: Array = []
		for r in _ripples:
			r["life"] -= delta
			if r["life"] > 0.0:
				kr.append(r)
		_ripples = kr

		var ks: Array = []
		for sb in _sunbursts:
			sb["life"] -= delta
			sb["rot"] += delta * 1.15
			if sb["life"] > 0.0:
				ks.append(sb)
		_sunbursts = ks

		var kp: Array = []
		for p in _particles:
			p["life"] -= delta
			if p["life"] > 0.0:
				p["pos"] += p["vel"] * delta
				var k: String = p["kind"]
				if k == "puff":
					p["vel"] *= (1.0 - minf(0.9, delta * 3.8))
				else:
					var grav := 115.0 if k == "confetti" else (460.0 if k == "crumb" else (-28.0 if k in ["heart", "bubble", "note"] else 340.0))
					p["vel"].y += grav * delta
				kp.append(p)
		_particles = kp
		queue_redraw()

	func _draw() -> void:
		# 1. Rotating Golden Sunburst Rays behind celebrations!
		for sb in _sunbursts:
			var t: float = 1.0 - (float(sb["life"]) / float(sb["max_life"]))
			var env := sin(t * PI)
			var rad: float = float(sb["max_r"]) * (0.45 + 0.65 * sin(minf(1.0, t * 1.8) * PI * 0.5))
			var col: Color = sb["col"]
			var c_pos: Vector2 = sb["pos"]
			var base_rot: float = float(sb["rot"])
			var rays := 12
			for i in range(rays):
				var a0 := base_rot + TAU * float(i) / float(rays)
				var a1 := a0 + TAU / float(rays * 2.6)
				var pts := PackedVector2Array([
					c_pos + Vector2(cos(a0), sin(a0)) * (rad * 0.36),
					c_pos + Vector2(cos(a0 - 0.06), sin(a0 - 0.06)) * rad,
					c_pos + Vector2(cos(a1 + 0.06), sin(a1 + 0.06)) * rad,
					c_pos + Vector2(cos(a1), sin(a1)) * (rad * 0.36),
				])
				draw_colored_polygon(pts, Color(col.r, col.g, col.b, env * 0.26))

		# 2. Expanding Stitched Felt Ripples & Shockwave Rings
		for r in _ripples:
			var t: float = 1.0 - (float(r["life"]) / float(r["max_life"]))
			var eased := 1.0 - pow(1.0 - t, 2.2)
			var rad: float = 10.0 + eased * float(r.get("max_r", 62.0))
			var col: Color = r["col"]
			var thick: float = float(r.get("thick", 4.0)) * (1.0 - t * 0.5)
			col.a = (1.0 - t) * 0.85
			if r.get("dashed", true):
				var segs := 14
				for i in range(segs):
					var a0 := TAU * float(i) / float(segs)
					var a1 := a0 + TAU / float(segs) * 0.55
					draw_arc(r["pos"], rad, a0, a1, 5, col, thick, true)
			else:
				draw_arc(r["pos"], rad, 0.0, TAU, 36, col, thick, true)

		# 3. Expressive Toy-Box Particles (stars, hearts, bubbles, notes, crumbs, wool puffs, confetti)
		for p in _particles:
			var t: float = 1.0 - (float(p["life"]) / float(p["max_life"]))
			var al := clampf(1.0 - t * 0.9, 0.0, 1.0)
			var col: Color = p["col"]
			col.a = al
			var sz: float = float(p["sz"]) * (1.0 - t * 0.30)
			var pos: Vector2 = p["pos"]
			var kind: String = p["kind"]
			if kind == "confetti":
				draw_rect(Rect2(pos - Vector2(sz * 0.5, sz * 0.3), Vector2(sz, sz * 0.62)), col, true)
			elif kind == "puff":
				var ps := float(p["sz"]) * (0.7 + t * 0.65)
				draw_circle(pos, ps, Color(col.r, col.g, col.b, al * 0.88))
				draw_circle(pos + Vector2(-ps * 0.45, ps * 0.15), ps * 0.65, Color(1, 1, 1, al * 0.55))
			elif kind == "crumb":
				draw_circle(pos, sz * 0.72, col)
			elif kind == "heart":
				var pts := PackedVector2Array()
				for i in range(20):
					var a := TAU * float(i) / 20.0
					var hx := 16.0 * pow(sin(a), 3.0)
					var hy := -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
					pts.append(pos + Vector2(hx, hy) * (sz / 16.0))
				draw_colored_polygon(pts, col)
			elif kind == "bubble":
				draw_circle(pos, sz, Color(col.r, col.g, col.b, al * 0.35))
				draw_arc(pos, sz, 0.0, TAU, 20, Color(1, 1, 1, al * 0.88), 2.2, true)
				draw_circle(pos + Vector2(-sz * 0.32, -sz * 0.32), sz * 0.26, Color(1, 1, 1, al * 0.9))
			elif kind == "note":
				draw_circle(pos, sz * 0.46, col)
				draw_line(pos + Vector2(sz * 0.38, 0), pos + Vector2(sz * 0.38, -sz * 1.35), col, 3.0, true)
				draw_line(pos + Vector2(sz * 0.38, -sz * 1.35), pos + Vector2(sz * 1.05, -sz * 1.0), col, 3.5, true)
			else:
				var pts := PackedVector2Array()
				for i in range(10):
					var a := -PI * 0.5 + TAU * float(i) / 10.0
					var rr := sz if i % 2 == 0 else sz * 0.45
					pts.append(pos + Vector2(cos(a) * rr, sin(a) * rr))
				draw_colored_polygon(pts, col)
