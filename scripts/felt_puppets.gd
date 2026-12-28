class_name FeltPuppets
extends RefCounted

# Living Wool-Felt Buddy Puppet (supports both cutout needle-felt PNGs AND procedural plush-shaded Godot puppets)
# Plus interactive Tap-to-Open Wool-Felt Gift Box!

const PHOTO_BUDDIES := {
	"bunny": "res://assets/felt/buddies/bunny.png",
	"cat": "res://assets/felt/buddies/cat.png",
	"dog": "res://assets/felt/buddies/dog.png",
	"dino": "res://assets/felt/buddies/axolotl.png",
	"bear": "res://assets/felt/buddies/bear.png",
	"pig": "res://assets/felt/buddies/pig.png",
	"shark": "res://assets/felt/buddies/shark.png",
}

static var _plush_mat_cache: ShaderMaterial = null
static var _contact_shadow_shader: Shader = null

static func get_plush_mat() -> ShaderMaterial:
	if _plush_mat_cache == null:
		var sh := load("res://shaders/felt_plush.gdshader") as Shader
		if sh:
			_plush_mat_cache = ShaderMaterial.new()
			_plush_mat_cache.shader = sh
	return _plush_mat_cache

static func get_contact_shadow_shader() -> Shader:
	if _contact_shadow_shader == null:
		_contact_shadow_shader = load("res://shaders/felt_contact_shadow.gdshader") as Shader
	return _contact_shadow_shader


