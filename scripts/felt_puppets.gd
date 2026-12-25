class_name FeltPuppets
extends RefCounted

# Living Wool-Felt Buddy Puppet (supports both cutout needle-felt PNGs AND procedural plush-shaded Godot puppets)
# Plus interactive Tap-to-Open Wool-Felt Gift Box!

const PHOTO_BUDDIES := {
	"bunny": "res://assets/felt/buddies/bunny.png",
	"cat": "res://assets/felt/buddies/cat.png",
	"dog": "res://assets/felt/buddies/dog.png",
	"dino": "res://assets/felt/buddies/axolotl.png",
}

static var _plush_mat_cache: ShaderMaterial = null

static func get_plush_mat() -> ShaderMaterial:
	if _plush_mat_cache == null:
		var sh := load("res://shaders/felt_plush.gdshader") as Shader
		if sh:
			_plush_mat_cache = ShaderMaterial.new()
			_plush_mat_cache.shader = sh
	return _plush_mat_cache


class FeltBuddy extends Control:
	signal tapped

	var animal_id: String = "bunny"
	var feeling: String = "happy"
	var show_ground_shadow: bool = true
	var interactive: bool = true

	var _time: float = 0.0
	var _blink_timer: float = 2.6
	var _blink_amount: float = 0.0
	var _jump_offset: float = 0.0
	var _squash := Vector2.ONE
	var _tilt_deg: float = 0.0
	var _look_offset := Vector2.ZERO
	var _shadow_node: Control
	var _drop_halo: BuddyCatchHalo
	var _body_pivot: Control
	var _photo_rect: TextureRect
	var _procedural_node: ProceduralFeltAnimal
	var _emotion_fx: EmotionOverlay
	var _wearable_slot: Control
	var _excited: bool = false
	var _dance_mode: bool = false
	var _confused_timer: float = 0.0
	var _hit_btn: Button

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_drop_halo = BuddyCatchHalo.new()
		_drop_halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_drop_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_drop_halo)

		_shadow_node = GroundShadow.new()
		_shadow_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_shadow_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_shadow_node)

		_body_pivot = Control.new()
		_body_pivot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_body_pivot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_body_pivot)

		_photo_rect = TextureRect.new()
		_photo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_photo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_photo_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_photo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_body_pivot.add_child(_photo_rect)

		_procedural_node = ProceduralFeltAnimal.new()
		_procedural_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_procedural_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_procedural_node.material = FeltPuppets.get_plush_mat()
		_body_pivot.add_child(_procedural_node)

		_emotion_fx = EmotionOverlay.new()
		_emotion_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_emotion_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_emotion_fx)

		_wearable_slot = Control.new()
		_wearable_slot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_wearable_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_body_pivot.add_child(_wearable_slot)

		_hit_btn = Button.new()
		_hit_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_hit_btn.flat = true
		_hit_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_hit_btn.pressed.connect(func():
			play_hop()
			tapped.emit()
		)
		add_child(_hit_btn)

		_apply_setup()

	func setup(p_animal_id: String, p_feeling: String = "happy", p_shadow: bool = true, p_interactive: bool = true) -> void:
		animal_id = p_animal_id
		feeling = p_feeling
		show_ground_shadow = p_shadow
		interactive = p_interactive
		if is_inside_tree():
			_apply_setup()

	func set_feeling(p_feeling: String) -> void:
		feeling = p_feeling
		if is_instance_valid(_procedural_node):
			_procedural_node.feeling = p_feeling
			_procedural_node.queue_redraw()
		if is_instance_valid(_emotion_fx):
			_emotion_fx.feeling = p_feeling
			_emotion_fx.queue_redraw()

	func _apply_setup() -> void:
		_shadow_node.visible = show_ground_shadow
		_hit_btn.visible = interactive
		_hit_btn.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
		if PHOTO_BUDDIES.has(animal_id):
			_photo_rect.visible = true
			_procedural_node.visible = false
			_photo_rect.texture = UIFactory.load_tex(PHOTO_BUDDIES[animal_id])
		else:
			_photo_rect.visible = false
			_procedural_node.visible = true
			_procedural_node.animal_id = animal_id
			_procedural_node.feeling = feeling
			_procedural_node.queue_redraw()
		_emotion_fx.feeling = feeling

	func set_excited(val: bool) -> void:
		_excited = val
		if is_instance_valid(_drop_halo):
			_drop_halo.active = val

	func set_drop_target_glow(val: bool) -> void:
		if is_instance_valid(_drop_halo):
			_drop_halo.active = val

	func set_dance_mode(val: bool) -> void:
		_dance_mode = val

	func play_confused_tilt() -> void:
		# Adorable curious head-tilt + bouncy '?' puff for gentle wrong answers!
		_confused_timer = 1.25
		if is_instance_valid(_emotion_fx):
			_emotion_fx.show_confused = true
		var tw := create_tween()
		tw.tween_property(self, "_squash", Vector2(1.10, 0.90), 0.09)
		tw.parallel().tween_property(self, "_tilt_deg", -14.0, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "_tilt_deg", 11.0, 0.22).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "_squash", Vector2(0.95, 1.06), 0.16)
		tw.tween_property(self, "_tilt_deg", -5.0, 0.18).set_trans(Tween.TRANS_SINE)
		tw.tween_property(self, "_tilt_deg", 0.0, 0.18).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.18)

	func play_combo_hop() -> void:
		# Extra bouncy celebratory double-hop for combo streaks!
		var tw := create_tween()
		for i in range(2):
			tw.tween_property(self, "_squash", Vector2(1.20, 0.82), 0.08)
			tw.tween_property(self, "_jump_offset", -42.0 if i == 0 else -30.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(self, "_tilt_deg", 12.0 if i == 0 else -12.0, 0.15)
			tw.parallel().tween_property(self, "_squash", Vector2(0.88, 1.18), 0.15)
			tw.tween_property(self, "_jump_offset", 0.0, 0.20).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(self, "_tilt_deg", 0.0, 0.16)
			tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.16)

	func clear_wearable() -> void:
		if is_instance_valid(_wearable_slot):
			for ch in _wearable_slot.get_children():
				ch.queue_free()

	func wear_item(item: Dictionary) -> void:
		clear_wearable()
		if not is_instance_valid(_wearable_slot):
			return
		var iid: String = item.get("id", "")
		var w_sz := int(minf(size.x, size.y) * 0.44)
		if w_sz < 48:
			w_sz = 92
		var prop := UIFactory.make_item_visual(item, w_sz, 3.5)
		prop.size = Vector2(w_sz, w_sz)
		prop.pivot_offset = Vector2(w_sz * 0.5, w_sz * 0.5)
		# Position naturally on head (hat/cap), eyes (glasses), or neck/body (scarf/coat/dress/shirt)!
		var norm_y := 0.10
		if iid == "glasses":
			norm_y = 0.34
		elif iid in ["scarf", "coat", "dress", "shirt", "gloves"]:
			norm_y = 0.62
		elif iid in ["shoes", "boots", "socks"]:
			norm_y = 0.78
		prop.position = Vector2(size.x * 0.5 - w_sz * 0.5, size.y * norm_y - w_sz * 0.35)
		prop.scale = Vector2(0.2, 0.2)
		_wearable_slot.add_child(prop)
		create_tween().tween_property(prop, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	func look_toward(global_pt: Vector2) -> void:
		var center := global_position + size * 0.5
		var delta := (global_pt - center) / maxf(140.0, size.x)
		_look_offset = delta.clamp(Vector2(-1, -1), Vector2(1, 1))
		var tw := create_tween()
		tw.tween_property(self, "_tilt_deg", clampf(delta.x * 5.0, -6.0, 6.0), 0.16).set_trans(Tween.TRANS_SINE)
		tw.tween_property(self, "_tilt_deg", 0.0, 0.45).set_trans(Tween.TRANS_SINE)

	func play_hop() -> void:
		var tw := create_tween()
		tw.tween_property(self, "_squash", Vector2(1.14, 0.86), 0.09).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(self, "_jump_offset", -26.0, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "_squash", Vector2(0.92, 1.12), 0.16)
		tw.tween_property(self, "_jump_offset", 0.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "_squash", Vector2(1.08, 0.92), 0.12)
		tw.tween_property(self, "_squash", Vector2.ONE, 0.14).set_trans(Tween.TRANS_ELASTIC)

	func play_celebrate_dance(reaction: String = "play") -> void:
		var tw := create_tween()
		match reaction:
			"eat":
				# Cute munch-munch double bounce!
				for _i in range(2):
					tw.tween_property(self, "_squash", Vector2(1.16, 0.85), 0.10)
					tw.tween_property(self, "_squash", Vector2(0.92, 1.12), 0.10)
				tw.tween_property(self, "_jump_offset", -22.0, 0.16).set_ease(Tween.EASE_OUT)
				tw.tween_property(self, "_jump_offset", 0.0, 0.20).set_trans(Tween.TRANS_BOUNCE)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.18)
			"hug":
				# Warm cozy cuddle sway
				tw.tween_property(self, "_squash", Vector2(1.14, 0.90), 0.16)
				tw.parallel().tween_property(self, "_tilt_deg", 9.0, 0.18)
				tw.tween_property(self, "_tilt_deg", -9.0, 0.22)
				tw.tween_property(self, "_tilt_deg", 0.0, 0.18)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.20)
			"sleep":
				# Soft sleepy nod
				tw.tween_property(self, "_squash", Vector2(1.06, 0.92), 0.35).set_trans(Tween.TRANS_SINE)
				tw.tween_property(self, "_squash", Vector2.ONE, 0.35).set_trans(Tween.TRANS_SINE)
			_:
				# Joyful big hop + playful wiggle!
				tw.tween_property(self, "_squash", Vector2(1.18, 0.84), 0.10)
				tw.tween_property(self, "_jump_offset", -36.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(self, "_tilt_deg", 10.0, 0.16)
				tw.parallel().tween_property(self, "_squash", Vector2(0.90, 1.16), 0.16)
				tw.tween_property(self, "_tilt_deg", -10.0, 0.16)
				tw.tween_property(self, "_jump_offset", 0.0, 0.24).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(self, "_tilt_deg", 0.0, 0.18)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.22)

	func _process(delta: float) -> void:
		_time += delta
		# Natural blinking rhythm for procedural puppets
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_timer = randf_range(2.6, 4.4)
			var btw := create_tween()
			btw.tween_property(self, "_blink_amount", 1.0, 0.07)
			btw.tween_property(self, "_blink_amount", 0.0, 0.09)

		# Continuous gentle breathing + dance party rhythm + excited drag anticipation!
		var breath_spd := 7.2 if _dance_mode else (5.8 if _excited else (1.4 if feeling == "sleepy" else 2.4))
		var breath := sin(_time * breath_spd)
		var amp := 0.075 if _dance_mode else (0.055 if _excited else 0.026)
		var sx := (1.0 + breath * amp) * _squash.x
		var sy := (1.0 - breath * amp) * _squash.y
		var sway := sin(_time * (5.2 if _dance_mode else 1.5)) * (9.5 if _dance_mode else 2.2)
		var dance_hop := -absf(sin(_time * 4.8)) * 18.0 if _dance_mode else (-absf(sin(_time * 6.5)) * 7.0 if _excited else 0.0)
		if feeling == "scared":
			sway += sin(_time * 28.0) * 1.8
		elif feeling == "hungry":
			sway += sin(_time * 4.5) * 2.5

		_body_pivot.pivot_offset = Vector2(size.x * 0.5, size.y * 0.88)
		_body_pivot.scale = Vector2(sx, sy)
		_body_pivot.position = Vector2(0, _jump_offset + dance_hop)
		_body_pivot.rotation_degrees = _tilt_deg + sway

		if is_instance_valid(_shadow_node):
			var h_ratio := clampf(1.0 + _jump_offset / 90.0, 0.55, 1.08)
			_shadow_node.set("shadow_scale", h_ratio)
			_shadow_node.queue_redraw()

		if _procedural_node.visible:
			_procedural_node.anim_time = _time
			_procedural_node.blink = _blink_amount
			_procedural_node.look = _look_offset
			_procedural_node.queue_redraw()

		_emotion_fx.anim_time = _time
		if _confused_timer > 0.0:
			_confused_timer -= delta
			if _confused_timer <= 0.0:
				_emotion_fx.show_confused = false
		_emotion_fx.queue_redraw()
		if is_instance_valid(_drop_halo):
			_drop_halo.anim_time = _time
			_drop_halo.queue_redraw()


