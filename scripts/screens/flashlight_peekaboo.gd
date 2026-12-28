class_name FlashlightPeekaboo
extends RefCounted

# Feature #5: Two Zero-New-Art Wool-Felt Game Modes Using All 130 Needle-Felted Plush Items!
#   1. MagicFlashlightOverlay — Cozy starry-night Find-It flashlight that smoothly follows finger/mouse,
#      sparkles when sweeping across the target wool toy, and flashes the lights warmly open on discovery!
#   2. FeltHideCover — Handcrafted stitched wool-felt curtains, leafy bushes, quilted blankets & striped tents
#      hiding real needle-felted wool items with partial visual peeks ("毛氈躲貓貓猜猜看 / Wool Peek-a-Boo")!

const ROOM_COVER_STYLE := {
	"zoo": "bush",
	"playground": "bush",
	"picnic": "tent",
	"weather": "tent",
	"street": "tent",
	"kitchen": "curtain",
	"classroom": "curtain",
	"home": "blanket",
	"closet": "blanket",
}

static func cover_style_for_room(scene_id: String) -> String:
	return str(ROOM_COVER_STYLE.get(scene_id, "curtain"))

static func peek_count_for_level(level: int) -> int:
	match level:
		1: return 3
		2: return 3
		_: return 4


# ==============================================================================
# 1. COZY STARRY-NIGHT MAGIC FLASHLIGHT OVERLAY (GPU Shader, 60 FPS WebGL!)
# ==============================================================================
class MagicFlashlightOverlay extends Control:
	signal target_spotted

	var beam_radius: float = 172.0
	var active_flashlight: bool = true
	var beam_local_pos: Vector2 = Vector2(360.0, 240.0)
	var interaction_allowed_cb: Callable = Callable()
	var _target_local_pos: Vector2 = Vector2(360.0, 240.0)
	var _watch_target_pos: Vector2 = Vector2(-999.0, -999.0)
	var _spotted_this_round: bool = false
	var _reveal_flash: float = 0.0
	var _rect: ColorRect
	var _mat: ShaderMaterial
	var _flash_tween: Tween

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 18

		_rect = ColorRect.new()
		_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sh := load("res://shaders/flashlight_beam.gdshader") as Shader
		if sh:
			_mat = ShaderMaterial.new()
			_mat.shader = sh
			_mat.set_shader_parameter("radius_px", beam_radius)
			_mat.set_shader_parameter("darkness", 0.85)
			_mat.set_shader_parameter("reveal_flash", 0.0)
			_rect.material = _mat
		else:
			_rect.color = Color(0.08, 0.11, 0.24, 0.65)
		add_child(_rect)
		resized.connect(_sync_shader)
		call_deferred("_center_beam_initially")

	func _center_beam_initially() -> void:
		var sz := _safe_size()
		beam_local_pos = sz * 0.5
		_target_local_pos = beam_local_pos
		beam_radius = 132.0 if sz.x < 560.0 else (162.0 if sz.x < 820.0 else 182.0)
		_sync_shader()

	func _safe_size() -> Vector2:
		if size.x > 40.0 and size.y > 40.0:
			return size
		var vp := get_viewport_rect().size
		return vp if vp.x > 40.0 else Vector2(1024.0, 560.0)

	func set_flashlight_enabled(enabled: bool) -> void:
		active_flashlight = enabled
		visible = enabled
		if not enabled and _flash_tween and _flash_tween.is_valid():
			_flash_tween.kill()
			_flash_tween = null
		if enabled:
			modulate.a = 1.0
			_reveal_flash = 0.0
			_spotted_this_round = false
			_sync_shader()

	func reset_for_new_round(target_local: Vector2) -> void:
		if _flash_tween and _flash_tween.is_valid():
			_flash_tween.kill()
			_flash_tween = null
		modulate.a = 1.0
		_watch_target_pos = target_local
		_spotted_this_round = false
		_reveal_flash = 0.0
		set_hint_target(Vector2(-999.0, -999.0), false)
		_sync_shader()

	func set_beam_global(global_pt: Vector2, instant: bool = false) -> void:
		var local_pt := global_pt - global_position
		var sz := _safe_size()
		_target_local_pos = Vector2(clampf(local_pt.x, 12.0, sz.x - 12.0), clampf(local_pt.y, 12.0, sz.y - 12.0))
		if instant:
			beam_local_pos = _target_local_pos
			_sync_shader()
			_check_spotted()

	func set_hint_target(target_local: Vector2, enabled: bool) -> void:
		if _mat == null:
			return
		var sz := _safe_size()
		if enabled and target_local.x >= 0.0:
			_mat.set_shader_parameter("hint_uv", Vector2(target_local.x / sz.x, target_local.y / sz.y))
			_mat.set_shader_parameter("hint_strength", 1.0)
		else:
			_mat.set_shader_parameter("hint_uv", Vector2(-2.0, -2.0))
			_mat.set_shader_parameter("hint_strength", 0.0)

	func _is_interaction_allowed() -> bool:
		if not active_flashlight or not visible:
			return false
		if interaction_allowed_cb.is_valid() and not bool(interaction_allowed_cb.call()):
			return false
		return true

	func flash_lights_on() -> void:
		if not active_flashlight or _mat == null:
			return
		if _flash_tween and _flash_tween.is_valid():
			_flash_tween.kill()
		_flash_tween = create_tween()
		_flash_tween.tween_method(func(v: float):
			_reveal_flash = v
			if _mat:
				_mat.set_shader_parameter("reveal_flash", v)
		, _reveal_flash, 1.0, 0.28).set_trans(Tween.TRANS_SINE)

	func _input(event: InputEvent) -> void:
		if not _is_interaction_allowed():
			return
		if event is InputEventMouseMotion:
			set_beam_global((event as InputEventMouseMotion).position)
		elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			set_beam_global((event as InputEventMouseButton).position, true)
		elif event is InputEventScreenDrag:
			set_beam_global((event as InputEventScreenDrag).position)
		elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
			set_beam_global((event as InputEventScreenTouch).position, true)

	func _process(delta: float) -> void:
		if not _is_interaction_allowed():
			return
		if beam_local_pos.distance_squared_to(_target_local_pos) > 0.25:
			beam_local_pos = beam_local_pos.lerp(_target_local_pos, clampf(delta * 18.0, 0.0, 1.0))
			_sync_shader()
			_check_spotted()

	func _check_spotted() -> void:
		if _spotted_this_round or _watch_target_pos.x < 0.0:
			return
		if beam_local_pos.distance_to(_watch_target_pos) <= beam_radius * 0.76:
			_spotted_this_round = true
			target_spotted.emit()

	func _sync_shader() -> void:
		if _mat == null:
			return
		var sz := _safe_size()
		_mat.set_shader_parameter("rect_size", sz)
		_mat.set_shader_parameter("radius_px", beam_radius)
		_mat.set_shader_parameter("beam_uv", Vector2(beam_local_pos.x / sz.x, beam_local_pos.y / sz.y))
		_mat.set_shader_parameter("reveal_flash", _reveal_flash)