class FeltBuddy extends Control:
	signal tapped

	var animal_id: String = "bunny"
	var feeling: String = "happy"
	var show_ground_shadow: bool = true
	var interactive: bool = true

	var _time: float = 0.0
	var _phase: float = 0.0
	var _blink_timer: float = 2.6
	var _blink_amount: float = 0.0
	var _quirk_timer: float = 4.5
	var _jump_offset: float = 0.0
	var _squash := Vector2.ONE
	var _tilt_deg: float = 0.0
	var _look_offset := Vector2.ZERO
	var _shadow_node: GroundShadow
	var _drop_halo: BuddyCatchHalo
	var _body_pivot: Control
	var _photo_rect: TextureRect
	var _procedural_node: ProceduralFeltAnimal
	var _emotion_fx: EmotionOverlay
	var _touch_fx: TouchLovePuff
	var _permanent_outfit_slot: Control
	var _outfit_nodes: Dictionary = {} # slot_key -> {"node": TextureRect, "acc_id": String}
	var _wearable_slot: Control
	var _excited: bool = false
	var _dance_mode: bool = false
	var _hovered: bool = false
	var _confused_timer: float = 0.0
	var _hit_btn: Button
	var surface_tone: String = "wood"

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_phase = randf() * TAU
		_blink_timer = randf_range(1.8, 4.2)
		_quirk_timer = randf_range(4.0, 8.5)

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

		_permanent_outfit_slot = Control.new()
		_permanent_outfit_slot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_permanent_outfit_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_body_pivot.add_child(_permanent_outfit_slot)

		_wearable_slot = Control.new()
		_wearable_slot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_wearable_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_body_pivot.add_child(_wearable_slot)

		_touch_fx = TouchLovePuff.new()
		_touch_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_touch_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_touch_fx)

		_hit_btn = Button.new()
		_hit_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_hit_btn.flat = true
		_hit_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_hit_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_hit_btn.mouse_entered.connect(func():
			_hovered = true
			var tw := create_tween()
			tw.tween_property(self, "_squash", Vector2(1.06, 0.95), 0.10).set_trans(Tween.TRANS_SINE)
			tw.tween_property(self, "_squash", Vector2(1.03, 1.03), 0.14).set_trans(Tween.TRANS_BACK)
		)
		_hit_btn.mouse_exited.connect(func():
			_hovered = false
			create_tween().tween_property(self, "_squash", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE)
		)
		_hit_btn.pressed.connect(func():
			play_hop()
			if is_instance_valid(_touch_fx):
				_touch_fx.burst(Vector2(size.x * 0.5, size.y * 0.34))
			tapped.emit()
		)
		add_child(_hit_btn)
		resized.connect(_layout_permanent_outfit)

		_apply_setup()

	func setup(p_animal_id: String, p_feeling: String = "happy", p_shadow: bool = true, p_interactive: bool = true, p_surface_tone: String = "wood") -> void:
		animal_id = p_animal_id
		feeling = p_feeling
		show_ground_shadow = p_shadow
		interactive = p_interactive
		surface_tone = p_surface_tone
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
		_shadow_node.set_surface_tone(surface_tone)
		_hit_btn.visible = interactive
		_hit_btn.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
		if PHOTO_BUDDIES.has(animal_id):
			_photo_rect.visible = true
			_procedural_node.visible = false
			_photo_rect.texture = UIFactory.load_tex(PHOTO_BUDDIES[animal_id])
			_shadow_node.configure(0.915, 0.80, 0.25)
		else:
			_photo_rect.visible = false
			_procedural_node.visible = true
			_procedural_node.animal_id = animal_id
			_procedural_node.feeling = feeling
			_procedural_node.queue_redraw()
			_shadow_node.configure(0.885, 0.78, 0.24)
		_emotion_fx.feeling = feeling
		apply_outfit(GameState.get_buddy_outfit(animal_id), false)

	func apply_outfit(outfit: Dictionary, animate: bool = false) -> void:
		if not is_instance_valid(_permanent_outfit_slot):
			return
		for ch in _permanent_outfit_slot.get_children():
			ch.queue_free()
		_outfit_nodes.clear()
		if outfit.is_empty():
			return
		# Draw order: neck -> face -> head so hats sit neatly on top!
		for slot_k in ["neck", "face", "head"]:
			var acc_id: String = str(outfit.get(slot_k, ""))
			if acc_id == "":
				continue
			var acc := GameData.get_accessory(acc_id)
			if acc.is_empty():
				continue
			var tex_node := UIFactory.make_tex_rect(str(acc.get("src", "")), Vector2(48, 48), true)
			tex_node.name = "Outfit_" + slot_k + "_" + acc_id
			tex_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_permanent_outfit_slot.add_child(tex_node)
			_outfit_nodes[slot_k] = {"node": tex_node, "acc_id": acc_id}
			if animate:
				tex_node.scale = Vector2(0.25, 0.25)
				tex_node.create_tween().tween_property(tex_node, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_layout_permanent_outfit()

	func _layout_permanent_outfit() -> void:
		if _outfit_nodes.is_empty():
			return
		var w := size.x if size.x > 16.0 else custom_minimum_size.x
		var h := size.y if size.y > 16.0 else custom_minimum_size.y
		if w < 16.0:
			w = 120.0
		if h < 16.0:
			h = 120.0
		var base := minf(w, h)
		for slot_k in _outfit_nodes:
			var rec: Dictionary = _outfit_nodes[slot_k]
			var node := rec.get("node", null) as Control
			var acc_id: String = str(rec.get("acc_id", ""))
			if not is_instance_valid(node):
				continue
			var norm_pos := Vector2(0.50, 0.14)
			var sz_frac := 0.40
			var rot_deg := 0.0
			match acc_id:
				"acc_hat":
					norm_pos = Vector2(0.50, 0.13); sz_frac = 0.44; rot_deg = -4.0
				"acc_cap":
					norm_pos = Vector2(0.50, 0.15); sz_frac = 0.42; rot_deg = -5.0
				"acc_star":
					norm_pos = Vector2(0.50, 0.13); sz_frac = 0.36; rot_deg = 0.0
				"acc_rainbow":
					norm_pos = Vector2(0.50, 0.12); sz_frac = 0.44; rot_deg = 0.0
				"acc_flower":
					norm_pos = Vector2(0.68, 0.21); sz_frac = 0.30; rot_deg = 12.0
				"acc_glasses":
					norm_pos = Vector2(0.50, 0.39); sz_frac = 0.40; rot_deg = 0.0
				"acc_heart":
					norm_pos = Vector2(0.67, 0.45); sz_frac = 0.24; rot_deg = 10.0
				"acc_scarf":
					norm_pos = Vector2(0.50, 0.61); sz_frac = 0.44; rot_deg = 0.0
				"acc_tie":
					norm_pos = Vector2(0.50, 0.66); sz_frac = 0.34; rot_deg = 0.0
				"acc_gift":
					norm_pos = Vector2(0.50, 0.62); sz_frac = 0.34; rot_deg = 0.0
			var psz := maxf(24.0, base * sz_frac)
			node.custom_minimum_size = Vector2(psz, psz)
			node.size = Vector2(psz, psz)
			node.pivot_offset = Vector2(psz * 0.5, psz * 0.5)
			node.position = Vector2(w * norm_pos.x - psz * 0.5, h * norm_pos.y - psz * 0.5)
			node.rotation_degrees = rot_deg

	func get_equipped_slot_count() -> int:
		return _outfit_nodes.size()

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
				# 3 adorable rhythmic chomp-chomp-chomp bites + happy tummy hop!
				for _i in range(3):
					tw.tween_property(self, "_squash", Vector2(1.18, 0.84), 0.11).set_trans(Tween.TRANS_QUAD)
					tw.parallel().tween_property(self, "_tilt_deg", 6.0, 0.11)
					tw.tween_property(self, "_squash", Vector2(0.92, 1.12), 0.14).set_trans(Tween.TRANS_BACK)
					tw.parallel().tween_property(self, "_tilt_deg", -4.0, 0.14)
				tw.tween_property(self, "_jump_offset", -30.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(self, "_tilt_deg", 0.0, 0.16)
				tw.tween_property(self, "_jump_offset", 0.0, 0.24).set_trans(Tween.TRANS_BOUNCE)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.20)
			"drink":
				# 3 cozy sipping tilts + refreshed happy stretch!
				for _i in range(3):
					tw.tween_property(self, "_tilt_deg", -10.0, 0.13).set_trans(Tween.TRANS_SINE)
					tw.parallel().tween_property(self, "_squash", Vector2(0.94, 1.09), 0.13)
					tw.tween_property(self, "_tilt_deg", 2.0, 0.14).set_trans(Tween.TRANS_SINE)
					tw.parallel().tween_property(self, "_squash", Vector2(1.07, 0.94), 0.14)
				tw.tween_property(self, "_jump_offset", -24.0, 0.16).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(self, "_tilt_deg", 0.0, 0.14)
				tw.tween_property(self, "_jump_offset", 0.0, 0.22).set_trans(Tween.TRANS_BOUNCE)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.18)
			"wash":
				# Ticklish bubbly scrub giggle-wiggle!
				for i in range(4):
					var dir := 1.0 if i % 2 == 0 else -1.0
					tw.tween_property(self, "_tilt_deg", dir * 11.0, 0.11).set_trans(Tween.TRANS_SINE)
					tw.parallel().tween_property(self, "_squash", Vector2(1.10, 0.92), 0.11)
				tw.tween_property(self, "_jump_offset", -26.0, 0.16).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(self, "_tilt_deg", 0.0, 0.14)
				tw.tween_property(self, "_jump_offset", 0.0, 0.22).set_trans(Tween.TRANS_BOUNCE)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.18)
			"hug":
				# Warm cozy cuddle sway
				tw.tween_property(self, "_squash", Vector2(1.16, 0.88), 0.18)
				tw.parallel().tween_property(self, "_tilt_deg", 10.0, 0.22)
				tw.tween_property(self, "_tilt_deg", -10.0, 0.26)
				tw.tween_property(self, "_tilt_deg", 7.0, 0.22)
				tw.tween_property(self, "_tilt_deg", 0.0, 0.20)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.22)
			"sleep":
				# Soft sleepy nod
				tw.tween_property(self, "_squash", Vector2(1.08, 0.90), 0.42).set_trans(Tween.TRANS_SINE)
				tw.tween_property(self, "_tilt_deg", 6.0, 0.36).set_trans(Tween.TRANS_SINE)
				tw.tween_property(self, "_squash", Vector2.ONE, 0.42).set_trans(Tween.TRANS_SINE)
				tw.parallel().tween_property(self, "_tilt_deg", 0.0, 0.36).set_trans(Tween.TRANS_SINE)
			_:
				# Joyful big hop + playful wiggle!
				tw.tween_property(self, "_squash", Vector2(1.18, 0.84), 0.10)
				tw.tween_property(self, "_jump_offset", -38.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(self, "_tilt_deg", 11.0, 0.18)
				tw.parallel().tween_property(self, "_squash", Vector2(0.90, 1.16), 0.18)
				tw.tween_property(self, "_tilt_deg", -11.0, 0.18)
				tw.tween_property(self, "_jump_offset", 0.0, 0.26).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
				tw.parallel().tween_property(self, "_tilt_deg", 0.0, 0.20)
				tw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.22)

	func _process(delta: float) -> void:
		_time += delta
		var pt := _time + _phase
		# Natural blinking rhythm only needed for procedural puppets
		if is_instance_valid(_procedural_node) and _procedural_node.visible:
			_blink_timer -= delta
			if _blink_timer <= 0.0:
				_blink_timer = randf_range(2.4, 4.6)
				var btw := create_tween()
				btw.tween_property(self, "_blink_amount", 1.0, 0.07)
				btw.tween_property(self, "_blink_amount", 0.0, 0.09)

		# Spontaneous cozy idle quirk (happy tiny wiggle / ear-perk so buddies feel truly alive!)
		_quirk_timer -= delta
		if _quirk_timer <= 0.0 and not _dance_mode and not _excited and _confused_timer <= 0.0 and absf(_jump_offset) < 1.0:
			_quirk_timer = randf_range(5.0, 9.5)
			var qtw := create_tween()
			var dir := 1.0 if randf() > 0.5 else -1.0
			qtw.tween_property(self, "_tilt_deg", dir * 5.5, 0.16).set_trans(Tween.TRANS_SINE)
			qtw.parallel().tween_property(self, "_squash", Vector2(1.05, 0.96), 0.14)
			qtw.tween_property(self, "_tilt_deg", -dir * 3.5, 0.18).set_trans(Tween.TRANS_SINE)
			qtw.tween_property(self, "_tilt_deg", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
			qtw.parallel().tween_property(self, "_squash", Vector2.ONE, 0.18)

		# Organic dual-harmonic breathing + gentle sway + dance party rhythm + excited drag anticipation!
		var breath_spd := 7.2 if _dance_mode else (5.8 if _excited else (1.35 if feeling == "sleepy" else 2.25))
		var breath := sin(pt * breath_spd) * 0.78 + sin(pt * breath_spd * 2.0 + 0.7) * 0.22
		var amp := 0.075 if _dance_mode else (0.055 if _excited else 0.028)
		var sx := (1.0 + breath * amp) * _squash.x
		var sy := (1.0 - breath * amp) * _squash.y
		var sway := sin(pt * (5.2 if _dance_mode else 1.35)) * (9.5 if _dance_mode else 2.6)
		var dance_hop := -absf(sin(pt * 4.8)) * 18.0 if _dance_mode else (-absf(sin(pt * 6.5)) * 7.0 if _excited else 0.0)
		if feeling == "scared":
			sway += sin(_time * 28.0) * 1.8
		elif feeling == "hungry":
			sway += sin(pt * 4.2) * 2.6

		_body_pivot.pivot_offset = Vector2(size.x * 0.5, size.y * 0.89)
		_body_pivot.scale = Vector2(sx, sy)
		_body_pivot.position = Vector2(0, _jump_offset + dance_hop)
		_body_pivot.rotation_degrees = _tilt_deg + sway

		if is_instance_valid(_shadow_node):
			var total_lift := clampf(-(_jump_offset + dance_hop) / 46.0, 0.0, 1.0)
			var h_ratio := clampf(sx * (1.0 - total_lift * 0.18), 0.62, 1.18)
			_shadow_node.set_dynamic(h_ratio, total_lift)

		if _procedural_node.visible:
			_procedural_node.anim_time = pt
			_procedural_node.blink = _blink_amount
			_procedural_node.look = _look_offset
			_procedural_node.queue_redraw()

		_emotion_fx.anim_time = pt
		var was_confused := _confused_timer > 0.0
		if _confused_timer > 0.0:
			_confused_timer -= delta
			if _confused_timer <= 0.0:
				_emotion_fx.show_confused = false
		if feeling != "happy" or _emotion_fx.show_confused or was_confused:
			_emotion_fx.queue_redraw()
		if is_instance_valid(_drop_halo) and (_drop_halo.active or _drop_halo._strength > 0.01):
			_drop_halo.anim_time = _time
			_drop_halo.queue_redraw()


class BuddyCatchHalo extends Control:
	var active: bool = false
	var anim_time: float = 0.0
	var _strength: float = 0.0

	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()

	func _process(delta: float) -> void:
		var target := 1.0 if active else 0.0
		if absf(_strength - target) > 0.005:
			_strength = lerpf(_strength, target, clampf(delta * 9.0, 0.0, 1.0))
			queue_redraw()

	func _draw_rounded_star_puff(c: Vector2, r: float, rot_ang: float, fill: Color, rim: Color) -> void:
		if r < 2.4:
			draw_circle(c, maxf(0.8, r), fill)
			return
		var raw := PackedVector2Array()
		for i in range(10):
			var a := rot_ang - PI * 0.5 + TAU * float(i) / 10.0
			var rad := r if i % 2 == 0 else r * 0.52
			raw.append(c + Vector2(cos(a) * rad, sin(a) * rad))
		var pts := UIFactory.ShapeCanvas.round_polygon(raw, r * 0.22, 3)
		var back := UIFactory.ShapeCanvas.offset_polygon(pts, minf(1.8, r * 0.20), c)
		draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(back, Vector2(0, 1.8)), Color(0.28, 0.19, 0.14, 0.20 * _strength))
		draw_colored_polygon(back, rim)
		draw_colored_polygon(pts, fill)
		draw_circle(c + Vector2(-r * 0.16, -r * 0.18), r * 0.28, Color(1.0, 0.99, 0.92, 0.45 * _strength))

	func _draw_pompom_puff(c: Vector2, r: float, fill: Color) -> void:
		draw_circle(c + Vector2(0, 1.8), r * 1.08, Color(0.28, 0.19, 0.14, 0.20 * _strength))
		for i in range(6):
			var a := TAU * float(i) / 6.0
			draw_circle(c + Vector2(cos(a), sin(a)) * (r * 0.34), r * 0.62, fill.darkened(0.06))
		draw_circle(c, r * 0.90, fill)
		draw_circle(c + Vector2(-r * 0.24, -r * 0.26), r * 0.46, Color(1.0, 0.99, 0.94, 0.52 * _strength))

	func _draw() -> void:
		if _strength <= 0.02:
			return
		var center := size * 0.52
		var base_r := minf(size.x, size.y) * 0.48
		var pulse := 1.0 + sin(anim_time * 7.0) * 0.06
		var r := base_r * pulse
		# Soft feathered golden wool glow behind buddy
		draw_circle(center, r * 1.06, Color(1.0, 0.90, 0.45, 0.14 * _strength))
		draw_circle(center, r * 0.88, Color(1.0, 0.92, 0.52, 0.20 * _strength))

		# Rotating chunky stitched wool catch-ring
		var rot := anim_time * 1.2
		var ring_pts := PackedVector2Array()
		for i in range(36):
			var a := rot + TAU * float(i) / 36.0
			ring_pts.append(center + Vector2(cos(a), sin(a)) * (r * 1.06))
		UIFactory.draw_dashed_yarn_loop(self, ring_pts, Color(1.0, 0.79, 0.24, 0.88 * _strength), 9.0, 6.5, 3.6, true)

		# Orbiting soft rounded wool stars & fluffy pom-pom puffs
		for k in range(3):
			var ka := rot * 1.5 + TAU * float(k) / 3.0
			var sp := center + Vector2(cos(ka), sin(ka)) * (r * 1.15)
			if k % 2 == 0:
				_draw_rounded_star_puff(
					sp,
					9.0 * _strength,
					ka * 0.5,
					Color(1.0, 0.86, 0.30, 0.96 * _strength),
					Color(1.0, 0.97, 0.88, 0.92 * _strength)
				)
			else:
				_draw_pompom_puff(sp, 6.8 * _strength, Color(1.0, 0.94, 0.78, 0.95 * _strength))