class BuddyCatchHalo extends Control:
	var active: bool = false
	var anim_time: float = 0.0
	var _strength: float = 0.0

	func _process(delta: float) -> void:
		var target := 1.0 if active else 0.0
		if absf(_strength - target) > 0.005:
			_strength = lerpf(_strength, target, clampf(delta * 9.0, 0.0, 1.0))
			queue_redraw()

	func _draw() -> void:
		if _strength <= 0.02:
			return
		var center := size * 0.52
		var base_r := minf(size.x, size.y) * 0.48
		var pulse := 1.0 + sin(anim_time * 7.0) * 0.06
		var r := base_r * pulse
		# Soft warm golden felt glow behind buddy
		draw_circle(center, r, Color(1.0, 0.90, 0.45, 0.24 * _strength))
		# Rotating stitched wool catch-ring!
		var segs := 16
		var rot := anim_time * 1.4
		for i in range(segs):
			var a0 := rot + TAU * float(i) / float(segs)
			var a1 := a0 + TAU / float(segs) * 0.56
			draw_arc(center, r * 1.06, a0, a1, 5, Color(1.0, 0.78, 0.22, 0.85 * _strength), 4.2, true)
		# Tiny orbiting golden stars
		for k in range(3):
			var ka := rot * 1.6 + TAU * float(k) / 3.0
			var sp := center + Vector2(cos(ka), sin(ka)) * (r * 1.16)
			draw_circle(sp, 5.5 * _strength, Color(1.0, 0.88, 0.32, 0.92 * _strength))


