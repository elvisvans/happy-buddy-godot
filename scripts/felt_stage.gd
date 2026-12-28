class_name FeltStage
extends Control

# Living Wool-Felt 3-Plane Miniature Shadowbox Stage!
# - Far Plane: Diorama Backdrop + Living Sunlight/Depth Shader (0.65x parallax)
# - Mid Plane: Stitched Room Props + Feathered Sunbeams + Capped Chapter 2D Particles (1.0x parallax)
# - Foreground Plane: Soft Hand-Stitched Corner Framing Silhouette (1.45x parallax)
# - Top Overlay: Parabolic Item Flight, Shockwaves, Sunbursts, Comic Stickers, Felt Iris Wipe

var _bg_cur: TextureRect
var _bg_next: TextureRect
var _bg_cur_mat: ShaderMaterial
var _bg_next_mat: ShaderMaterial
var _room_deco: Control
var _sunbeam: ColorRect
var _sky_toys: Control
var _chapter_atmo: ChapterAtmosphere
var _fg_frame: ForegroundFeltFrame
var _fx_layer: Control
var _tap_fx: TapRippleLayer
var _badge_layer: Control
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
var _reduce_motion: bool = false
var _shake_offset := Vector2.ZERO
var _transition_tween: Tween
var _bg_fade_tween: Tween
var _is_transitioning: bool = false

const SCENE_TEXTURES := {
	"meadow": "res://assets/felt/scenes/meadow.jpg",
	"playroom": "res://assets/felt/scenes/playroom.jpg",
	"room_home": "res://assets/felt/scenes/room_home.jpg",
	"room_kitchen": "res://assets/felt/scenes/room_kitchen.jpg",
	"room_playground": "res://assets/felt/scenes/room_playground.jpg",
	"room_zoo": "res://assets/felt/scenes/room_zoo.jpg",
	"room_closet": "res://assets/felt/scenes/room_closet.jpg",
	"room_street": "res://assets/felt/scenes/room_street.jpg",
	"room_picnic": "res://assets/felt/scenes/room_picnic.jpg",
	"room_weather": "res://assets/felt/scenes/room_weather.jpg",
	"room_classroom": "res://assets/felt/scenes/room_classroom.jpg",
	"buddy_bunny": "res://assets/felt/scenes/buddy_bunny.jpg",
	"buddy_cat": "res://assets/felt/scenes/buddy_cat.jpg",
	"buddy_dog": "res://assets/felt/scenes/buddy_dog.jpg",
	"buddy_dino": "res://assets/felt/scenes/buddy_dino.jpg",
	"buddy_shark": "res://assets/felt/scenes/buddy_shark.jpg",
	"buddy_bear": "res://assets/felt/scenes/buddy_bear.jpg",
	"buddy_pig": "res://assets/felt/scenes/buddy_pig.jpg",
}

const BUDDY_SCENES := {
	"bunny": "buddy_bunny",
	"cat": "buddy_cat",
	"dog": "buddy_dog",
	"dino": "buddy_dino",
	"shark": "buddy_shark",
	"bear": "buddy_bear",
	"pig": "buddy_pig",
}

static func get_buddy_scene_key(animal_id: String) -> String:
	return BUDDY_SCENES.get(animal_id, "playroom")

const SCENE_TINTS := {
	"room_closet": Color.WHITE,
	"room_street": Color.WHITE,
	"room_picnic": Color.WHITE,
	"room_weather": Color.WHITE,
	"room_classroom": Color.WHITE,
}

# Exact calibrated sun / window light origin for each diorama scene
const SCENE_LIGHT_ORIGIN := {
	"meadow": Vector2(0.80, 0.16),
	"room_picnic": Vector2(0.76, 0.16),
	"playroom": Vector2(0.50, 0.28),
	"room_home": Vector2(0.50, 0.26),
	"room_closet": Vector2(0.50, 0.24),
	"room_kitchen": Vector2(0.28, 0.30),
	"room_classroom": Vector2(0.42, 0.24),
	"room_playground": Vector2(0.68, 0.12),
	"room_street": Vector2(0.72, 0.15),
	"room_weather": Vector2(0.52, 0.16),
	"room_zoo": Vector2(0.58, 0.16),
	"buddy_bunny": Vector2(0.76, 0.16),
	"buddy_cat": Vector2(0.32, 0.24),
	"buddy_dog": Vector2(0.74, 0.16),
	"buddy_dino": Vector2(0.66, 0.18),
	"buddy_shark": Vector2(0.54, 0.14),
	"buddy_bear": Vector2(0.62, 0.16),
	"buddy_pig": Vector2(0.74, 0.16),
}

const OUTDOOR_SCENES := [
	"meadow",
	"room_picnic",
	"room_playground",
	"room_street",
	"room_zoo",
	"room_weather",
	"buddy_bunny",
	"buddy_dog",
	"buddy_dino",
	"buddy_shark",
	"buddy_bear",
	"buddy_pig",
]

func get_surface_tone_for_scene(scene_key: String = "") -> String:
	var k := scene_key if scene_key != "" else _cur_scene_key
	return "grass" if k in OUTDOOR_SCENES else "wood"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var depth_sh := load("res://shaders/felt_diorama_depth.gdshader") as Shader

	_bg_cur = _make_bg_rect()
	if depth_sh:
		_bg_cur_mat = ShaderMaterial.new()
		_bg_cur_mat.shader = depth_sh
		_bg_cur.material = _bg_cur_mat
	add_child(_bg_cur)

	_bg_next = _make_bg_rect()
	_bg_next.modulate.a = 0.0
	_bg_next.visible = false
	if depth_sh:
		_bg_next_mat = ShaderMaterial.new()
		_bg_next_mat.shader = depth_sh
		_bg_next.material = _bg_next_mat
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

	# Warm feathered sunbeams & sleepy twilight shader
	_sunbeam = ColorRect.new()
	_sunbeam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sunbeam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s_sh := load("res://shaders/sunbeam_atmosphere.gdshader") as Shader
	if s_sh:
		_sunbeam_mat = ShaderMaterial.new()
		_sunbeam_mat.shader = s_sh
		_sunbeam.material = _sunbeam_mat
	add_child(_sunbeam)

	# Chapter-specific delicate 2D atmosphere particles (petals, butterflies, water ripples, steam, bubbles, motes!)
	_chapter_atmo = ChapterAtmosphere.new()
	_chapter_atmo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chapter_atmo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_chapter_atmo)

	# Soft foreground wool-felt corner framing layer for genuine 3-plane Fore/Mid/Far parallax!
	_fg_frame = ForegroundFeltFrame.new()
	_fg_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fg_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fg_frame)

	if _cur_scene_key != "":
		var pending_key := _cur_scene_key
		_cur_scene_key = ""
		set_scene(pending_key, true)