class GroundShadow extends Control:
	# Soft Warm Dual-Zone Wool-Felt Contact Shadow (Shader-powered with silky fallback)
	var shadow_scale: float = 1.0
	var lift_amount: float = 0.0
	var y_anchor: float = 0.90
	var width_ratio: float = 0.78
	var height_ratio: float = 0.24

	var _core_col: Color = Color(0.35, 0.20, 0.11, 0.44)
	var _pen_col: Color = Color(0.52, 0.33, 0.18, 0.24)
	var _rect: ColorRect
	var _mat: ShaderMaterial

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sh := FeltPuppets.get_contact_shadow_shader()
		if sh:
			_rect = ColorRect.new()
			_rect.color = Color.WHITE
			_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_mat = ShaderMaterial.new()
			_mat.shader = sh
			_mat.set_shader_parameter("core_color", _core_col)
			_mat.set_shader_parameter("penumbra_color", _pen_col)
			_mat.set_shader_parameter("lift_amount", lift_amount)
			_rect.material = _mat
			add_child(_rect)
		resized.connect(_sync_rect)
		call_deferred("_sync_rect")

	func configure(p_y_anchor: float, p_width_ratio: float = 0.78, p_height_ratio: float = 0.24) -> void:
		y_anchor = p_y_anchor
		width_ratio = p_width_ratio
		height_ratio = p_height_ratio
		_sync_rect()

	func set_surface_tone(tone: String) -> void:
		if tone == "grass":
			_core_col = Color(0.24, 0.22, 0.11, 0.44)
			_pen_col = Color(0.38, 0.34, 0.17, 0.25)
		elif tone == "pastel":
			_core_col = Color(0.38, 0.24, 0.15, 0.38)
			_pen_col = Color(0.56, 0.38, 0.24, 0.21)
		else: # warm honey-oak wood / indoor rug
			_core_col = Color(0.34, 0.19, 0.10, 0.44)
			_pen_col = Color(0.52, 0.32, 0.17, 0.24)
		if _mat:
			_mat.set_shader_parameter("core_color", _core_col)
			_mat.set_shader_parameter("penumbra_color", _pen_col)
		else:
			queue_redraw()

	func set_dynamic(p_scale: float, p_lift: float = 0.0) -> void:
		if absf(shadow_scale - p_scale) < 0.025 and absf(lift_amount - p_lift) < 0.025:
			return
		shadow_scale = p_scale
		lift_amount = clampf(p_lift, 0.0, 1.0)
		if _mat:
			_mat.set_shader_parameter("lift_amount", lift_amount)
		_sync_rect()

	func _sync_rect() -> void:
		if not is_instance_valid(_rect):
			queue_redraw()
			return
		var w := size.x * width_ratio * shadow_scale * (1.0 + lift_amount * 0.14)
		var h := size.y * height_ratio * shadow_scale * (1.0 + lift_amount * 0.10)
		var cx := size.x * 0.5
		var cy := size.y * y_anchor + lift_amount * 4.0
		_rect.position = Vector2(cx - w * 0.5, cy - h * 0.5)
		_rect.size = Vector2(maxf(8.0, w), maxf(6.0, h))

	func _draw() -> void:
		if is_instance_valid(_rect):
			return
		# Feathered fallback if shader isn't loaded
		var cx := size.x * 0.5
		var cy := size.y * y_anchor
		var rx := size.x * width_ratio * 0.5 * shadow_scale
		var ry := size.y * height_ratio * 0.5 * shadow_scale
		for layer in range(6):
			var k := 1.0 - float(layer) * 0.14
			var pts := PackedVector2Array()
			for i in range(28):
				var a := TAU * float(i) / 28.0
				pts.append(Vector2(cx + cos(a) * rx * k, cy + sin(a) * ry * k))
			var al := (0.045 + float(layer) * 0.022) * (1.0 - lift_amount * 0.45)
			draw_colored_polygon(pts, Color(_core_col.r, _core_col.g, _core_col.b, al))