# ==============================================================================
# 2. HANDCRAFTED STITCHED WOOL-FELT PEEK-A-BOO COVER (Zero Per-Frame Redraws!)
# ==============================================================================
class FeltHideCover extends Control:
	signal cover_tapped(item_id: String, cover_node: Control)

	const PALETTE := [
		Color("#f5a3b7"), # Rose wool
		Color("#8fd3a8"), # Sage meadow wool
		Color("#8ecbf5"), # Sky pastel wool
		Color("#ffd479"), # Warm butter wool
	]

	var item_id: String = ""
	var item_data: Dictionary = {}
	var cover_style: String = "curtain" # "curtain" | "bush" | "blanket" | "tent"
	var cover_color: Color = Color("#f5a3b7")
	var peek_level: int = 1 # 1=Easy (big peek), 2=Medium, 3=Advanced (tiny mysterious peek)
	var is_revealed: bool = false
	var is_busy: bool = false

	var _item_holder: CenterContainer
	var _cover_panel: CoverArt
	var _hit_btn: Button
	var _base_item_y: float = 0.0
	var _rustle_tween: Tween

	func setup(p_item: Dictionary, p_style: String, p_color_idx: int, p_level: int, p_size: Vector2) -> void:
		item_data = p_item
		item_id = str(p_item.get("id", ""))
		cover_style = p_style
		cover_color = PALETTE[p_color_idx % PALETTE.size()]
		peek_level = clampi(p_level, 1, 3)
		custom_minimum_size = p_size
		size = p_size
		pivot_offset = p_size * 0.5

	func _ready() -> void:
		var w := size.x if size.x > 40.0 else custom_minimum_size.x
		var h := size.y if size.y > 40.0 else custom_minimum_size.y
		if w < 40.0:
			w = 180.0
			h = 200.0
		pivot_offset = Vector2(w * 0.5, h * 0.5)

		# 1. Warm grounded contact shadow under cover
		var sh := FeltPuppets.GroundShadow.new()
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sh.configure(0.92, 0.84, 0.22)
		sh.set_surface_tone("grass" if cover_style == "bush" else "wood")
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(sh)

		# 2. Hidden Real Needle-Felted Wool Plushie peeking cheekily out the top/side of the cover!
		var item_sz := int(minf(w, h) * 0.66)
		_item_holder = CenterContainer.new()
		_item_holder.size = Vector2(item_sz, item_sz)
		_item_holder.pivot_offset = Vector2(item_sz * 0.5, item_sz * 0.5)
		_item_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_item_holder.add_child(UIFactory.make_item_visual(item_data, int(item_sz * 0.92)))

		# Higher peek on Easy, sneakier peek on Medium/Advanced!
		var peek_frac := 0.08 if peek_level == 1 else (0.16 if peek_level == 2 else 0.23)
		_base_item_y = h * peek_frac
		var peek_x_bias := randf_range(-w * 0.06, w * 0.06)
		_item_holder.position = Vector2((w - float(item_sz)) * 0.5 + peek_x_bias, _base_item_y)
		add_child(_item_holder)

		# 3. Handcrafted Stitched Wool-Felt Cover positioned in front of the plushie
		_cover_panel = CoverArt.new()
		_cover_panel.cover_style = cover_style
		_cover_panel.cover_color = cover_color
		_cover_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_cover_panel.offset_top = h * 0.26
		_cover_panel.pivot_offset = Vector2(w * 0.5, (h * 0.74) * 0.5)
		_cover_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_cover_panel)

		# 4. Full-size tactile toddler tap target
		_hit_btn = Button.new()
		_hit_btn.name = "PeekBtn_" + item_id
		_hit_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_hit_btn.flat = true
		_hit_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_hit_btn.mouse_entered.connect(func():
			if not is_revealed and not is_busy and is_instance_valid(_cover_panel):
				_cover_panel.create_tween().tween_property(_cover_panel, "scale", Vector2(1.05, 0.97), 0.12).set_trans(Tween.TRANS_BACK)
		)
		_hit_btn.mouse_exited.connect(func():
			if not is_revealed and not is_busy and is_instance_valid(_cover_panel):
				_cover_panel.create_tween().tween_property(_cover_panel, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)
		)
		_hit_btn.pressed.connect(func():
			if is_revealed or is_busy:
				return
			cover_tapped.emit(item_id, self)
		)
		add_child(_hit_btn)

	func start_hint_rustle() -> void:
		if is_revealed or not is_instance_valid(_cover_panel):
			return
		stop_rustle()
		# Gently wiggle cover & lift hidden plushie slightly higher so a 3-year-old spots the clue!
		_rustle_tween = create_tween().set_loops()
		_rustle_tween.tween_property(_cover_panel, "rotation_degrees", -5.5, 0.14).set_trans(Tween.TRANS_SINE)
		_rustle_tween.parallel().tween_property(_item_holder, "position:y", maxf(0.0, _base_item_y - 16.0), 0.22).set_trans(Tween.TRANS_BACK)
		_rustle_tween.tween_property(_cover_panel, "rotation_degrees", 5.5, 0.18).set_trans(Tween.TRANS_SINE)
		_rustle_tween.tween_property(_cover_panel, "rotation_degrees", 0.0, 0.16).set_trans(Tween.TRANS_SINE)
		_rustle_tween.tween_interval(0.55)

	func stop_rustle() -> void:
		if _rustle_tween and _rustle_tween.is_valid():
			_rustle_tween.kill()
		if is_instance_valid(_cover_panel):
			_cover_panel.rotation_degrees = 0.0

	func play_wrong_peek() -> void:
		if is_revealed or is_busy:
			return
		is_busy = true
		stop_rustle()
		var base_y := _cover_panel.position.y
		var tw := create_tween()
		# Swing cover playfully down-right to peek the wrong plushie, then pop right back!
		tw.tween_property(_cover_panel, "position:y", base_y + 42.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(_cover_panel, "rotation_degrees", 10.0, 0.16)
		tw.parallel().tween_property(_item_holder, "position:y", maxf(0.0, _base_item_y - 16.0), 0.16)
		tw.tween_interval(0.52)
		tw.tween_property(_cover_panel, "position:y", base_y, 0.20).set_trans(Tween.TRANS_BACK)
		tw.parallel().tween_property(_cover_panel, "rotation_degrees", 0.0, 0.20)
		tw.parallel().tween_property(_item_holder, "position:y", _base_item_y, 0.20)
		tw.finished.connect(func():
			is_busy = false
		)

	func play_reveal_open() -> void:
		if is_revealed:
			return
		is_revealed = true
		is_busy = true
		stop_rustle()
		if is_instance_valid(_hit_btn):
			_hit_btn.disabled = true
		AudioMgr.sfx_curtain_whoosh()

		# Curtain WHOOSHES open and vanishes while the real wool plushie LEAPS up into full glory!
		var ctw := create_tween()
		ctw.tween_property(_cover_panel, "position:y", _cover_panel.position.y + 72.0, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		ctw.parallel().tween_property(_cover_panel, "rotation_degrees", -16.0, 0.26)
		ctw.parallel().tween_property(_cover_panel, "scale", Vector2(1.16, 0.55), 0.24)
		ctw.parallel().tween_property(_cover_panel, "modulate:a", 0.0, 0.26)

		var itw := create_tween()
		itw.tween_property(_item_holder, "position:y", size.y * 0.10, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		itw.parallel().tween_property(_item_holder, "scale", Vector2(1.26, 1.26), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		itw.tween_property(_item_holder, "scale", Vector2(1.12, 1.12), 0.16).set_trans(Tween.TRANS_ELASTIC)


class CoverArt extends Control:
	const COVER_TEXTURES := {
		"curtain": "res://assets/felt/covers/curtain.png",
		"bush": "res://assets/felt/covers/bush.png",
		"blanket": "res://assets/felt/covers/blanket.png",
		"tent": "res://assets/felt/covers/tent.png",
	}

	var cover_style: String = "curtain"
	var cover_color: Color = Color("#f5a3b7")
	var _tex_rect: TextureRect

	func _ready() -> void:
		var tex_path: String = str(COVER_TEXTURES.get(cover_style, COVER_TEXTURES["curtain"]))
		_tex_rect = TextureRect.new()
		_tex_rect.name = "CoverPlushTex"
		_tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
		_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tex_rect.texture = UIFactory.load_tex(tex_path)
		_tex_rect.material = UIFactory.make_plush_item_mat()
		_tex_rect.modulate = Color.WHITE.lerp(cover_color, 0.25)
		add_child(_tex_rect)