class GroundShadow extends Control:
	var shadow_scale: float = 1.0

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.90
		var rx := size.x * 0.34 * shadow_scale
		var ry := size.y * 0.085 * shadow_scale
		for layer in range(3):
			var k := 1.0 - float(layer) * 0.22
			var pts := PackedVector2Array()
			for i in range(28):
				var a := TAU * float(i) / 28.0
				pts.append(Vector2(cx + cos(a) * rx * k, cy + sin(a) * ry * k))
			draw_colored_polygon(pts, Color(0.24, 0.16, 0.12, 0.09 + float(layer) * 0.04))


class EmotionOverlay extends Control:
	var feeling: String = "happy"
	var anim_time: float = 0.0
	var show_confused: bool = false

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if show_confused:
			# Cute bouncy wool-felt '?' thought bubble above Buddy!
			var bob := sin(anim_time * 9.0) * 5.0
			var c := Vector2(w * 0.80, h * 0.16 + bob)
			draw_circle(c + Vector2(0, 3), 21.0, Color(0.24, 0.16, 0.12, 0.16))
			draw_circle(c, 21.0, Color("#fff7e8"))
			draw_arc(c, 21.0, 0.0, TAU, 24, Color("#f2a65a"), 3.2, true)
			draw_circle(c + Vector2(-13, 18), 6.0, Color("#fff7e8"))
			draw_arc(c + Vector2(-13, 18), 6.0, 0.0, TAU, 12, Color("#f2a65a"), 2.0, true)
			var fnt := ThemeDB.fallback_font
			draw_string(fnt, c + Vector2(-10, 9), "?", HORIZONTAL_ALIGNMENT_CENTER, 20, 26, Color("#e07246"))
			return
		if feeling == "happy":
			return
		if feeling == "sleepy":
			# Floating cozy stitched Zzz clouds
			var font := ThemeDB.fallback_font
			for i in range(3):
				var ph := fmod(anim_time * 0.55 + float(i) * 0.33, 1.0)
				var pos := Vector2(w * 0.72 + sin(ph * 5.0) * 8.0 + float(i) * 10.0, h * (0.34 - ph * 0.28))
				var al := sin(ph * PI)
				draw_string(font, pos, "z" if i == 0 else "Z", HORIZONTAL_ALIGNMENT_CENTER, -1, 18 + i * 5, Color(0.45, 0.42, 0.78, al * 0.9))
		elif feeling == "love":
			# Floating rosy felt hearts
			for i in range(3):
				var ph := fmod(anim_time * 0.65 + float(i) * 0.34, 1.0)
				var cx := w * (0.24 + float(i) * 0.26) + sin(anim_time * 2.5 + float(i)) * 6.0
				var cy := h * (0.28 - ph * 0.24)
				var al := sin(ph * PI)
				_draw_mini_heart(Vector2(cx, cy), 8.0 + float(i % 2) * 3.0, Color(1.0, 0.45, 0.62, al * 0.92))
		elif feeling == "sad":
			# Soft glistening pastel blue teardrop
			var ph := fmod(anim_time * 0.9, 1.0)
			var pos := Vector2(w * 0.66, h * (0.44 + ph * 0.12))
			var al := 1.0 - ph * 0.5
			draw_circle(pos, 5.5, Color(0.45, 0.78, 1.0, al))
			draw_circle(pos + Vector2(-1.5, -1.8), 2.0, Color(1, 1, 1, al * 0.8))
		elif feeling == "thirsty":
			var bob := sin(anim_time * 3.5) * 4.0
			var pos := Vector2(w * 0.80, h * 0.24 + bob)
			draw_circle(pos, 11.0, Color(0.50, 0.82, 1.0, 0.92))
			draw_circle(pos + Vector2(-3.0, -3.5), 3.5, Color(1, 1, 1, 0.85))
		elif feeling == "hungry":
			# Cute thought puff with golden sparkle
			var bob := sin(anim_time * 3.2) * 4.0
			var pos := Vector2(w * 0.80, h * 0.22 + bob)
			draw_circle(pos, 15.0, Color(1.0, 0.96, 0.88, 0.95))
			draw_circle(pos + Vector2(-11, 4), 10.0, Color(1.0, 0.96, 0.88, 0.95))
			draw_circle(pos + Vector2(11, 4), 10.0, Color(1.0, 0.96, 0.88, 0.95))
			draw_circle(pos, 6.0, Color(1.0, 0.55, 0.40, 0.95))
		elif feeling == "surprised":
			var bob := sin(anim_time * 6.0) * 3.0
			var pos := Vector2(w * 0.82, h * 0.18 + bob)
			draw_line(pos + Vector2(0, -10), pos + Vector2(0, 3), Color(1.0, 0.68, 0.20, 0.95), 5.0, true)
			draw_circle(pos + Vector2(0, 10), 3.2, Color(1.0, 0.68, 0.20, 0.95))

	func _draw_mini_heart(c: Vector2, r: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(24):
			var t := TAU * float(i) / 24.0
			var hx := 16.0 * pow(sin(t), 3.0)
			var hy := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
			pts.append(c + Vector2(hx, hy) * (r / 16.0))
		draw_colored_polygon(pts, col)


# Handcrafted Procedural Plush Wool-Felt Animals for Baby Shark, Teddy Bear & Piggy!
class ProceduralFeltAnimal extends Control:
	var animal_id: String = "bear"
	var feeling: String = "happy"
	var anim_time: float = 0.0
	var blink: float = 0.0
	var look := Vector2.ZERO

	func _draw_plush_ellipse(center: Vector2, rx: float, ry: float, base_col: Color, stitched: bool = false) -> void:
		# Outer soft rim shadow
		_fill_ellipse(center + Vector2(0, 3.0), rx * 1.01, ry * 1.01, base_col.darkened(0.24))
		# Main plush wool body
		_fill_ellipse(center, rx, ry, base_col)
		# Warm lower ambient shading
		_fill_ellipse(center + Vector2(0, ry * 0.12), rx * 0.92, ry * 0.82, base_col.darkened(0.08))
		# Top-left soft studio highlight pillow
		_fill_ellipse(center + Vector2(-rx * 0.18, -ry * 0.22), rx * 0.62, ry * 0.56, base_col.lightened(0.14))
		# Bright top rim wool fluff
		_fill_ellipse(center + Vector2(-rx * 0.22, -ry * 0.34), rx * 0.34, ry * 0.24, base_col.lightened(0.26))
		if stitched:
			_draw_stitched_ellipse(center, rx * 0.88, ry * 0.88, base_col.darkened(0.28))

	func _fill_ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(36):
			var a := TAU * float(i) / 36.0
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_stitched_ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
		var steps := 24
		for i in range(0, steps, 2):
			var a1 := TAU * float(i) / float(steps)
			var a2 := TAU * float(i + 1) / float(steps)
			draw_line(c + Vector2(cos(a1) * rx, sin(a1) * ry), c + Vector2(cos(a2) * rx, sin(a2) * ry), col, 2.2, true)

	func _draw_bead_eye(c: Vector2, r: float) -> void:
		if feeling == "sleepy" or blink > 0.55:
			# Cozy curved closed stitched eyelid
			var pts := PackedVector2Array()
			for i in range(11):
				var t := float(i) / 10.0
				var x := lerpf(-r * 1.1, r * 1.1, t)
				var y := sin(t * PI) * (r * 0.45)
				pts.append(c + Vector2(x, y))
			draw_polyline(pts, Color("#3a261e"), 3.2, true)
			return
		var pupil := c + look * (r * 0.22)
		draw_circle(pupil, r, Color("#241814"))
		draw_circle(pupil + Vector2(-r * 0.30, -r * 0.32), r * 0.34, Color(1, 1, 1, 0.94))
		draw_circle(pupil + Vector2(r * 0.28, r * 0.26), r * 0.14, Color(1, 1, 1, 0.55))

	func _draw_cheek(c: Vector2, r: float) -> void:
		draw_circle(c, r, Color(1.0, 0.55, 0.65, 0.24))
		draw_circle(c, r * 0.65, Color(1.0, 0.48, 0.60, 0.26))

	func _draw_stitched_smile(c: Vector2, w: float) -> void:
		var pts := PackedVector2Array()
		var dir := -1.0 if feeling in ["sad", "scared", "angry"] else 1.0
		for i in range(13):
			var t := float(i) / 12.0
			var x := lerpf(-w, w, t)
			var y := sin(t * PI) * (w * 0.42 * dir)
			pts.append(c + Vector2(x, y))
		draw_polyline(pts, Color("#5a372a"), 3.0, true)

	func _draw() -> void:
		var s := minf(size.x, size.y)
		var cx := size.x * 0.5
		var cy := size.y * 0.52
		var wag := sin(anim_time * 3.8) * 6.0

		if animal_id == "bear":
			var brown := Color("#b67c52")
			var cream := Color("#f9ebd7")
			var ear_in := Color("#e8b69b")
			# Round plush ears
			_draw_plush_ellipse(Vector2(cx - s * 0.25, cy - s * 0.28 + wag * 0.25), s * 0.11, s * 0.11, brown)
			_fill_ellipse(Vector2(cx - s * 0.25, cy - s * 0.28 + wag * 0.25), s * 0.06, s * 0.06, ear_in)
			_draw_plush_ellipse(Vector2(cx + s * 0.25, cy - s * 0.28 - wag * 0.25), s * 0.11, s * 0.11, brown)
			_fill_ellipse(Vector2(cx + s * 0.25, cy - s * 0.28 - wag * 0.25), s * 0.06, s * 0.06, ear_in)
			# Body + arms + feet
			_draw_plush_ellipse(Vector2(cx, cy + s * 0.18), s * 0.24, s * 0.22, brown)
			_draw_plush_ellipse(Vector2(cx, cy + s * 0.19), s * 0.15, s * 0.14, cream, true)
			_draw_plush_ellipse(Vector2(cx - s * 0.24, cy + s * 0.14), s * 0.085, s * 0.11, brown)
			_draw_plush_ellipse(Vector2(cx + s * 0.24, cy + s * 0.14), s * 0.085, s * 0.11, brown)
			_draw_plush_ellipse(Vector2(cx - s * 0.13, cy + s * 0.34), s * 0.09, s * 0.075, brown.darkened(0.05))
			_draw_plush_ellipse(Vector2(cx + s * 0.13, cy + s * 0.34), s * 0.09, s * 0.075, brown.darkened(0.05))
			# Head + cream muzzle
			_draw_plush_ellipse(Vector2(cx, cy - s * 0.08), s * 0.27, s * 0.24, brown)
			_draw_plush_ellipse(Vector2(cx, cy - s * 0.01), s * 0.12, s * 0.095, cream, true)
			_draw_cheek(Vector2(cx - s * 0.16, cy - s * 0.04), s * 0.055)
			_draw_cheek(Vector2(cx + s * 0.16, cy - s * 0.04), s * 0.055)
			_draw_bead_eye(Vector2(cx - s * 0.11, cy - s * 0.11), s * 0.036)
			_draw_bead_eye(Vector2(cx + s * 0.11, cy - s * 0.11), s * 0.036)
			# Stitched brown nose + smile
			_fill_ellipse(Vector2(cx, cy - s * 0.045), s * 0.038, s * 0.028, Color("#523226"))
			_draw_stitched_smile(Vector2(cx, cy + s * 0.01), s * 0.055)

		elif animal_id == "pig":
			var pink := Color("#f8b4c4")
			var snout_col := Color("#f28ca6")
			# Floppy piggy ears
			_draw_plush_ellipse(Vector2(cx - s * 0.24, cy - s * 0.25 + wag * 0.3), s * 0.10, s * 0.08, pink.darkened(0.06), true)
			_draw_plush_ellipse(Vector2(cx + s * 0.24, cy - s * 0.25 - wag * 0.3), s * 0.10, s * 0.08, pink.darkened(0.06), true)
			# Curly tail peeking on right
			draw_arc(Vector2(cx + s * 0.27, cy + s * 0.20), s * 0.05, 0.3, TAU - 0.6, 18, snout_col, 4.5, true)
			# Plump body + arms + trotters
			_draw_plush_ellipse(Vector2(cx, cy + s * 0.18), s * 0.25, s * 0.22, pink)
			_draw_plush_ellipse(Vector2(cx, cy + s * 0.20), s * 0.15, s * 0.13, pink.lightened(0.14), true)
			_draw_plush_ellipse(Vector2(cx - s * 0.24, cy + s * 0.14), s * 0.08, s * 0.10, pink)
			_draw_plush_ellipse(Vector2(cx + s * 0.24, cy + s * 0.14), s * 0.08, s * 0.10, pink)
			_draw_plush_ellipse(Vector2(cx - s * 0.13, cy + s * 0.34), s * 0.085, s * 0.07, snout_col)
			_draw_plush_ellipse(Vector2(cx + s * 0.13, cy + s * 0.34), s * 0.085, s * 0.07, snout_col)
			# Head + stitched button snout
			_draw_plush_ellipse(Vector2(cx, cy - s * 0.08), s * 0.27, s * 0.24, pink)
			_draw_cheek(Vector2(cx - s * 0.17, cy - s * 0.03), s * 0.055)
			_draw_cheek(Vector2(cx + s * 0.17, cy - s * 0.03), s * 0.055)
			_draw_bead_eye(Vector2(cx - s * 0.11, cy - s * 0.12), s * 0.036)
			_draw_bead_eye(Vector2(cx + s * 0.11, cy - s * 0.12), s * 0.036)
			_draw_plush_ellipse(Vector2(cx, cy - s * 0.035), s * 0.095, s * 0.068, snout_col, true)
			_fill_ellipse(Vector2(cx - s * 0.032, cy - s * 0.035), s * 0.015, s * 0.024, Color("#6b3042"))
			_fill_ellipse(Vector2(cx + s * 0.032, cy - s * 0.035), s * 0.015, s * 0.024, Color("#6b3042"))
			_draw_stitched_smile(Vector2(cx, cy + s * 0.05), s * 0.05)

		else: # Baby Shark!
			var blue := Color("#78c2eb")
			var cream := Color("#fbf5ea")
			# Top dorsal fin + wagging tail
			var dorsal := PackedVector2Array([
				Vector2(cx - s * 0.08, cy - s * 0.22),
				Vector2(cx + s * 0.02, cy - s * 0.40 + wag * 0.2),
				Vector2(cx + s * 0.11, cy - s * 0.20),
			])
			draw_colored_polygon(dorsal, blue.darkened(0.06))
			# Side flapping plush fins
			_draw_plush_ellipse(Vector2(cx - s * 0.30, cy + s * 0.09 + wag * 0.45), s * 0.12, s * 0.065, blue.darkened(0.04))
			_draw_plush_ellipse(Vector2(cx + s * 0.30, cy + s * 0.09 - wag * 0.45), s * 0.12, s * 0.065, blue.darkened(0.04))
			# Chubby egg-shaped plush body
			_draw_plush_ellipse(Vector2(cx, cy + s * 0.05), s * 0.30, s * 0.31, blue)
			# Soft stitched cream tummy
			_draw_plush_ellipse(Vector2(cx, cy + s * 0.15), s * 0.20, s * 0.18, cream, true)
			# Rosy cheeks + shiny bead eyes + friendly smile
			_draw_cheek(Vector2(cx - s * 0.17, cy - s * 0.02), s * 0.055)
			_draw_cheek(Vector2(cx + s * 0.17, cy - s * 0.02), s * 0.055)
			_draw_bead_eye(Vector2(cx - s * 0.12, cy - s * 0.09), s * 0.038)
			_draw_bead_eye(Vector2(cx + s * 0.12, cy - s * 0.09), s * 0.038)
			_draw_stitched_smile(Vector2(cx, cy + s * 0.01), s * 0.075)


# Interactive Tap-to-Open Handcrafted Wool-Felt Gift Box for Celebration Screen!
class FeltGiftBox extends Control:
	signal opened

	var _time: float = 0.0
	var _is_opened: bool = false
	var _shake: float = 0.0
	var _btn: Button

	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()
		_btn = Button.new()
		_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_btn.flat = true
		_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_btn.pressed.connect(_on_tap)
		add_child(_btn)

	func _on_tap() -> void:
		if _is_opened:
			return
		_is_opened = true
		pivot_offset = size * 0.5
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2(1.22, 0.78), 0.12).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(self, "scale", Vector2(0.82, 1.30), 0.12).set_trans(Tween.TRANS_BACK)
		tw.tween_property(self, "scale", Vector2(1.45, 1.45), 0.15)
		tw.parallel().tween_property(self, "modulate:a", 0.0, 0.15)
		tw.finished.connect(func(): opened.emit())

	func _process(delta: float) -> void:
		if _is_opened:
			return
		_time += delta
		pivot_offset = size * 0.5
		# Exciting rhythmic anticipation wiggle!
		var cycle := fmod(_time, 1.6)
		if cycle < 0.55:
			rotation_degrees = sin(cycle * 24.0) * 7.5
			scale = Vector2(1.0 + sin(cycle * 12.0) * 0.06, 1.0 - sin(cycle * 12.0) * 0.05)
		else:
			rotation_degrees = 0.0
			scale = Vector2(1.0 + sin(_time * 3.0) * 0.03, 1.0 - sin(_time * 3.0) * 0.03)
		queue_redraw()

	func _draw() -> void:
		var s := minf(size.x, size.y)
		var cx := size.x * 0.5
		var cy := size.y * 0.56
		var red := Color("#ef6f6c")
		var red_lid := Color("#f5857e")
		var gold := Color("#ffd55a")
		var stitch := Color("#fff3d6")

		# Glowing golden aura behind gift box
		var pulse := 0.55 + 0.45 * sin(_time * 4.5)
		draw_circle(Vector2(cx, cy - s * 0.04), s * 0.44, Color(1.0, 0.88, 0.42, 0.24 * pulse))
		draw_circle(Vector2(cx, cy - s * 0.04), s * 0.34, Color(1.0, 0.94, 0.65, 0.28 * pulse))

		# Ground shadow
		var sh_pts := PackedVector2Array()
		for i in range(24):
			var a := TAU * float(i) / 24.0
			sh_pts.append(Vector2(cx + cos(a) * s * 0.34, cy + s * 0.30 + sin(a) * s * 0.07))
		draw_colored_polygon(sh_pts, Color(0.24, 0.16, 0.12, 0.20))

		# Plush box base
		var box := Rect2(cx - s * 0.28, cy - s * 0.14, s * 0.56, s * 0.42)
		draw_rect(box, red, true)
		draw_rect(Rect2(box.position + Vector2(6, 6), box.size - Vector2(12, 12)), stitch, false, 2.2)

		# Vertical golden wool ribbon
		draw_rect(Rect2(cx - s * 0.065, cy - s * 0.24, s * 0.13, s * 0.52), gold, true)
		# Horizontal golden wool ribbon
		draw_rect(Rect2(cx - s * 0.28, cy + s * 0.02, s * 0.56, s * 0.10), gold, true)

		# Puffy overhanging felt lid
		var lid := Rect2(cx - s * 0.31, cy - s * 0.26, s * 0.62, s * 0.15)
		draw_rect(lid, red_lid, true)
		draw_rect(Rect2(cx - s * 0.07, cy - s * 0.26, s * 0.14, s * 0.15), gold.lightened(0.08), true)
		draw_rect(Rect2(lid.position + Vector2(5, 5), lid.size - Vector2(10, 10)), stitch, false, 2.0)

		# Big fluffy golden plush bow loops on top
		var bow_y := cy - s * 0.30
		for side in [-1.0, 1.0]:
			var bc := Vector2(cx + side * s * 0.12, bow_y)
			var pts := PackedVector2Array()
			for i in range(24):
				var a := TAU * float(i) / 24.0
				pts.append(bc + Vector2(cos(a) * s * 0.12, sin(a) * s * 0.075))
			draw_colored_polygon(pts, gold)
			draw_circle(bc + Vector2(-side * 2.0, -2.0), s * 0.035, gold.darkened(0.18))
		draw_circle(Vector2(cx, bow_y + s * 0.015), s * 0.058, gold.lightened(0.15))