class TouchLovePuff extends Control:
	# Soft pastel wool-felt hearts & warm gold twinkle sparkles when tapping a buddy (strictly capped!)
	const MAX_ITEMS := 10
	var _items: Array = []

	func burst(origin: Vector2) -> void:
		var heart_cols := [Color("#ff8fab"), Color("#ffb3c6"), Color("#ff7597")]
		for i in range(6):
			if _items.size() >= MAX_ITEMS:
				_items.pop_front()
			var is_heart := (i < 3)
			var ang := randf_range(-PI * 0.88, -PI * 0.12)
			var spd := randf_range(42.0, 96.0)
			_items.append({
				"heart": is_heart,
				"pos": origin + Vector2(randf_range(-18.0, 18.0), randf_range(-10.0, 10.0)),
				"vel": Vector2(cos(ang), sin(ang)) * spd,
				"life": randf_range(0.58, 0.92),
				"max_life": 0.92,
				"sz": randf_range(7.0, 11.5) if is_heart else randf_range(5.0, 8.5),
				"col": heart_cols[i % heart_cols.size()] if is_heart else Color("#ffe066"),
			})
		queue_redraw()

	func _process(delta: float) -> void:
		if _items.is_empty():
			return
		var keep: Array = []
		for it in _items:
			it["life"] -= delta
			if it["life"] > 0.0:
				it["pos"] += it["vel"] * delta
				it["vel"].y -= 26.0 * delta
				it["vel"].x *= (1.0 - minf(0.8, delta * 2.2))
				keep.append(it)
		_items = keep
		queue_redraw()

	func _draw() -> void:
		for it in _items:
			var t := 1.0 - float(it["life"]) / float(it["max_life"])
			var al := sin(clampf(t, 0.0, 1.0) * PI)
			var col: Color = it["col"]
			col.a = al * 0.92
			var pos: Vector2 = it["pos"]
			var sz: float = float(it["sz"]) * (0.85 + 0.35 * sin(t * PI))
			if it["heart"]:
				var pts := PackedVector2Array()
				for k in range(18):
					var a := TAU * float(k) / 18.0
					var hx := 16.0 * pow(sin(a), 3.0)
					var hy := -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
					pts.append(pos + Vector2(hx, hy) * (sz / 16.0))
				draw_colored_polygon(pts, col)
			else:
				var pts := PackedVector2Array()
				for k in range(8):
					var a := -PI * 0.5 + TAU * float(k) / 8.0
					var rr := sz if k % 2 == 0 else sz * 0.40
					pts.append(pos + Vector2(cos(a) * rr, sin(a) * rr))
				draw_colored_polygon(pts, col)