func create_overlay_layers(parent: Control) -> void:
	_fx_layer = Control.new()
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_fx_layer)

	_tap_fx = TapRippleLayer.new()
	_tap_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tap_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_tap_fx)

	# Dedicated floating badge layer above particles so badges stay crisp & cleanly positioned
	_badge_layer = Control.new()
	_badge_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_badge_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_badge_layer)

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
	if scene_key == _cur_scene_key and is_instance_valid(_bg_cur) and _bg_cur.texture != null:
		return
	_cur_scene_key = scene_key
	if not is_instance_valid(_bg_cur):
		return
	var path: String = SCENE_TEXTURES.get(scene_key, SCENE_TEXTURES["meadow"])
	var tint: Color = SCENE_TINTS.get(scene_key, Color.WHITE)
	var light_orig: Vector2 = SCENE_LIGHT_ORIGIN.get(scene_key, Vector2(0.75, 0.16))
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = UIFactory.load_tex(path)
	if tex == null:
		var fb_key := "playroom" if scene_key.begins_with("buddy_") else "meadow"
		var fb_path: String = SCENE_TEXTURES.get(fb_key, SCENE_TEXTURES["meadow"])
		if ResourceLoader.exists(fb_path):
			tex = UIFactory.load_tex(fb_path)

	if is_instance_valid(_sky_toys):
		_sky_toys.visible = (scene_key == "meadow")
	if _room_deco is RoomFeltProps:
		_room_deco.room_key = scene_key
		_room_deco.queue_redraw()
	if is_instance_valid(_chapter_atmo):
		_chapter_atmo.set_scene_key(scene_key)
	if is_instance_valid(_fg_frame):
		_fg_frame.set_scene_key(scene_key, scene_key in OUTDOOR_SCENES)
	if _sunbeam_mat:
		_sunbeam_mat.set_shader_parameter("beam_origin", light_orig)
	if _bg_cur_mat:
		_bg_cur_mat.set_shader_parameter("light_origin", light_orig)
	if _bg_next_mat:
		_bg_next_mat.set_shader_parameter("light_origin", light_orig)

	if _bg_fade_tween and _bg_fade_tween.is_valid():
		_bg_fade_tween.kill()
	if instant or _bg_cur.texture == null:
		_bg_cur.texture = tex
		_bg_cur.modulate = tint
		_bg_next.modulate.a = 0.0
		_bg_next.visible = false
	else:
		_bg_next.texture = tex
		_bg_next.modulate = Color(tint.r, tint.g, tint.b, 0.0)
		_bg_next.visible = true
		_bg_fade_tween = create_tween()
		_bg_fade_tween.tween_property(_bg_next, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_SINE)
		_bg_fade_tween.finished.connect(func():
			_bg_cur.texture = tex
			_bg_cur.modulate = tint
			_bg_next.modulate.a = 0.0
			_bg_next.visible = false
		)

func set_night_mood(is_sleepy: bool) -> void:
	var target: float = 0.85 if is_sleepy else 0.0
	if is_instance_valid(_chapter_atmo):
		_chapter_atmo.is_night = is_sleepy
	if _sunbeam_mat == null and _bg_cur_mat == null:
		return
	if is_equal_approx(_night_tint_val, target):
		if _sunbeam_mat:
			_sunbeam_mat.set_shader_parameter("night_tint", target)
		if _bg_cur_mat:
			_bg_cur_mat.set_shader_parameter("night_tint", target)
		if _bg_next_mat:
			_bg_next_mat.set_shader_parameter("night_tint", target)
		return
	var tw := create_tween()
	tw.tween_method(func(v: float):
		_night_tint_val = v
		if _sunbeam_mat:
			_sunbeam_mat.set_shader_parameter("night_tint", v)
		if _bg_cur_mat:
			_bg_cur_mat.set_shader_parameter("night_tint", v)
		if _bg_next_mat:
			_bg_next_mat.set_shader_parameter("night_tint", v)
	, _night_tint_val, target, 0.45)

func is_transitioning() -> bool:
	return _is_transitioning

func cancel_transition() -> void:
	if _transition_tween and _transition_tween.is_valid():
		_transition_tween.kill()
	_is_transitioning = false
	if _wipe_mat != null:
		_wipe_mat.set_shader_parameter("progress", 0.0)

func _sync_wipe_aspect() -> void:
	if _wipe_mat == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		_wipe_mat.set_shader_parameter("aspect_scale", Vector2(1.333, 1.0))
	elif vp.x >= vp.y:
		_wipe_mat.set_shader_parameter("aspect_scale", Vector2(vp.x / vp.y, 1.0))
	else:
		_wipe_mat.set_shader_parameter("aspect_scale", Vector2(1.0, vp.y / vp.x))