class EmotionOverlay extends Control:
	var feeling: String = "happy"
	var anim_time: float = 0.0
	var show_confused: bool = false

	func _ready() -> void:
		material = FeltPuppets.get_plush_mat()

	func _draw_capsule(a: Vector2, b: Vector2, w: float, col: Color) -> void:
		draw_line(a, b, col, w, true)
		draw_circle(a, w * 0.5, col)
		draw_circle(b, w * 0.5, col)

	func _draw_puffy_cloud(c: Vector2, sc: float, fill: Color, rim: Color, alpha: float = 1.0) -> void:
		var lobes := [
			[Vector2(0.0, -3.5 * sc), 13.5 * sc],
			[Vector2(-10.5 * sc, 2.0 * sc), 10.5 * sc],
			[Vector2(10.5 * sc, 2.0 * sc), 10.5 * sc],
			[Vector2(0.0, 4.5 * sc), 11.5 * sc],
		]
		var sh_col := Color(0.28, 0.19, 0.14, 0.18 * alpha)
		var rim_col := Color(rim.r, rim.g, rim.b, rim.a * alpha)
		var fill_col := Color(fill.r, fill.g, fill.b, fill.a * alpha)
		var hi_col := Color(1.0, 0.995, 0.98, 0.50 * alpha)
		for lb in lobes:
			draw_circle(c + lb[0] + Vector2(0.0, 3.0 * sc), lb[1] + 2.4 * sc, sh_col)
		for lb in lobes:
			draw_circle(c + lb[0] + Vector2(0.0, 1.2 * sc), lb[1] + 2.2 * sc, rim_col)
		for lb in lobes:
			draw_circle(c + lb[0], lb[1], fill_col)
		draw_circle(c + Vector2(-4.0 * sc, -5.0 * sc), 7.0 * sc, hi_col)
		# Soft stitched inner cloud seam
		var st_pts := PackedVector2Array()
		for i in range(18):
			var a := TAU * float(i) / 18.0
			st_pts.append(c + Vector2(cos(a) * 14.0 * sc, sin(a) * 10.0 * sc))
		UIFactory.draw_dashed_yarn_loop(self, st_pts, Color(rim.r, rim.g, rim.b, 0.55 * alpha), 4.2 * sc, 3.5 * sc, 1.6, true)

	func _draw_teardrop(c: Vector2, sz: float, fill: Color, rim: Color, alpha: float = 1.0) -> void:
		var raw := PackedVector2Array([
			c + Vector2(0.0, -sz * 1.15),
			c + Vector2(sz * 0.85, sz * 0.15),
			c + Vector2(sz * 0.58, sz * 0.92),
			c + Vector2(0.0, sz * 1.08),
			c + Vector2(-sz * 0.58, sz * 0.92),
			c + Vector2(-sz * 0.85, sz * 0.15),
		])
		var pts := UIFactory.ShapeCanvas.round_polygon(raw, sz * 0.42, 4)
		var back := UIFactory.ShapeCanvas.offset_polygon(pts, 2.2, c)
		draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(back, Vector2(0, 2.0)), Color(0.24, 0.18, 0.14, 0.18 * alpha))
		draw_colored_polygon(back, Color(rim.r, rim.g, rim.b, rim.a * alpha))
		draw_colored_polygon(pts, Color(fill.r, fill.g, fill.b, fill.a * alpha))
		draw_circle(c + Vector2(-sz * 0.24, -sz * 0.05), sz * 0.28, Color(1.0, 1.0, 1.0, 0.65 * alpha))

	func _draw_felt_z(c: Vector2, sz: float, fill: Color, rim: Color, alpha: float) -> void:
		var tl := c + Vector2(-sz * 0.52, -sz * 0.55)
		var tr := c + Vector2(sz * 0.52, -sz * 0.55)
		var bl := c + Vector2(-sz * 0.52, sz * 0.55)
		var br := c + Vector2(sz * 0.52, sz * 0.55)
		var w := maxf(3.2, sz * 0.26)
		var sh_col := Color(0.26, 0.18, 0.14, 0.18 * alpha)
		var rim_col := Color(rim.r, rim.g, rim.b, alpha)
		var fill_col := Color(fill.r, fill.g, fill.b, alpha)
		for seg in [[tl, tr], [tr, bl], [bl, br]]:
			_draw_capsule(seg[0] + Vector2(0, 1.8), seg[1] + Vector2(0, 1.8), w + 2.8, sh_col)
		for seg in [[tl, tr], [tr, bl], [bl, br]]:
			_draw_capsule(seg[0], seg[1], w + 3.2, rim_col)
		for seg in [[tl, tr], [tr, bl], [bl, br]]:
			_draw_capsule(seg[0], seg[1], w, fill_col)
		_draw_capsule(tl + Vector2(0, -0.8), tr + Vector2(0, -0.8), w * 0.34, Color(1, 1, 1, 0.45 * alpha))

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if show_confused:
			# Puffy stitched wool-felt thought cloud + rounded felt '?' puff!
			var bob := sin(anim_time * 9.0) * 5.0
			var c := Vector2(w * 0.79, h * 0.16 + bob)
			_draw_puffy_cloud(c, 1.15, Color("#fff7e8"), Color("#f2a65a"))
			# Trailing cloud puffs toward Buddy
			for puff in [[c + Vector2(-15.0, 19.0), 6.2], [c + Vector2(-24.0, 29.0), 3.8]]:
				var pc: Vector2 = puff[0]
				var pr: float = puff[1]
				draw_circle(pc + Vector2(0, 1.5), pr + 1.8, Color("#f2a65a"))
				draw_circle(pc, pr, Color("#fff7e8"))
			# Soft rounded felt '?' curve + dot (zero fallback font!)
			var q_col := Color("#e07246")
			var q_hi := Color("#f5a67e")
			var arc_pts := PackedVector2Array()
			for i in range(13):
				var a := lerpf(-PI * 0.92, PI * 0.38, float(i) / 12.0)
				arc_pts.append(c + Vector2(0.0, -4.2) + Vector2(cos(a) * 6.2, sin(a) * 5.8))
			arc_pts.append(c + Vector2(0.0, 4.5))
			for i in range(arc_pts.size() - 1):
				_draw_capsule(arc_pts[i], arc_pts[i + 1], 4.2, q_col)
			_draw_capsule(arc_pts[1], arc_pts[4], 1.6, q_hi)
			draw_circle(c + Vector2(0.0, 10.2), 2.6, q_col)
			return
		if feeling == "happy":
			return
		if feeling == "sleepy":
			# Floating cozy stitched wool-felt Zzz puffs (zero fallback font!)
			for i in range(3):
				var ph := fmod(anim_time * 0.55 + float(i) * 0.33, 1.0)
				var pos := Vector2(w * 0.72 + sin(ph * 5.0) * 8.0 + float(i) * 11.0, h * (0.34 - ph * 0.28))
				var al := sin(ph * PI)
				var sz := 12.0 + float(i) * 4.0
				_draw_puffy_cloud(pos, 0.78 + float(i) * 0.16, Color("#f7f2ff"), Color("#b8a8e8"), al * 0.90)
				_draw_felt_z(pos, sz, Color("#7363b8"), Color("#fff8f0"), al * 0.95)
		elif feeling == "love":
			# Floating puffy rosy felt hearts
			for i in range(3):
				var ph := fmod(anim_time * 0.65 + float(i) * 0.34, 1.0)
				var cx := w * (0.24 + float(i) * 0.26) + sin(anim_time * 2.5 + float(i)) * 6.0
				var cy := h * (0.28 - ph * 0.24)
				var al := sin(ph * PI)
				_draw_mini_heart(Vector2(cx, cy), 9.0 + float(i % 2) * 3.0, Color(1.0, 0.45, 0.62, al * 0.95))
		elif feeling == "sad":
			# Soft glistening pastel blue wool-felt teardrop cushion
			var ph := fmod(anim_time * 0.9, 1.0)
			var pos := Vector2(w * 0.66, h * (0.44 + ph * 0.12))
			var al := 1.0 - ph * 0.45
			_draw_teardrop(pos, 6.8, Color("#73c6ff"), Color("#fff8f0"), al)
		elif feeling == "thirsty":
			var bob := sin(anim_time * 3.5) * 4.0
			var pos := Vector2(w * 0.80, h * 0.24 + bob)
			_draw_puffy_cloud(pos, 0.85, Color("#f4fbff"), Color("#8acaf5"))
			_draw_teardrop(pos, 7.6, Color("#68beff"), Color("#ffffff"), 0.95)
		elif feeling == "hungry":
			# Cute stitched thought puff with warm strawberry/apricot felt berry inside
			var bob := sin(anim_time * 3.2) * 4.0
			var pos := Vector2(w * 0.80, h * 0.22 + bob)
			_draw_puffy_cloud(pos, 1.02, Color("#fff7e8"), Color("#e8b88a"))
			_draw_mini_heart(pos + Vector2(0.0, 1.0), 7.5, Color("#ff8a6b"))
		elif feeling == "surprised":
			var bob := sin(anim_time * 6.0) * 3.0
			var pos := Vector2(w * 0.81, h * 0.18 + bob)
			_draw_puffy_cloud(pos, 0.92, Color("#fff8e6"), Color("#f2a649"))
			_draw_capsule(pos + Vector2(0, -8.5), pos + Vector2(0, 1.5), 5.6, Color("#eb8334"))
			_draw_capsule(pos + Vector2(-0.8, -8.0), pos + Vector2(-0.8, 0.0), 2.0, Color("#ffc880"))
			draw_circle(pos + Vector2(0, 8.2), 3.2, Color("#eb8334"))

	func _draw_mini_heart(c: Vector2, r: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(28):
			var t := TAU * float(i) / 28.0
			var hx := 16.0 * pow(sin(t), 3.0)
			var hy := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
			pts.append(c + Vector2(hx, hy) * (r / 16.0))
		var back := UIFactory.ShapeCanvas.offset_polygon(pts, 2.0, c)
		draw_colored_polygon(UIFactory.ShapeCanvas.shift_polygon(back, Vector2(0, 1.8)), Color(0.28, 0.19, 0.14, 0.16 * col.a))
		draw_colored_polygon(back, Color(1.0, 0.96, 0.94, col.a * 0.92))
		draw_colored_polygon(pts, col)
		draw_circle(c + Vector2(-r * 0.28, -r * 0.22), r * 0.26, Color(1.0, 0.96, 0.98, 0.45 * col.a))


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
	var _hovered: bool = false
	var _shadow: GroundShadow
	var _photo: TextureRect
	var _btn: Button

	func _ready() -> void:
		_shadow = GroundShadow.new()
		_shadow.show_behind_parent = true
		_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_shadow.configure(0.89, 0.80, 0.24)
		_shadow.set_surface_tone("grass")
		add_child(_shadow)

		var tex := UIFactory.load_tex("res://assets/felt/landmarks/gift_box.png")
		if tex:
			_photo = TextureRect.new()
			_photo.texture = tex
			_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_photo.offset_left = 8
			_photo.offset_right = -8
			_photo.offset_top = 4
			_photo.offset_bottom = -8
			_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_photo)

		_btn = Button.new()
		_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_btn.flat = true
		_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_btn.mouse_entered.connect(func(): _hovered = true)
		_btn.mouse_exited.connect(func(): _hovered = false)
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
		var h_boost := 1.06 if _hovered else 1.0
		var cycle := fmod(_time, 1.6)
		if cycle < 0.55:
			rotation_degrees = sin(cycle * 24.0) * 7.5
			scale = Vector2(1.0 + sin(cycle * 12.0) * 0.06, 1.0 - sin(cycle * 12.0) * 0.05) * h_boost
		else:
			rotation_degrees = 0.0
			scale = Vector2(1.0 + sin(_time * 3.0) * 0.03, 1.0 - sin(_time * 3.0) * 0.03) * h_boost
		if is_instance_valid(_shadow):
			_shadow.set_dynamic(scale.x / h_boost, 0.12 if _hovered else 0.0)
		queue_redraw()

	func _draw() -> void:
		var s := minf(size.x, size.y)
		var cx := size.x * 0.5
		var cy := size.y * 0.52
		# Glowing warm golden aura radiating behind the real needle-felted gift box plush
		var pulse := 0.55 + 0.45 * sin(_time * 4.5)
		draw_circle(Vector2(cx, cy), s * 0.48, Color(1.0, 0.88, 0.42, 0.24 * pulse))
		draw_circle(Vector2(cx, cy), s * 0.36, Color(1.0, 0.94, 0.65, 0.28 * pulse))