func _run_iris_transition(iris_uv: Vector2, mid_callback: Callable) -> void:
	if _wipe_mat == null:
		mid_callback.call()
		return
	if _transition_tween and _transition_tween.is_valid():
		_transition_tween.kill()
	_is_transitioning = true
	_sync_wipe_aspect()
	_wipe_mat.set_shader_parameter("iris_center", iris_uv)
	_wipe_mat.set_shader_parameter("progress", 0.0)

	# Smoothly close wool-felt scalloped iris around tapped landmark (no jarring background zoom jump!)
	_transition_tween = create_tween()
	_transition_tween.tween_method(func(v: float):
		if _wipe_mat != null:
			_wipe_mat.set_shader_parameter("progress", v)
	, 0.0, 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_transition_tween.tween_callback(func():
		_cam_zoom = 1.0
		_cam_pivot = Vector2(0.5, 0.5)
		mid_callback.call()
		if _wipe_mat != null:
			_sync_wipe_aspect()
			_wipe_mat.set_shader_parameter("iris_center", Vector2(0.5, 0.5))
	)
	# Brief settle while 100% opaque so heavy scene instantiation finishes before opening smoothly
	_transition_tween.tween_interval(0.06)
	_transition_tween.tween_method(func(v: float):
		if _wipe_mat != null:
			_wipe_mat.set_shader_parameter("progress", v)
	, 1.0, 0.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_transition_tween.tween_callback(func():
		_is_transitioning = false
		if _wipe_mat != null:
			_wipe_mat.set_shader_parameter("progress", 0.0)
	)

func play_wipe_transition(mid_callback: Callable) -> void:
	_run_iris_transition(Vector2(0.5, 0.5), mid_callback)

func _input(event: InputEvent) -> void:
	if not is_instance_valid(_tap_fx):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tap_fx.add_ripple(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_tap_fx.add_ripple(event.position)

func set_reduce_motion(v: bool) -> void:
	_reduce_motion = v
	if is_instance_valid(_chapter_atmo):
		_chapter_atmo.visible = not v
		_chapter_atmo.set_process(not v)
	if v:
		_parallax_target = Vector2.ZERO
		_parallax_cur = Vector2.ZERO

func set_parallax(norm_offset: Vector2) -> void:
	if _reduce_motion:
		_parallax_target = Vector2.ZERO
		return
	_parallax_target = norm_offset.clamp(Vector2(-1, -1), Vector2(1, 1)) * 18.0

func punch_zoom(strength: float = 0.055) -> void:
	if _reduce_motion:
		return
	var tw := create_tween()
	tw.tween_property(self, "_cam_zoom", 1.0 + strength, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_cam_zoom", 1.0, 0.32).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func micro_shake(strength: float = 7.0) -> void:
	if _reduce_motion:
		return
	var tw := create_tween()
	tw.tween_property(self, "_shake_offset", Vector2(-strength, strength * 0.35), 0.045)
	tw.tween_property(self, "_shake_offset", Vector2(strength * 0.85, -strength * 0.25), 0.05)
	tw.tween_property(self, "_shake_offset", Vector2(-strength * 0.45, 0.0), 0.05)
	tw.tween_property(self, "_shake_offset", Vector2.ZERO, 0.06)

func zoom_transition_at(global_pt: Vector2, mid_callback: Callable) -> void:
	var vp := get_viewport_rect().size
	var iris_uv := Vector2(
		clampf(global_pt.x / maxf(1.0, vp.x), 0.12, 0.88),
		clampf(global_pt.y / maxf(1.0, vp.y), 0.12, 0.88)
	)
	_run_iris_transition(iris_uv, mid_callback)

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

func burst_hearts(origin: Vector2, count: int = 8) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_hearts(origin, count)

func burst_crumbs(origin: Vector2, count: int = 10) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_crumbs(origin, count)

func burst_bubbles(origin: Vector2, count: int = 12) -> void:
	if is_instance_valid(_tap_fx):
		_tap_fx.burst_bubbles(origin, count)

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

func get_badge_layer() -> Control:
	return _badge_layer if is_instance_valid(_badge_layer) else _fx_layer

func _rect_intersects_any(r: Rect2, rects: Array) -> bool:
	for raw in rects:
		if raw is Rect2:
			var ar: Rect2 = raw
			if ar.size.x > 1.0 and ar.size.y > 1.0 and r.intersects(ar):
				return true
	return false

# Elastic Hand-Stitched Comic Sticker Pop-Up — guaranteed non-overlapping with Buddy & active FX!
func show_floating_badge(origin: Vector2, text_str: String, fill_col: Color = Color("#ffe26a"), rim_col: Color = Color("#e08b28"), is_big: bool = true, show_star: bool = false, avoid_rects: Array = []) -> Control:
	var host := get_badge_layer()
	if not is_instance_valid(host):
		return null

	# Fade out older overlapping badges immediately so rapid taps stay crisp and uncluttered
	for existing in host.get_children():
		if existing is Control and existing.get_meta("is_floating_badge", false):
			var ex_c: Control = existing as Control
			if ex_c.has_meta("fade_out_started"):
				continue
			ex_c.set_meta("fade_out_started", true)
			if ex_c.has_meta("_badge_tween"):
				var prev_tw := ex_c.get_meta("_badge_tween") as Tween
				if prev_tw and prev_tw.is_valid():
					prev_tw.kill()
			var ftw := ex_c.create_tween()
			ex_c.set_meta("_badge_tween", ftw)
			ftw.tween_property(ex_c, "modulate:a", 0.0, 0.12)
			ftw.tween_callback(ex_c.queue_free)

	var badge := PanelContainer.new()
	badge.set_meta("is_floating_badge", true)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pad_x := 16 if is_big else 12
	var pad_y := 7 if is_big else 5
	badge.add_theme_stylebox_override("panel", UIFactory.make_box(fill_col, 24, 3, rim_col, 5, pad_x, pad_y, 4))
	var fsz := 24 if is_big else 19
	var lbl := UIFactory.make_label(text_str, fsz, UIFactory.COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, false)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var star_px := 26 if is_big else 20
	if show_star:
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 7)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var star_tr := UIFactory.make_tex_rect("res://assets/felt/ui/star.png", Vector2(star_px, star_px))
		hb.add_child(star_tr)
		hb.add_child(lbl)
		badge.add_child(hb)
	else:
		badge.add_child(lbl)
	host.add_child(badge)

	var vp := get_viewport_rect().size
	if vp.x < 100.0 or vp.y < 100.0:
		vp = Vector2(1024.0, 768.0)

	var star_pad := float(star_px + 9) if show_star else 0.0
	var measured_w := float(text_str.length()) * (float(fsz) * 0.85)
	var fnt := lbl.get_theme_font("font")
	if fnt:
		measured_w = fnt.get_string_size(text_str, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	var max_w := maxf(160.0, vp.x - 36.0)
	var approx_w := clampf(ceilf(measured_w) + float(pad_x * 2) + 18.0 + star_pad, 108.0, minf(390.0, max_w))
	var approx_h := 52.0 if is_big else 42.0
	badge.size = Vector2(approx_w, approx_h)
	badge.pivot_offset = Vector2(approx_w * 0.5, approx_h * 0.5)

	var min_x := 16.0
	var max_x := maxf(min_x, vp.x - approx_w - 16.0)
	var min_y := 64.0
	var max_y := maxf(min_y, vp.y - approx_h - 32.0)

	# Build prioritized safe candidate positions that stay strictly clear of avoid_rects (Buddy + FX!)
	var candidates: Array[Vector2] = []
	candidates.append(Vector2(clampf(origin.x - approx_w * 0.5, min_x, max_x), clampf(origin.y - approx_h * 0.5, min_y, max_y)))
	if not avoid_rects.is_empty():
		var union_r: Rect2 = Rect2()
		var has_union := false
		for raw in avoid_rects:
			if raw is Rect2 and (raw as Rect2).size.x > 1.0 and (raw as Rect2).size.y > 1.0:
				union_r = (raw as Rect2) if not has_union else union_r.merge(raw as Rect2)
				has_union = true
		if has_union:
			# 1. Directly above the union of avoid_rects (centered on origin.x)
			candidates.append(Vector2(clampf(origin.x - approx_w * 0.5, min_x, max_x), clampf(union_r.position.y - approx_h - 14.0, min_y, max_y)))
			# 2. Upper-right / upper-left clear of avoid_rects
			candidates.append(Vector2(clampf(union_r.end.x + 14.0, min_x, max_x), clampf(union_r.position.y, min_y, max_y)))
			candidates.append(Vector2(clampf(union_r.position.x - approx_w - 14.0, min_x, max_x), clampf(union_r.position.y, min_y, max_y)))
			# 3. Top center / top right / top left sky band
			candidates.append(Vector2(clampf(vp.x * 0.5 - approx_w * 0.5, min_x, max_x), min_y))
			candidates.append(Vector2(max_x, min_y))
			candidates.append(Vector2(min_x, min_y))
			# 4. Below avoid_rects if top is crowded
			candidates.append(Vector2(clampf(origin.x - approx_w * 0.5, min_x, max_x), clampf(union_r.end.y + 14.0, min_y, max_y)))

	var chosen := candidates[0]
	for cand in candidates:
		var cand_rect := Rect2(cand, Vector2(approx_w, approx_h))
		if not _rect_intersects_any(cand_rect, avoid_rects):
			chosen = cand
			break

	var px := chosen.x
	var py := chosen.y
	# Only float upward by a safe amount that stays clear of top edge and avoid_rects
	var float_up := minf(20.0, maxf(0.0, py - min_y))
	badge.global_position = Vector2(px, py)
	badge.scale = Vector2(0.55, 0.55)
	badge.rotation_degrees = randf_range(-4.5, 4.5)

	var tw := badge.create_tween()
	badge.set_meta("_badge_tween", tw)
	tw.tween_property(badge, "scale", Vector2(1.10, 1.10), 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(badge, "global_position:y", py - float_up, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(badge, "scale", Vector2.ONE, 0.09)
	tw.tween_interval(0.75 if is_big else 0.65)
	tw.tween_property(badge, "global_position:y", py - float_up - 22.0, 0.28).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(badge, "modulate:a", 0.0, 0.28)
	tw.parallel().tween_property(badge, "scale", Vector2(0.90, 0.90), 0.28)
	tw.tween_callback(badge.queue_free)
	return badge

# 3-Beat Snappy & Joyful Interactive Item Delivery & Toy-on-Buddy Play!
# Beat 1: Crisp showcase pop in place (0.16s)
# Beat 2: Graceful, lively starry arc to Buddy (0.42s) -> lands in ~0.58s!
# Beat 3: Tailored toy interaction RIGHT ON BUDDY (3-bite munch, sip tilt, bubble scrub, cuddle, proud spin!)
func fly_item_to_target(item: Dictionary, start_pos: Vector2, end_pos: Vector2, on_arrive: Callable, reaction: String = "play", skip_flight: bool = false) -> void:
	if not is_instance_valid(_fx_layer):
		on_arrive.call()
		return
	var flyer := CenterContainer.new()
	flyer.custom_minimum_size = Vector2(132, 132)
	flyer.size = Vector2(132, 132)
	flyer.pivot_offset = Vector2(66, 66)
	flyer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flyer.add_child(UIFactory.make_item_visual(item, 118))
	flyer.global_position = (end_pos if skip_flight else start_pos) - Vector2(66, 66)
	_fx_layer.add_child(flyer)

	if skip_flight:
		on_arrive.call()
		_play_interactive_payoff(flyer, end_pos, reaction)
		return

	# Beat 1: Crisp Showcase Pop right where tapped! (0.16s)
	var tw := create_tween()
	tw.tween_property(flyer, "scale", Vector2(1.36, 1.36), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(flyer, "rotation_degrees", -9.0, 0.08).set_trans(Tween.TRANS_SINE)
	tw.tween_property(flyer, "scale", Vector2(1.20, 1.20), 0.07).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(flyer, "rotation_degrees", 6.0, 0.07).set_trans(Tween.TRANS_SINE)

	# Beat 2: Lively Starry Arc to Buddy! (0.42s)
	var mid := (start_pos + end_pos) * 0.5 + Vector2(0, -148.0)
	var trail_tick := [0.0]
	tw.tween_method(func(t: float):
		if not is_instance_valid(flyer):
			return
		var a := start_pos.lerp(mid, t)
		var b := mid.lerp(end_pos, t)
		var cur_c := a.lerp(b, t)
		flyer.global_position = cur_c - Vector2(66, 66)
		var sc := lerpf(1.20, 1.02, t) + sin(t * PI) * 0.22
		flyer.scale = Vector2(sc, sc)
		flyer.rotation_degrees = sin(t * PI * 2.0) * 12.0
		if t - trail_tick[0] >= 0.07:
			trail_tick[0] = t
			if is_instance_valid(_tap_fx):
				_tap_fx.emit_sparkle_dot(cur_c, Color("#ffe066") if int(t * 20.0) % 2 == 0 else Color("#ff9ec4"))
	, 0.0, 1.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tw.tween_callback(func():
		on_arrive.call()
		if is_instance_valid(flyer):
			_play_interactive_payoff(flyer, end_pos, reaction)
	)

func _play_interactive_payoff(flyer: Control, buddy_pos: Vector2, reaction: String) -> void:
	if not is_instance_valid(flyer):
		return
	if reaction in ["wear", "bounce"]:
		# Wearables hand off onto Buddy's wearable slot; Bounce hands off to tappable PhysicsBouncingBall!
		flyer.queue_free()
		return

	var ptw := create_tween()
	if reaction == "eat":
		# 3 adorable bite-by-bite CHOMP! shrinks right in front of Buddy's mouth with crumbs & hearts!
		var mouth_pos := buddy_pos + Vector2(0.0, 14.0) - Vector2(66, 66)
		flyer.global_position = mouth_pos
		flyer.rotation_degrees = 0.0
		var bite_scales := [0.76, 0.44, 0.05]
		for bi in range(3):
			var target_s: float = bite_scales[bi]
			ptw.tween_property(flyer, "scale", Vector2(target_s * 1.28 + 0.16, target_s * 0.72 + 0.06), 0.11).set_trans(Tween.TRANS_QUAD)
			ptw.parallel().tween_property(flyer, "rotation_degrees", -12.0 if bi % 2 == 0 else 12.0, 0.11)
			ptw.tween_callback(func():
				AudioMgr.sfx_click()
				burst_crumbs(buddy_pos + Vector2(0, 10), 8)
				burst_hearts(buddy_pos + Vector2(0, -14), 4)
			)
			ptw.tween_property(flyer, "scale", Vector2(target_s, target_s), 0.16).set_trans(Tween.TRANS_BACK)
			ptw.parallel().tween_property(flyer, "rotation_degrees", 0.0, 0.14)
	elif reaction == "drink":
		# Cozy 3-sip tilt pouring shimmering sparkles & bubbles toward Buddy's mouth!
		var cup_pos := buddy_pos + Vector2(26.0, 6.0) - Vector2(66, 66)
		ptw.tween_property(flyer, "global_position", cup_pos, 0.12).set_trans(Tween.TRANS_SINE)
		for _si in range(3):
			ptw.tween_property(flyer, "rotation_degrees", -36.0, 0.15).set_trans(Tween.TRANS_SINE)
			ptw.parallel().tween_property(flyer, "scale", Vector2(1.06, 0.94), 0.15)
			ptw.tween_callback(func():
				AudioMgr.sfx_hover()
				burst_bubbles(buddy_pos + Vector2(8, -4), 8)
			)
			ptw.tween_property(flyer, "rotation_degrees", -12.0, 0.15).set_trans(Tween.TRANS_SINE)
			ptw.parallel().tween_property(flyer, "scale", Vector2(0.98, 1.02), 0.15)
		ptw.tween_property(flyer, "scale", Vector2(0.1, 0.1), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		ptw.parallel().tween_property(flyer, "modulate:a", 0.0, 0.18)
	elif reaction == "wash":
		# Playful scrub-scrub across Buddy releasing a big joyful rainbow soap bubble bath!
		var base_p := buddy_pos + Vector2(0.0, 8.0) - Vector2(66, 66)
		flyer.global_position = base_p
		for wi in range(4):
			var dx := -34.0 if wi % 2 == 0 else 34.0
			ptw.tween_property(flyer, "global_position", base_p + Vector2(dx, -6.0 if wi % 2 == 0 else 10.0), 0.18).set_trans(Tween.TRANS_SINE)
			ptw.parallel().tween_property(flyer, "rotation_degrees", dx * 0.45, 0.18)
			ptw.tween_callback(func():
				AudioMgr.sfx_hover()
				burst_bubbles(buddy_pos + Vector2(dx * 0.5, 0), 9)
			)
		ptw.tween_property(flyer, "scale", Vector2(0.1, 0.1), 0.18)
		ptw.parallel().tween_property(flyer, "modulate:a", 0.0, 0.18)
	elif reaction == "hug":
		# Warm cuddle nestle in Buddy's paws with pulsing heartbeats & floating hearts!
		var hug_p := buddy_pos + Vector2(0.0, 22.0) - Vector2(66, 66)
		ptw.tween_property(flyer, "global_position", hug_p, 0.16).set_trans(Tween.TRANS_BACK)
		for _hi in range(2):
			ptw.tween_property(flyer, "scale", Vector2(1.16, 0.90), 0.20).set_trans(Tween.TRANS_SINE)
			ptw.tween_callback(func(): burst_hearts(buddy_pos + Vector2(0, -16), 6))
			ptw.tween_property(flyer, "scale", Vector2(0.95, 1.08), 0.22).set_trans(Tween.TRANS_SINE)
		ptw.tween_property(flyer, "scale", Vector2(0.2, 0.2), 0.20)
		ptw.parallel().tween_property(flyer, "modulate:a", 0.0, 0.20)
	elif reaction == "sleep":
		# Cozy gentle rocking lullaby float beside Buddy!
		var slp_p := buddy_pos + Vector2(46.0, -14.0) - Vector2(66, 66)
		ptw.tween_property(flyer, "global_position", slp_p, 0.24).set_trans(Tween.TRANS_SINE)
		ptw.tween_property(flyer, "rotation_degrees", 10.0, 0.36).set_trans(Tween.TRANS_SINE)
		ptw.tween_property(flyer, "rotation_degrees", -8.0, 0.36).set_trans(Tween.TRANS_SINE)
		ptw.tween_property(flyer, "modulate:a", 0.0, 0.26)
	else:
		# Proud joyous bounce-dance right beside Buddy before popping into golden stars!
		var side_p := buddy_pos + Vector2(56.0, 12.0) - Vector2(66, 66)
		ptw.tween_property(flyer, "global_position", side_p, 0.18).set_trans(Tween.TRANS_BACK)
		ptw.parallel().tween_property(flyer, "scale", Vector2(1.18, 1.18), 0.18).set_trans(Tween.TRANS_BACK)
		ptw.tween_property(flyer, "global_position:y", side_p.y - 26.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ptw.parallel().tween_property(flyer, "rotation_degrees", 14.0, 0.20)
		ptw.tween_property(flyer, "global_position:y", side_p.y, 0.22).set_trans(Tween.TRANS_BOUNCE)
		ptw.parallel().tween_property(flyer, "rotation_degrees", -8.0, 0.22)
		ptw.tween_interval(0.22)
		ptw.tween_callback(func():
			burst_stars(side_p + Vector2(66, 66), 12, Color("#ffe066"))
		)
		ptw.tween_property(flyer, "scale", Vector2(0.15, 0.15), 0.18)
		ptw.parallel().tween_property(flyer, "modulate:a", 0.0, 0.18)

	ptw.finished.connect(func():
		if is_instance_valid(flyer):
			flyer.queue_free()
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
	# Subtle idle breathing parallax so touchscreens/iPad feel gently alive too!
	var idle_drift := Vector2(sin(_bg_time * 0.42) * 3.8, cos(_bg_time * 0.31) * 2.2)
	_parallax_cur = _parallax_cur.lerp(_parallax_target + idle_drift, clampf(delta * 4.5, 0.0, 1.0))

	# 3-Plane Fore / Mid / Far Depth Parallax!
	var z: float = (1.045 + sin(_bg_time * 0.34) * 0.009) * _cam_zoom
	_bg_cur.pivot_offset = Vector2(_bg_cur.size.x * _cam_pivot.x, _bg_cur.size.y * _cam_pivot.y)
	_bg_cur.scale = Vector2(z, z)
	_bg_cur.position = -_parallax_cur * 0.65 + _shake_offset
	if _bg_next.visible:
		_bg_next.pivot_offset = _bg_cur.pivot_offset
		_bg_next.scale = _bg_cur.scale
		_bg_next.position = _bg_cur.position

	_room_deco.position = -_parallax_cur * 1.00 + _shake_offset
	if is_instance_valid(_chapter_atmo):
		_chapter_atmo.position = -_parallax_cur * 1.08 + _shake_offset
	if is_instance_valid(_fg_frame):
		_fg_frame.position = -_parallax_cur * 1.45 + _shake_offset


# Handcrafted stitched wool-felt extra room details for Closet, Street, Picnic, Weather & Classroom!
class RoomFeltProps extends Control:
	var room_key: String = ""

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
		# All 9 Find Things rooms and 7 Buddy scenes now use dedicated wool-felt dioramas;
		# keep RoomFeltProps as a clean mid-plane hook without flat overlays clashing with the scenes.
		pass


# ------------------------------------------------------------------------------
# CHAPTER-SPECIFIC DELICATE 2D WOOL-FELT ATMOSPHERE PARTICLES (Strictly Capped <= 22!)
# Petals, Stitched Butterflies, Pond Water Ripples, Kitchen Steam, Bubbles, Sunbeam Motes
# ------------------------------------------------------------------------------
class ChapterAtmosphere extends Control:
	const MAX_PARTICLES := 22

	var scene_key: String = "meadow"
	var is_night: bool = false

	var _items: Array = []
	var _t: float = 0.0
	var _draw_acc: float = 0.0

	func _ready() -> void:
		_rebuild_for_scene()

	func set_scene_key(k: String) -> void:
		if k == scene_key and not _items.is_empty():
			return
		scene_key = k
		_rebuild_for_scene()

	func _add_item(d: Dictionary) -> void:
		if _items.size() < MAX_PARTICLES:
			_items.append(d)

	func _rebuild_for_scene() -> void:
		_items.clear()
		if scene_key in ["meadow", "room_picnic", "buddy_bunny", "buddy_pig"]:
			# 8 pastel drifting flower petals + 3 stitched butterflies + 10 sunlit motes (21 total)
			var petal_cols := [Color("#ffb7c8"), Color("#ffe39f"), Color("#ffc9b5"), Color("#fff2cc")]
			for _i in range(8):
				_add_item({
					"kind": "petal", "x": randf(), "y": randf(),
					"vx": randf_range(0.014, 0.030), "vy": randf_range(0.012, 0.026),
					"sz": randf_range(5.0, 8.2), "ph": randf() * TAU, "col": petal_cols[randi() % petal_cols.size()]
				})
			var bfly_cols := [Color("#ff9ec4"), Color("#ffd86b"), Color("#99d6ff")]
			for i in range(3):
				_add_item({
					"kind": "butterfly", "x": randf_range(0.15, 0.85), "y": randf_range(0.28, 0.66),
					"vx": randf_range(0.022, 0.038) * (1.0 if i % 2 == 0 else -1.0), "vy": 0.0,
					"sz": randf_range(8.5, 11.5), "ph": randf() * TAU, "col": bfly_cols[i % bfly_cols.size()]
				})
			for _i in range(10):
				_add_item({
					"kind": "mote", "x": randf(), "y": randf(),
					"vx": 0.0, "vy": -randf_range(0.010, 0.024),
					"sz": randf_range(2.4, 4.8), "ph": randf() * TAU, "col": Color(1.0, 0.96, 0.82)
				})
		elif scene_key in ["room_zoo", "buddy_dino"]:
			# 4 stitched pond water ripples + 3 butterflies + 7 sage wool leaves + 6 motes (20 total)
			for i in range(4):
				_add_item({
					"kind": "ripple",
					"x": randf_range(0.68, 0.91) if scene_key == "room_zoo" else randf_range(0.18, 0.82),
					"y": randf_range(0.79, 0.90) if scene_key == "room_zoo" else randf_range(0.72, 0.88),
					"age": float(i) * 0.25, "spd": randf_range(0.24, 0.34),
					"sz": randf_range(22.0, 38.0), "ph": randf() * TAU, "col": Color("#eef9ff")
				})
			var bfly_cols := [Color("#ffd66b"), Color("#ffa4c2"), Color("#c7a6ff")]
			for i in range(3):
				_add_item({
					"kind": "butterfly", "x": randf_range(0.16, 0.84), "y": randf_range(0.32, 0.64),
					"vx": randf_range(0.022, 0.036) * (1.0 if i % 2 == 0 else -1.0), "vy": 0.0,
					"sz": randf_range(8.5, 11.0), "ph": randf() * TAU, "col": bfly_cols[i % bfly_cols.size()]
				})
			var leaf_cols := [Color("#98c87e"), Color("#b2d68a"), Color("#86b86e")]
			for _i in range(7):
				_add_item({
					"kind": "petal", "x": randf(), "y": randf_range(0.15, 0.85),
					"vx": randf_range(0.012, 0.026), "vy": randf_range(0.012, 0.024),
					"sz": randf_range(5.5, 8.5), "ph": randf() * TAU, "col": leaf_cols[randi() % leaf_cols.size()]
				})
			for _i in range(6):
				_add_item({
					"kind": "mote", "x": randf(), "y": randf(),
					"vx": 0.0, "vy": -randf_range(0.010, 0.020),
					"sz": randf_range(2.4, 4.6), "ph": randf() * TAU, "col": Color(1.0, 0.96, 0.82)
				})
		elif scene_key == "buddy_shark":
			# 10 rising coral-lagoon bubbles + 8 shimmering water sparkles (18 total)
			for _i in range(10):
				_add_item({
					"kind": "bubble", "x": randf_range(0.10, 0.90), "y": randf(),
					"vx": randf_range(-0.006, 0.010), "vy": -randf_range(0.020, 0.042),
					"sz": randf_range(7.0, 15.0), "ph": randf() * TAU, "col": Color("#9ce2ff")
				})
			var sp_cols := [Color("#fff3a6"), Color("#a8ebff"), Color("#ffc4d6")]
			for i in range(8):
				_add_item({
					"kind": "twinkle", "x": randf_range(0.12, 0.88), "y": randf_range(0.14, 0.72),
					"vx": 0.0, "vy": -randf_range(0.006, 0.014),
					"sz": randf_range(4.2, 7.2), "ph": randf() * TAU, "col": sp_cols[i % sp_cols.size()]
				})
		elif scene_key == "room_kitchen":
			# 7 warm cotton steam wisps curling softly from the counter + 11 golden window motes (18 total)
			for i in range(7):
				_add_item({
					"kind": "steam", "x": randf_range(0.24, 0.78), "y": randf_range(0.50, 0.72),
					"age": float(i) / 7.0, "spd": randf_range(0.18, 0.28),
					"sz": randf_range(9.0, 17.0), "ph": randf() * TAU, "col": Color(1.0, 0.98, 0.94)
				})
			for _i in range(11):
				_add_item({
					"kind": "mote", "x": randf_range(0.08, 0.72), "y": randf(),
					"vx": randf_range(0.004, 0.012), "vy": -randf_range(0.008, 0.020),
					"sz": randf_range(2.5, 5.0), "ph": randf() * TAU, "col": Color(1.0, 0.95, 0.78)
				})
		elif scene_key in ["room_playground", "room_street", "buddy_dog", "buddy_bear"]:
			# 6 iridescent soft bubbles + 10 dandelion wool-fluff petals + 3 butterflies (19 total)
			for _i in range(6):
				_add_item({
					"kind": "bubble", "x": randf_range(0.10, 0.90), "y": randf(),
					"vx": randf_range(-0.008, 0.014), "vy": -randf_range(0.022, 0.042),
					"sz": randf_range(8.0, 14.5), "ph": randf() * TAU, "col": Color("#9ce2ff")
				})
			for _i in range(10):
				_add_item({
					"kind": "petal", "x": randf(), "y": randf(),
					"vx": randf_range(0.016, 0.032), "vy": randf_range(0.008, 0.018),
					"sz": randf_range(4.5, 7.2), "ph": randf() * TAU, "col": Color("#fff8e6")
				})
			var bfly_cols := [Color("#ff9ec4"), Color("#99d6ff"), Color("#ffe066")]
			for i in range(3):
				_add_item({
					"kind": "butterfly", "x": randf_range(0.15, 0.85), "y": randf_range(0.24, 0.62),
					"vx": randf_range(0.024, 0.038) * (1.0 if i % 2 == 0 else -1.0), "vy": 0.0,
					"sz": randf_range(8.5, 11.0), "ph": randf() * TAU, "col": bfly_cols[i % bfly_cols.size()]
				})
		elif scene_key == "room_weather":
			# 4 gentle water puddle ripples + 8 sparkling pastel droplets/stars + 6 cotton wisps (18 total)
			for i in range(4):
				_add_item({
					"kind": "ripple",
					"x": randf_range(0.18, 0.82), "y": randf_range(0.74, 0.90),
					"age": float(i) * 0.25, "spd": randf_range(0.26, 0.38),
					"sz": randf_range(20.0, 34.0), "ph": randf() * TAU, "col": Color("#e8f8ff")
				})
			var rcols := [Color("#ffe07d"), Color("#9bdcff"), Color("#ffb5cc"), Color("#a6eba8")]
			for i in range(8):
				_add_item({
					"kind": "twinkle", "x": randf_range(0.12, 0.88), "y": randf_range(0.14, 0.68),
					"vx": 0.0, "vy": randf_range(0.006, 0.014),
					"sz": randf_range(4.5, 7.8), "ph": randf() * TAU, "col": rcols[i % rcols.size()]
				})
			for i in range(6):
				_add_item({
					"kind": "steam", "x": randf_range(0.15, 0.85), "y": randf_range(0.18, 0.44),
					"age": float(i) / 6.0, "spd": randf_range(0.12, 0.20),
					"sz": randf_range(12.0, 20.0), "ph": randf() * TAU, "col": Color(1.0, 0.99, 0.97)
				})
		else:
			# Indoor playroom / home / closet / classroom: 14 golden sunbeam dust motes + 4 cozy pastel sparkles (18 total)
			for _i in range(14):
				_add_item({
					"kind": "mote", "x": randf(), "y": randf(),
					"vx": randf_range(-0.004, 0.008), "vy": -randf_range(0.009, 0.022),
					"sz": randf_range(2.4, 5.2), "ph": randf() * TAU, "col": Color(1.0, 0.96, 0.82)
				})
			var sp_cols := [Color("#ffe07d"), Color("#ffb5c8"), Color("#a5e0ff")]
			for i in range(4):
				_add_item({
					"kind": "twinkle", "x": randf_range(0.28, 0.72), "y": randf_range(0.18, 0.62),
					"vx": 0.0, "vy": -randf_range(0.006, 0.012),
					"sz": randf_range(4.5, 7.0), "ph": randf() * TAU, "col": sp_cols[i % sp_cols.size()]
				})

	func _process(delta: float) -> void:
		_t += delta
		for m in _items:
			var k: String = m["kind"]
			m["ph"] = float(m["ph"]) + delta * (6.8 if k == "butterfly" else 1.7)
			if k == "ripple":
				m["age"] = float(m["age"]) + float(m["spd"]) * delta
				if float(m["age"]) >= 1.0:
					m["age"] = 0.0
					if scene_key == "room_zoo":
						m["x"] = randf_range(0.68, 0.91)
						m["y"] = randf_range(0.79, 0.90)
					else:
						m["x"] = randf_range(0.18, 0.82)
						m["y"] = randf_range(0.74, 0.90)
			elif k == "steam":
				m["age"] = float(m["age"]) + float(m["spd"]) * delta
				if float(m["age"]) >= 1.0:
					m["age"] = 0.0
					m["x"] = randf_range(0.22, 0.78)
			elif k == "butterfly":
				m["x"] = float(m["x"]) + float(m["vx"]) * delta
				if float(m["x"]) > 1.06:
					m["x"] = -0.05
					m["y"] = randf_range(0.24, 0.66)
				elif float(m["x"]) < -0.06:
					m["x"] = 1.05
					m["y"] = randf_range(0.24, 0.66)
			else:
				m["x"] = float(m["x"]) + float(m["vx"]) * delta
				m["y"] = float(m["y"]) + float(m["vy"]) * delta
				if float(m["x"]) > 1.05:
					m["x"] = -0.04
				elif float(m["x"]) < -0.05:
					m["x"] = 1.04
				if float(m["y"]) < -0.05:
					m["y"] = 1.05
					m["x"] = randf()
				elif float(m["y"]) > 1.05:
					m["y"] = -0.04
					m["x"] = randf()
		_draw_acc += delta
		if _draw_acc >= 0.041:
			_draw_acc = 0.0
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		for m in _items:
			var k: String = m["kind"]
			var ph: float = float(m["ph"])
			var sz: float = float(m["sz"])
			var col: Color = m["col"]

			if k == "ripple":
				var age: float = float(m["age"])
				var pos := Vector2(float(m["x"]) * w, float(m["y"]) * h)
				var al := sin(age * PI) * 0.58
				var rx := (6.0 + age * sz) * 1.45
				var ry := (3.5 + age * sz * 0.55)
				# Stitched concentric felt water ripple!
				var segs := 10
				for s in range(segs):
					var a0 := TAU * float(s) / float(segs) + age * 0.6
					var a1 := a0 + TAU / float(segs) * 0.52
					var pts := PackedVector2Array()
					for step in range(4):
						var a := lerpf(a0, a1, float(step) / 3.0)
						pts.append(pos + Vector2(cos(a) * rx, sin(a) * ry))
					draw_polyline(pts, Color(col.r, col.g, col.b, al), 2.0, true)
			elif k == "steam":
				var age: float = float(m["age"])
				var px := float(m["x"]) * w + sin(ph + age * 4.0) * 14.0
				var py := float(m["y"]) * h - age * 78.0
				var al := sin(age * PI) * 0.34
				var r := sz * (0.65 + age * 0.85)
				draw_circle(Vector2(px, py), r, Color(col.r, col.g, col.b, al))
				draw_circle(Vector2(px + r * 0.45, py - r * 0.25), r * 0.68, Color(col.r, col.g, col.b, al * 0.8))
			elif k == "butterfly":
				var px := float(m["x"]) * w
				var py := float(m["y"]) * h + sin(ph * 0.42) * 26.0
				var flap := 0.28 + absf(sin(ph * 1.55)) * 0.72
				var dir := 1.0 if float(m["vx"]) >= 0.0 else -1.0
				var bpos := Vector2(px, py)
				var al := 0.78 if not is_night else 0.35
				# Soft rounded wool-felt butterfly wings!
				var w_col := Color(col.r, col.g, col.b, al)
				var w_rim := Color(1.0, 0.97, 0.90, al * 0.9)
				var lx := -dir * sz * 0.55 * flap
				var rx := dir * sz * 0.55 * flap
				draw_circle(bpos + Vector2(lx, -sz * 0.28), sz * 0.54 * flap, w_col)
				draw_circle(bpos + Vector2(rx, -sz * 0.28), sz * 0.54 * flap, w_col)
				draw_circle(bpos + Vector2(lx * 0.8, sz * 0.24), sz * 0.38 * flap, w_col.lightened(0.14))
				draw_circle(bpos + Vector2(rx * 0.8, sz * 0.24), sz * 0.38 * flap, w_col.lightened(0.14))
				draw_circle(bpos + Vector2(lx, -sz * 0.28), sz * 0.22 * flap, w_rim)
				draw_circle(bpos + Vector2(rx, -sz * 0.28), sz * 0.22 * flap, w_rim)
				# Tiny warm cocoa stitched body
				draw_line(bpos + Vector2(0, -sz * 0.35), bpos + Vector2(0, sz * 0.38), Color(0.38, 0.24, 0.16, al), 2.5, true)
			elif k == "petal":
				var px := (float(m["x"]) + sin(ph) * 0.022) * w
				var py := float(m["y"]) * h
				var ang := ph * 0.8
				var pos := Vector2(px, py)
				var al := 0.72 if not is_night else 0.25
				var pts := PackedVector2Array()
				for i in range(10):
					var a := TAU * float(i) / 10.0
					var vx := cos(a) * sz
					var vy := sin(a) * sz * 0.56
					var rx := vx * cos(ang) - vy * sin(ang)
					var ry := vx * sin(ang) + vy * cos(ang)
					pts.append(pos + Vector2(rx, ry))
				draw_colored_polygon(pts, Color(col.r, col.g, col.b, al))
			elif k == "bubble":
				var px := (float(m["x"]) + sin(ph) * 0.018) * w
				var py := float(m["y"]) * h
				var pos := Vector2(px, py)
				draw_circle(pos, sz, Color(col.r, col.g, col.b, 0.20))
				draw_arc(pos, sz, 0.0, TAU, 18, Color(1.0, 1.0, 1.0, 0.62), 1.8, true)
				draw_circle(pos + Vector2(-sz * 0.32, -sz * 0.32), sz * 0.24, Color(1.0, 1.0, 1.0, 0.78))
			elif k == "twinkle":
				var px := (float(m["x"]) + sin(ph * 0.7) * 0.014) * w
				var py := float(m["y"]) * h
				var pulse := 0.35 + 0.65 * (sin(ph * 1.6) * 0.5 + 0.5)
				var pos := Vector2(px, py)
				var pts := PackedVector2Array()
				for i in range(8):
					var a := -PI * 0.5 + TAU * float(i) / 8.0
					var rr := sz * pulse if i % 2 == 0 else sz * 0.38 * pulse
					pts.append(pos + Vector2(cos(a) * rr, sin(a) * rr))
				draw_colored_polygon(pts, Color(col.r, col.g, col.b, pulse * 0.75))
			else: # Warm sunlit wool mote (or glowing honey firefly in night mood!)
				var px := (float(m["x"]) + sin(ph) * 0.018) * w
				var py := float(m["y"]) * h
				var pulse := sin(ph * 1.6) * 0.5 + 0.5
				if is_night:
					draw_circle(Vector2(px, py), sz * 2.2, Color(1.0, 0.88, 0.42, 0.16 * pulse))
					draw_circle(Vector2(px, py), sz * 0.95, Color(1.0, 0.95, 0.62, 0.55 + 0.4 * pulse))
				else:
					draw_circle(Vector2(px, py), sz, Color(col.r, col.g, col.b, 0.18 + 0.22 * pulse))


# ------------------------------------------------------------------------------
# FOREGROUND HAND-STITCHED WOOL-FELT FRAMING PLANE (1.45x Parallax!)
# Subtle non-blocking corner wool decals for true 3-plane depth without gameplay overlap
# ------------------------------------------------------------------------------
class ForegroundFeltFrame extends Control:
	var scene_key: String = "meadow"
	var is_outdoor: bool = true
	var _outdoor_group: Control
	var _bl_patch: TextureRect
	var _br_patch: TextureRect
	var _bl_accent: TextureRect
	var _br_accent: TextureRect

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_outdoor_group = Control.new()
		_outdoor_group.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_outdoor_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_outdoor_group)

		var plush_mat := UIFactory.make_plush_item_mat()

		# Bottom-left subtle mint wool corner patch (flipped horizontally so right-angle fits bottom-left!)
		_bl_patch = TextureRect.new()
		_bl_patch.name = "FgCornerPatchLeft"
		_bl_patch.texture = UIFactory.load_tex("res://assets/felt/ui/corner_patch_mint.png")
		_bl_patch.flip_h = true
		_bl_patch.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		_bl_patch.offset_left = -10
		_bl_patch.offset_top = -62
		_bl_patch.offset_right = 62
		_bl_patch.offset_bottom = 10
		_bl_patch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_bl_patch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_bl_patch.material = plush_mat
		_bl_patch.modulate = Color(1.0, 1.0, 1.0, 0.78)
		_bl_patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_outdoor_group.add_child(_bl_patch)

		_bl_accent = TextureRect.new()
		_bl_accent.name = "FgCornerLeafLeft"
		_bl_accent.texture = UIFactory.load_tex("res://assets/felt/items/leaf.png")
		_bl_accent.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		_bl_accent.offset_left = 4
		_bl_accent.offset_top = -34
		_bl_accent.offset_right = 34
		_bl_accent.offset_bottom = -4
		_bl_accent.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_bl_accent.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_bl_accent.material = plush_mat
		_bl_accent.modulate = Color(1.0, 1.0, 1.0, 0.85)
		_bl_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_outdoor_group.add_child(_bl_accent)

		# Bottom-right subtle mint wool corner patch + plush flower decal
		_br_patch = TextureRect.new()
		_br_patch.name = "FgCornerPatchRight"
		_br_patch.texture = UIFactory.load_tex("res://assets/felt/ui/corner_patch_mint.png")
		_br_patch.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		_br_patch.offset_left = -62
		_br_patch.offset_top = -62
		_br_patch.offset_right = 10
		_br_patch.offset_bottom = 10
		_br_patch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_br_patch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_br_patch.material = plush_mat
		_br_patch.modulate = Color(1.0, 1.0, 1.0, 0.78)
		_br_patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_outdoor_group.add_child(_br_patch)

		_br_accent = TextureRect.new()
		_br_accent.name = "FgCornerFlowerRight"
		_br_accent.texture = UIFactory.load_tex("res://assets/felt/items/flower.png")
		_br_accent.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		_br_accent.offset_left = -36
		_br_accent.offset_top = -36
		_br_accent.offset_right = -4
		_br_accent.offset_bottom = -4
		_br_accent.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_br_accent.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_br_accent.material = plush_mat
		_br_accent.modulate = Color(1.0, 1.0, 1.0, 0.85)
		_br_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_outdoor_group.add_child(_br_accent)

		_apply_scene_style()

	func set_scene_key(k: String, outdoor: bool) -> void:
		scene_key = k
		is_outdoor = outdoor
		_apply_scene_style()

	func _apply_scene_style() -> void:
		if not is_instance_valid(_outdoor_group):
			return
		_outdoor_group.visible = is_outdoor
		if is_outdoor:
			var patch_tint := Color("#a8ebee", 0.76) if scene_key == "buddy_shark" else Color(1.0, 1.0, 1.0, 0.78)
			if is_instance_valid(_bl_patch):
				_bl_patch.modulate = patch_tint
			if is_instance_valid(_br_patch):
				_br_patch.modulate = patch_tint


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
