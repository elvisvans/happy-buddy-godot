class_name UIFactory
extends RefCounted

# Handcrafted Wool-Felt Toy UI Factory (puffy 9-patch cushions, chunky yarn seams, felt symbols & shapes)

const COL_BG := Color("#b8e0d2")
const COL_ROOM := Color("#fff6e8")
const COL_CREAM := Color("#fcf4e6")
const COL_INK := Color("#463128")
const COL_INK_SOFT := Color("#74584b")
const COL_PINK := Color("#f9b4c4")
const COL_YELLOW := Color("#fce077")
const COL_ORANGE := Color("#f5a65b")
const COL_BLUE := Color("#a8d7f5")
const COL_GREEN := Color("#a8e3b3")
const COL_GREEN_DEEP := Color("#4ea96b")
const COL_PURPLE := Color("#d7bef5")
const COL_RED_SOFT := Color("#f2969c")
const COL_SHADOW := Color(0.28, 0.19, 0.14, 0.22)

static var _tex_cache: Dictionary = {}
static var _cushion_tex_cache: Dictionary = {}
static var _felt_resolve_cache: Dictionary = {}
static var _fabric_mat: ShaderMaterial = null
static var _applique_shader: Shader = null
static var _plush_item_shader: Shader = null

# Automatically upgrades any SVG item/UI icon to its real photographic needle-felted wool plush PNG!
static func resolve_felt_path(path: String) -> Dictionary:
	if _felt_resolve_cache.has(path):
		return _felt_resolve_cache[path]
	var res := {"path": path, "is_plush": false}
	if path.ends_with(".svg"):
		var candidate := ""
		if path.begins_with("res://assets/items/"):
			candidate = path.replace("res://assets/items/", "res://assets/felt/items/").replace(".svg", ".png")
		elif path.begins_with("res://assets/ui/"):
			candidate = path.replace("res://assets/ui/", "res://assets/felt/ui/").replace(".svg", ".png")
		if candidate != "" and ResourceLoader.exists(candidate):
			res = {"path": candidate, "is_plush": true}
	elif path.begins_with("res://assets/felt/"):
		res = {"path": path, "is_plush": true}
	_felt_resolve_cache[path] = res
	return res

static func make_plush_item_mat() -> ShaderMaterial:
	if _plush_item_shader == null:
		_plush_item_shader = load("res://shaders/felt_plush_item.gdshader") as Shader
	if _plush_item_shader == null:
		return null
	var m := ShaderMaterial.new()
	m.shader = _plush_item_shader
	m.set_shader_parameter("hint_glow", 0.0)
	return m

static func load_tex(path: String) -> Texture2D:
	if path == "":
		return null
	if _tex_cache.has(path):
		return _tex_cache[path]
	if ResourceLoader.exists(path):
		var t = load(path)
		if t is Texture2D:
			_tex_cache[path] = t
			return t
	return null

static func get_fabric_mat() -> ShaderMaterial:
	if _fabric_mat == null:
		var sh := load("res://shaders/felt_fabric.gdshader") as Shader
		if sh:
			_fabric_mat = ShaderMaterial.new()
			_fabric_mat.shader = sh
	return _fabric_mat

static func make_applique_mat(border_px: float = 4.8) -> ShaderMaterial:
	if _applique_shader == null:
		_applique_shader = load("res://shaders/felt_applique.gdshader") as Shader
	if _applique_shader == null:
		return null
	var m := ShaderMaterial.new()
	m.shader = _applique_shader
	m.set_shader_parameter("border_px", border_px)
	m.set_shader_parameter("hint_glow", 0.0)
	return m

static func _sdf_rounded_rect(px: float, py: float, x0: float, y0: float, x1: float, y1: float, r: float) -> float:
	var cx := (x0 + x1) * 0.5
	var cy := (y0 + y1) * 0.5
	var hx := maxf(1.0, (x1 - x0) * 0.5 - r)
	var hy := maxf(1.0, (y1 - y0) * 0.5 - r)
	var qx := absf(px - cx) - hx
	var qy := absf(py - cy) - hy
	var out_d := sqrt(maxf(qx, 0.0) * maxf(qx, 0.0) + maxf(qy, 0.0) * maxf(qy, 0.0))
	var in_d := minf(maxf(qx, qy), 0.0)
	return out_d + in_d - r

static func _get_cushion_texture(
	bg: Color,
	eff_r: int,
	bw: int,
	lip_col: Color,
	sh_y: int,
	lip: int,
	pad_side: int,
	pad_top: int,
	pad_bot: int
) -> ImageTexture:
	var key := "%08x_%08x_%d_%d_%d_%d" % [bg.to_rgba32(), lip_col.to_rgba32(), eff_r, bw, sh_y, lip]
	if _cushion_tex_cache.has(key):
		return _cushion_tex_cache[key]

	var tex_w := (pad_side + eff_r) * 2 + 24
	var tex_h := pad_top + pad_bot + eff_r * 2 + lip + 24
	var img := Image.create(tex_w, tex_h, false, Image.FORMAT_RGBA8)

	var x0 := float(pad_side)
	var x1 := float(tex_w - pad_side)
	var y0 := float(pad_top)
	var y1 := float(tex_h - pad_bot)
	var r_f := float(eff_r)

	var bw_f := float(bw)
	var lip_f := float(lip)
	var inset_x := bw_f * 0.45
	var inset_top := bw_f * 0.45
	var inset_bot := maxf(bw_f * 0.55, lip_f * 0.82)
	var fx0 := x0 + inset_x
	var fx1 := x1 - inset_x
	var fy0 := y0 + inset_top
	var fy1 := maxf(fy0 + 4.0, y1 - inset_bot)
	var fr := maxf(2.0, r_f - inset_x)
	var fh := maxf(1.0, fy1 - fy0)
	var fw := maxf(1.0, fx1 - fx0)
	var dome_scale := maxf(7.0, minf(r_f * 0.85, minf(fw, fh) * 0.38))

	var body_hi := bg.lightened(0.14).lerp(Color(1.0, 0.985, 0.955, bg.a), 0.22)
	var body_lo := bg.darkened(0.09)
	var rim_hi := lip_col.lightened(0.12)
	var rim_lo := lip_col.darkened(0.16)
	var sh_rgb := Color(0.28, 0.19, 0.14)
	var sh_max_a := COL_SHADOW.a * clampf(bg.a + 0.15, 0.0, 1.0)
	var sh_yf := float(sh_y)
	var has_border := (bw > 0 or lip > 0) and lip_col.a > 0.02

	for y in range(tex_h):
		var py := float(y) + 0.5
		var ny_face := clampf((py - fy0) / fh, 0.0, 1.0)
		var ny_outer := clampf((py - y0) / maxf(1.0, y1 - y0), 0.0, 1.0)
		for x in range(tex_w):
			var px := float(x) + 0.5
			var d_outer := _sdf_rounded_rect(px, py, x0, y0, x1, y1, r_f)

			var sh_a := 0.0
			if sh_y > 0:
				var d_sh := _sdf_rounded_rect(px, py - sh_yf * 0.85, x0 + 0.5, y0, x1 - 0.5, y1, r_f)
				if d_sh < 5.5:
					sh_a = (1.0 - clampf((d_sh + 1.2) / 6.7, 0.0, 1.0))
					sh_a = sh_a * sh_a * sh_max_a

			if d_outer > 1.4:
				if sh_a > 0.004:
					img.set_pixel(x, y, Color(sh_rgb.r, sh_rgb.g, sh_rgb.b, sh_a))
				else:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue

			var body_cov := 1.0 - clampf((d_outer + 0.75) / 1.65, 0.0, 1.0)
			var nx_face := clampf((px - fx0) / fw, 0.0, 1.0)

			var col := bg
			if has_border:
				var d_face := _sdf_rounded_rect(px, py, fx0, fy0, fx1, fy1, fr)
				var face_t := 1.0 - clampf((d_face + 0.75) / 1.5, 0.0, 1.0)
				# Rim / lower cushion lip shading
				var rim_col := rim_hi.lerp(lip_col, clampf(ny_outer * 1.15, 0.0, 1.0))
				rim_col = rim_col.lerp(rim_lo, clampf((ny_outer - 0.52) * 2.1, 0.0, 1.0))

				# Stuffed pillow dome shading on the top face
				var edge_t := clampf(-d_face / dome_scale, 0.0, 1.0)
				var dome := sqrt(clampf(edge_t * (2.0 - edge_t), 0.0, 1.0))
				var top_left_glow := clampf(1.0 - (ny_face * 1.35 + nx_face * 0.35), 0.0, 1.0) * (0.35 + 0.65 * dome)
				var seam_crease := clampf((ny_face - 0.68) * 3.1, 0.0, 1.0) * (1.0 - dome * 0.55)
				var face_col := bg.lerp(body_hi, top_left_glow * 0.78)
				face_col = face_col.lerp(body_lo, seam_crease * 0.65)
				# Crisp soft inner wool highlight rim along top curve
				var inner_rim := clampf(1.0 - absf(d_face + 1.4) * 0.55, 0.0, 1.0) * clampf(1.0 - ny_face * 1.9, 0.0, 1.0)
				face_col = face_col.lerp(Color(1.0, 0.99, 0.96, bg.a), inner_rim * 0.28)

				var rim_blend := face_t
				var rim_base := Color(rim_col.r, rim_col.g, rim_col.b, bg.a)
				col = rim_base.lerp(face_col, rim_blend)
			else:
				var edge_t := clampf(-d_outer / dome_scale, 0.0, 1.0)
				var dome := sqrt(clampf(edge_t * (2.0 - edge_t), 0.0, 1.0))
				var top_left_glow := clampf(1.0 - (ny_outer * 1.3 + nx_face * 0.3), 0.0, 1.0) * (0.35 + 0.65 * dome)
				var bot_shade := clampf((ny_outer - 0.65) * 2.8, 0.0, 1.0)
				col = bg.lerp(body_hi, top_left_glow * 0.72).lerp(body_lo, bot_shade * 0.55)

			# Micro organic wool grain baked softly into the cushion surface
			var h := fmod(sin(px * 12.9898 + py * 78.233) * 43758.5453, 1.0)
			if h < 0.0:
				h += 1.0
			var grain := (h - 0.5) * 0.016
			col.r = clampf(col.r + grain, 0.0, 1.0)
			col.g = clampf(col.g + grain, 0.0, 1.0)
			col.b = clampf(col.b + grain, 0.0, 1.0)

			var body_a := bg.a * body_cov
			var out_a := body_a + sh_a * (1.0 - body_a)
			var out_rgb := col
			if out_a > 0.001:
				var w_body := body_a / out_a
				out_rgb = Color(
					col.r * w_body + sh_rgb.r * (1.0 - w_body),
					col.g * w_body + sh_rgb.g * (1.0 - w_body),
					col.b * w_body + sh_rgb.b * (1.0 - w_body),
					out_a
				)
			else:
				out_rgb = Color(0, 0, 0, 0)
			img.set_pixel(x, y, out_rgb)

	var tex := ImageTexture.create_from_image(img)
	_cushion_tex_cache[key] = tex
	return tex

# Fast cached GPU Plush 3D wool-felt cushion StyleBox (zero CPU pixel loops -> instant modal & screen opens on WebGL/iPad!)
static var _stylebox_cache: Dictionary = {}

static func make_box(
	bg: Color,
	radius: int = 26,
	border_width: int = 3,
	border_col: Color = Color(0.32, 0.21, 0.16, 0.16),
	shadow_y: int = 7,
	pad_x: int = 18,
	pad_y: int = 12,
	cushion_lip: int = 5
) -> StyleBox:
	var eff_r := clampi(radius, 3, 28)
	var bw := maxi(0, border_width)
	var lip := clampi(cushion_lip, 0, 10)
	var sh_y := clampi(shadow_y, 0, 12)
	var lip_col := border_col if border_col.a > 0.05 else bg.darkened(0.22)
	var eff_pad_x := maxi(pad_x, 12) if pad_x > 2 else pad_x
	var eff_pad_y := maxi(pad_y, 8) if pad_y > 2 else pad_y

	var key := "%08x_%08x_%d_%d_%d_%d_%d_%d" % [bg.to_rgba32(), lip_col.to_rgba32(), eff_r, bw, sh_y, lip, eff_pad_x, eff_pad_y]
	if _stylebox_cache.has(key):
		return _stylebox_cache[key]

	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = eff_r
	sb.corner_radius_top_right = eff_r
	sb.corner_radius_bottom_left = eff_r
	sb.corner_radius_bottom_right = eff_r
	sb.corner_detail = 8
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.25

	if bw > 0 or lip > 0:
		sb.border_width_left = bw
		sb.border_width_top = bw
		sb.border_width_right = bw
		sb.border_width_bottom = bw + lip
		sb.border_color = lip_col
		sb.border_blend = true

	if sh_y > 0:
		sb.shadow_color = Color(0.28, 0.19, 0.14, COL_SHADOW.a * clampf(bg.a + 0.15, 0.0, 1.0))
		sb.shadow_size = sh_y
		sb.shadow_offset = Vector2(0.0, float(sh_y) * 0.55)

	sb.content_margin_left = eff_pad_x
	sb.content_margin_right = eff_pad_x
	sb.content_margin_top = eff_pad_y
	sb.content_margin_bottom = eff_pad_y + maxi(0, lip - bw)
	_stylebox_cache[key] = sb
	return sb

static func style_button(btn: Button, bg: Color, radius: int = 28, border_col: Color = Color(0, 0, 0, 0), font_size: int = 22, shadow_y: int = 7, add_stitches: bool = true) -> void:
	var lip_col := border_col if border_col.a > 0.12 else bg.darkened(0.22)
	var normal := make_box(bg, radius, 3, lip_col, shadow_y, 18, 12, 6)
	var hover := make_box(bg.lightened(0.05), radius, 3, lip_col, shadow_y + 1, 18, 12, 6)
	var pressed := make_box(bg.darkened(0.04), radius, 3, lip_col, 2, 18, 15, 2)
	var disabled := make_box(bg.lerp(Color(0.92, 0.89, 0.85), 0.42), radius, 3, lip_col.lerp(Color.GRAY, 0.4), 2, 18, 12, 3)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", COL_INK)
	btn.add_theme_color_override("font_hover_color", COL_INK)
	btn.add_theme_color_override("font_pressed_color", COL_INK)
	btn.add_theme_color_override("font_disabled_color", COL_INK_SOFT)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.material = get_fabric_mat()

	# Hand-stitched chunky embroidery seam inside the wool-felt patch!
	if add_stitches:
		var old := btn.get_node_or_null("_StitchedSeam")
		if old:
			old.set("stitch_color", bg.darkened(0.30))
			old.set("corner_radius", maxf(10.0, float(radius) - 8.0))
			old.queue_redraw()
		else:
			var seam := StitchedSeam.new()
			seam.name = "_StitchedSeam"
			seam.stitch_color = bg.darkened(0.30)
			seam.corner_radius = maxf(10.0, float(radius) - 8.0)
			seam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(seam)

static func add_stitch_to_panel(panel: PanelContainer, bg: Color, radius: int = 24) -> void:
	panel.material = get_fabric_mat()
	var old := panel.get_node_or_null("_StitchedSeam")
	if old:
		old.set("stitch_color", bg.darkened(0.26))
		old.set("corner_radius", maxf(10.0, float(radius) - 8.0))
		old.queue_redraw()
		return
	var seam := StitchedSeam.new()
	seam.name = "_StitchedSeam"
	seam.stitch_color = bg.darkened(0.26)
	seam.corner_radius = maxf(10.0, float(radius) - 8.0)
	seam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(seam)

static func style_scroll_container(sc: ScrollContainer) -> void:
	if sc == null:
		return
	var track_box := make_box(Color("#efe2cf"), 10, 2, Color("#d4b48f"), 0, 3, 3, 2)
	var grab_norm := make_box(Color("#e6b67c"), 10, 2, Color("#b8814a"), 2, 3, 3, 3)
	var grab_hover := make_box(Color("#f3c785"), 10, 2, Color("#b8814a"), 2, 3, 3, 3)
	var grab_press := make_box(Color("#d49c5c"), 10, 2, Color("#9e6b38"), 1, 3, 3, 2)
	var empty_sb := StyleBoxEmpty.new()
	var empty_tex := ImageTexture.new()

	var theme := Theme.new()
	for cls in ["HScrollBar", "VScrollBar"]:
		theme.set_stylebox("scroll", cls, track_box)
		theme.set_stylebox("scroll_focus", cls, track_box)
		theme.set_stylebox("grabber", cls, grab_norm)
		theme.set_stylebox("grabber_highlight", cls, grab_hover)
		theme.set_stylebox("grabber_pressed", cls, grab_press)
		theme.set_stylebox("increment", cls, empty_sb)
		theme.set_stylebox("increment_highlight", cls, empty_sb)
		theme.set_stylebox("increment_pressed", cls, empty_sb)
		theme.set_stylebox("decrement", cls, empty_sb)
		theme.set_stylebox("decrement_highlight", cls, empty_sb)
		theme.set_stylebox("decrement_pressed", cls, empty_sb)
		theme.set_icon("increment", cls, empty_tex)
		theme.set_icon("increment_highlight", cls, empty_tex)
		theme.set_icon("decrement", cls, empty_tex)
		theme.set_icon("decrement_highlight", cls, empty_tex)
	sc.theme = theme

	var hbar := sc.get_h_scroll_bar()
	if hbar:
		hbar.custom_minimum_size = Vector2(0, 14)
	var vbar := sc.get_v_scroll_bar()
	if vbar:
		vbar.custom_minimum_size = Vector2(14, 0)

static func make_felt_symbol_icon(kind: String, size_px: int = 28, tint: Color = COL_INK) -> Control:
	var icon_map := {
		"star": "res://assets/felt/ui/star.png",
		"close": "res://assets/felt/ui/close.png",
		"back": "res://assets/felt/ui/back.png",
		"play": "res://assets/felt/ui/play.png",
		"stop": "res://assets/felt/ui/stop.png",
		"arrow": "res://assets/felt/ui/arrow.png",
	}
	if icon_map.has(kind):
		var tex := load_tex(str(icon_map[kind]))
		if tex != null:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.custom_minimum_size = Vector2(size_px, size_px)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.material = make_plush_item_mat()
			if kind == "arrow":
				if tint != Color.WHITE:
					tr.modulate = tint
			elif kind == "star":
				if tint != COL_INK and tint != Color.WHITE:
					tr.modulate = tint
			# Pre-colored cocoa/cream symbols (close, back, play, stop) stay crisp without dark COL_INK modulation!
			return tr
	var sym := FeltSymbolCanvas.new()
	sym.kind = kind
	sym.tint = tint
	sym.custom_minimum_size = Vector2(size_px, size_px)
	sym.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sym.material = FeltPuppets.get_plush_mat()
	return sym

static func make_star_cluster(count: int, star_px: int = 20) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 3)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var star_tex := load_tex("res://assets/felt/ui/star.png")
	for _i in range(maxi(0, count)):
		var tr := TextureRect.new()
		tr.texture = star_tex
		tr.custom_minimum_size = Vector2(star_px, star_px)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tr)
	return hb

static func set_button_felt_icon(btn: Button, kind: String, size_px: int = 26, tint: Color = COL_INK) -> void:
	if btn == null:
		return
	var old := btn.get_node_or_null("_FeltSymIcon")
	if old:
		btn.remove_child(old)
		old.queue_free()
	btn.text = ""
	btn.icon = null
	var holder := CenterContainer.new()
	holder.name = "_FeltSymIcon"
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sym := make_felt_symbol_icon(kind, size_px, tint)
	sym.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(sym)
	btn.add_child(holder)

static func make_pill_button(text: String, bg: Color, icon_path: String = "", font_size: int = 20, min_h: int = 56) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, min_h)
	style_button(b, bg, min_h / 2, Color(0, 0, 0, 0), font_size, 5, true)
	if icon_path != "":
		var resolved := resolve_felt_path(icon_path)
		var tex := load_tex(resolved["path"])
		if tex:
			b.text = text
			b.icon = tex
			b.expand_icon = true
			var ic_sz := clampi(min_h - 18, 24, 38)
			b.add_theme_constant_override("icon_max_width", ic_sz)
			b.add_theme_constant_override("h_separation", 8)
			b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, float(text.length() * font_size) + ic_sz + 48.0)
			return b
	b.text = text
	return b

static func make_icon_circle_button(icon_path: String, fallback_text: String, bg: Color, diameter: int = 62) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(diameter, diameter)
	style_button(b, bg, diameter / 2, Color(0, 0, 0, 0), 26, 5, true)
	if icon_path != "":
		var resolved := resolve_felt_path(icon_path)
		var tex := load_tex(resolved["path"])
		if tex:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			var pad := 8 if resolved["is_plush"] else 13
			tr.offset_left = pad
			tr.offset_right = -pad
			tr.offset_top = pad
			tr.offset_bottom = -pad
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not resolved["is_plush"]:
				tr.material = make_applique_mat(2.2)
			b.add_child(tr)
			return b
	if fallback_text == "×" or fallback_text == "X":
		set_button_felt_icon(b, "close", clampi(int(diameter * 0.46), 18, 30))
		return b
	if fallback_text == "←" or fallback_text == "<":
		set_button_felt_icon(b, "back", clampi(int(diameter * 0.48), 18, 32))
		return b
	if fallback_text == "▶":
		set_button_felt_icon(b, "play", clampi(int(diameter * 0.46), 18, 30))
		return b
	if fallback_text == "■":
		set_button_felt_icon(b, "stop", clampi(int(diameter * 0.44), 18, 28))
		return b
	b.text = fallback_text
	return b

static func make_label(text: String, font_size: int = 24, col: Color = COL_INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER, autowrap: bool = false, soft_outline: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if soft_outline:
		l.add_theme_color_override("font_outline_color", Color(1.0, 0.98, 0.94, 0.95))
		l.add_theme_constant_override("outline_size", 8)
		l.add_theme_color_override("font_shadow_color", Color(0.28, 0.19, 0.14, 0.22))
		l.add_theme_constant_override("shadow_offset_y", 3)
		l.add_theme_constant_override("shadow_offset_x", 0)
	if autowrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func make_tex_rect(path: String, min_size: Vector2, use_applique: bool = false, border_px: float = 4.6) -> TextureRect:
	var resolved := resolve_felt_path(path)
	var tr := TextureRect.new()
	tr.texture = load_tex(resolved["path"])
	tr.custom_minimum_size = min_size
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if resolved["is_plush"]:
		if use_applique:
			tr.material = make_plush_item_mat()
	elif use_applique:
		tr.material = make_applique_mat(border_px)
	return tr

# Build crisp needle-felted wool plush visual for ANY item (Plush PNG, Fluffy Wool Pom-Pom Color, Number+Wool Pom-Poms, Stitched Shape, Letter/Word)
static func make_item_visual(item: Dictionary, size_px: int = 112, border_px: float = 4.8) -> Control:
	var itype: String = item.get("type", "svg")

	if itype == "svg":
		return make_tex_rect(item.get("icon", ""), Vector2(size_px, size_px), true, border_px)

	if itype == "color":
		var pom_tex := load_tex("res://assets/felt/landmarks/pompom_white.png")
		var c: Color = item.get("color", Color.RED)
		if pom_tex:
			var tr := TextureRect.new()
			tr.texture = pom_tex
			tr.custom_minimum_size = Vector2(size_px, size_px)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.modulate = Color("#f7f2e8") if c == Color.WHITE else c.lerp(Color.WHITE, 0.14)
			tr.material = make_plush_item_mat()
			return tr
		var holder := CenterContainer.new()
		holder.custom_minimum_size = Vector2(size_px, size_px)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var d := int(size_px * 0.84)
		var circle := Panel.new()
		circle.custom_minimum_size = Vector2(d, d)
		circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		circle.material = get_fabric_mat()
		var border_c := Color(0.45, 0.34, 0.28, 0.32) if c == Color.WHITE else Color(1, 0.98, 0.94, 0.95)
		circle.add_theme_stylebox_override("panel", make_box(c, d / 2, 5, border_c, 5, 0, 0, 5))
		holder.add_child(circle)
		return holder

	if itype == "number":
		var n: int = int(item.get("value", 1))
		var vb := VBoxContainer.new()
		vb.custom_minimum_size = Vector2(size_px, size_px)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var num_lbl := make_label(str(n), roundi(size_px * 0.43), Color("#3b6ab0"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(num_lbl)
		if n <= 10:
			var dots := GridContainer.new()
			dots.columns = mini(5, n)
			dots.add_theme_constant_override("h_separation", 4)
			dots.add_theme_constant_override("v_separation", 3)
			dots.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var pom_tex := load_tex("res://assets/felt/landmarks/pompom_white.png")
			var dot_sz := maxi(13, int(size_px * 0.155))
			var pom_mat := make_plush_item_mat()
			for _i in range(n):
				if pom_tex:
					var pom := TextureRect.new()
					pom.texture = pom_tex
					pom.custom_minimum_size = Vector2(dot_sz, dot_sz)
					pom.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					pom.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					pom.modulate = Color("#f4889c")
					pom.material = pom_mat
					pom.mouse_filter = Control.MOUSE_FILTER_IGNORE
					dots.add_child(pom)
				else:
					var dp := Panel.new()
					dp.custom_minimum_size = Vector2(dot_sz, dot_sz)
					dp.mouse_filter = Control.MOUSE_FILTER_IGNORE
					dp.material = get_fabric_mat()
					dp.add_theme_stylebox_override("panel", make_box(Color("#f2869a"), dot_sz / 2, 1, Color("#d4677d"), 2, 0, 0, 1))
					dots.add_child(dp)
			vb.add_child(dots)
		return vb

	if itype == "shape":
		var shape_name: String = str(item.get("shape", "circle"))
		var shape_path := "res://assets/felt/shapes/" + shape_name + ".png"
		if ResourceLoader.exists(shape_path):
			return make_tex_rect(shape_path, Vector2(size_px, size_px), true, border_px)
		var sc := ShapeCanvas.new()
		sc.shape_name = shape_name
		sc.fill_color = item.get("color", Color("#ff7b7b"))
		sc.custom_minimum_size = Vector2(size_px, size_px)
		sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.material = FeltPuppets.get_plush_mat()
		return sc

	if itype == "letter":
		var lbl := make_label(item.get("text", "A"), int(size_px * 0.64), Color("#7d46b8"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		lbl.custom_minimum_size = Vector2(size_px, size_px)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return lbl

	var txt: String = item.get("text", item.get("en", ""))
	var fsz := int(size_px * 0.34) if txt.length() <= 4 else int(size_px * 0.24)
	var wlbl := make_label(txt, fsz, Color("#34588a"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	wlbl.custom_minimum_size = Vector2(size_px, size_px)
	wlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return wlbl

static func make_question_visual(visual: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_box(Color(1.0, 0.97, 0.91, 0.95), 24, 3, Color("#e4be96"), 6, 18, 12, 6))
	add_stitch_to_panel(panel, Color("#fcf3e3"), 24)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vtype: String = visual.get("type", "")
	if vtype == "picture":
		var it := GameData.get_item(visual.get("item_id", "star"))
		panel.add_child(make_item_visual(it, 96))
	elif vtype == "big-letter":
		var l := make_label(visual.get("text", "A"), 68, Color("#7d46b8"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		l.custom_minimum_size = Vector2(96, 86)
		panel.add_child(l)
	elif vtype == "clock":
		var clk := ClockCanvas.new()
		clk.hour = int(visual.get("hour", 3))
		clk.custom_minimum_size = Vector2(124, 124)
		clk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(clk)
	elif vtype == "count":
		var cnt: int = int(visual.get("count", 3))
		var it := GameData.get_item(visual.get("item_id", "apple"))
		var grid := GridContainer.new()
		grid.columns = mini(6, cnt) if cnt <= 12 else 6
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 6)
		var icon_sz := 48 if cnt <= 6 else (40 if cnt <= 10 else 34)
		for _i in range(cnt):
			grid.add_child(make_item_visual(it, icon_sz, 2.5))
		panel.add_child(grid)
	elif vtype == "add":
		var a: int = int(visual.get("a", 1))
		var b: int = int(visual.get("b", 1))
		var it := GameData.get_item(visual.get("item_id", "apple"))
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 12)
		var ga := GridContainer.new()
		ga.columns = mini(3, a)
		ga.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for _i in range(a):
			ga.add_child(make_item_visual(it, 40, 2.5))
		var plus := make_label("+", 38, Color("#e06d38"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		var gb := GridContainer.new()
		gb.columns = mini(3, b)
		gb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for _i in range(b):
			gb.add_child(make_item_visual(it, 40, 2.5))
		var eq := make_label("= ?", 34, COL_INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		hb.add_child(ga)
		hb.add_child(plus)
		hb.add_child(gb)
		hb.add_child(eq)
		panel.add_child(hb)
	elif vtype == "sub":
		var tot: int = int(visual.get("total", 4))
		var tk: int = int(visual.get("take", 1))
		var it := GameData.get_item(visual.get("item_id", "apple"))
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 6)
		for i in range(tot):
			var w := make_item_visual(it, 42, 2.5)
			if i >= tot - tk:
				w.modulate = Color(1, 0.55, 0.55, 0.30)
			hb.add_child(w)
		panel.add_child(hb)
	elif vtype == "pattern":
		var seq: Array = visual.get("seq", [])
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 8)
		for sid in seq:
			hb.add_child(make_item_visual(GameData.get_item(str(sid)), 50, 2.5))
		var qbox := PanelContainer.new()
		qbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		qbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		qbox.custom_minimum_size = Vector2(54, 54)
		qbox.add_theme_stylebox_override("panel", make_box(COL_YELLOW, 16, 2, COL_ORANGE, 3, 12, 4, 4))
		add_stitch_to_panel(qbox, COL_YELLOW, 16)
		qbox.add_child(make_label("?", 32, COL_INK, HORIZONTAL_ALIGNMENT_CENTER, false, true))
		hb.add_child(qbox)
		panel.add_child(hb)
	return panel


# Shared chunky two-tone embroidery yarn stitch helper (recessed cocoa shadow + tinted yarn + rounded ends)
static func draw_dashed_yarn_loop(
	canvas: CanvasItem,
	pts: PackedVector2Array,
	stitch_col: Color,
	dash_len: float = 7.5,
	gap_len: float = 5.5,
	width: float = 2.4,
	closed: bool = true
) -> void:
	if pts.size() < 2:
		return
	var loop_pts := pts.duplicate()
	if closed and loop_pts[0].distance_to(loop_pts[loop_pts.size() - 1]) > 0.5:
		loop_pts.append(loop_pts[0])

	var alpha_scale := clampf(stitch_col.a, 0.24, 0.88)
	var sh_col := Color(0.24, 0.16, 0.11, 0.20 * clampf(alpha_scale / 0.52, 0.55, 1.0))
	var yarn_col := Color(stitch_col.r, stitch_col.g, stitch_col.b, alpha_scale)
	var hi_col := Color(1.0, 0.985, 0.94, 0.14 * clampf(alpha_scale / 0.52, 0.55, 1.0))
	var r_sh := (width + 0.6) * 0.5
	var r_yarn := width * 0.5
	var sh_off := Vector2(0.0, 1.1)
	var hi_off := Vector2(0.0, -0.5)

	var draw_on := true
	var rem := dash_len
	for i in range(loop_pts.size() - 1):
		var p0 := loop_pts[i]
		var p1 := loop_pts[i + 1]
		var seg_len := p0.distance_to(p1)
		if seg_len < 0.01:
			continue
		var dir := (p1 - p0) / seg_len
		var cur := 0.0
		while cur < seg_len:
			var take := minf(rem, seg_len - cur)
			if draw_on and take > 0.6:
				var a := p0 + dir * cur
				var b := p0 + dir * (cur + take)
				canvas.draw_line(a + sh_off, b + sh_off, sh_col, width + 0.6, true)
				canvas.draw_circle(a + sh_off, r_sh, sh_col)
				canvas.draw_circle(b + sh_off, r_sh, sh_col)

				canvas.draw_line(a, b, yarn_col, width, true)
				canvas.draw_circle(a, r_yarn, yarn_col)
				canvas.draw_circle(b, r_yarn, yarn_col)

				canvas.draw_line(a + hi_off, b + hi_off, hi_col, maxf(0.8, width * 0.34), true)
			cur += take
			rem -= take
			if rem <= 0.01:
				draw_on = not draw_on
				rem = dash_len if draw_on else gap_len


# Hand-stitched chunky two-tone yarn seam inside rounded wool-felt cushions!
class StitchedSeam extends Control:
	var stitch_color: Color = Color(0.45, 0.32, 0.25, 0.38)
	var corner_radius: float = 18.0
	var inset: float = 8.5

	func _ready() -> void:
		var p := get_parent() as Control
		if p != null and not p.resized.is_connected(queue_redraw):
			p.resized.connect(queue_redraw)

	func _draw() -> void:
		var p := get_parent() as Control
		var full_rect := Rect2(-position, p.size) if p != null else Rect2(Vector2.ZERO, size)
		var eff_inset := minf(inset, 4.5) if full_rect.size.y <= 58.0 else minf(inset, 6.5)
		var w := full_rect.size.x - eff_inset * 2.0
		var h := full_rect.size.y - eff_inset * 2.0 - 4.0
		if w < 18.0 or h < 18.0:
			return
		var r := minf(corner_radius, minf(w, h) * 0.48)
		var ox := full_rect.position.x + eff_inset
		var oy := full_rect.position.y + eff_inset
		var pts := PackedVector2Array()
		var arc_steps := 5
		var corners := [
			[Vector2(ox + w - r, oy + r), -PI * 0.5, 0.0],
			[Vector2(ox + w - r, oy + h - r), 0.0, PI * 0.5],
			[Vector2(ox + r, oy + h - r), PI * 0.5, PI],
			[Vector2(ox + r, oy + r), PI, PI * 1.5],
		]
		for c in corners:
			var cc: Vector2 = c[0]
			var a0: float = c[1]
			var a1: float = c[2]
			for s in range(arc_steps + 1):
				var a := lerpf(a0, a1, float(s) / float(arc_steps))
				pts.append(cc + Vector2(cos(a), sin(a)) * r)
		var yarn := Color(stitch_color.r, stitch_color.g, stitch_color.b, 0.38)
		UIFactory.draw_dashed_yarn_loop(self, pts, yarn, 7.0, 5.5, 2.0, true)


# Soft puffy wool-felt symbol icon renderer (close, back, play, stop, arrow)
class FeltSymbolCanvas extends Control:
	var kind: String = "close"
	var tint: Color = Color("#463128")

	func _draw_capsule(a: Vector2, b: Vector2, w: float, col: Color) -> void:
		draw_line(a, b, col, w, true)
		draw_circle(a, w * 0.5, col)
		draw_circle(b, w * 0.5, col)

	func _draw() -> void:
		var c := size * 0.5
		var s := minf(size.x, size.y)
		var fill := tint if tint != UIFactory.COL_INK else Color("#6a4636")
		var hi := fill.lightened(0.28)
		var sh := Color(0.28, 0.19, 0.14, 0.24)
		var cream := Color("#fff8ee")

		if kind == "close":
			var r := s * 0.27
			var w := maxf(4.2, s * 0.20)
			var p1 := c + Vector2(-r, -r)
			var p2 := c + Vector2(r, r)
			var q1 := c + Vector2(r, -r)
			var q2 := c + Vector2(-r, r)
			_draw_capsule(p1 + Vector2(0, 2.0), p2 + Vector2(0, 2.0), w + 2.0, sh)
			_draw_capsule(q1 + Vector2(0, 2.0), q2 + Vector2(0, 2.0), w + 2.0, sh)
			_draw_capsule(p1, p2, w + 3.2, cream)
			_draw_capsule(q1, q2, w + 3.2, cream)
			_draw_capsule(p1, p2, w, fill)
			_draw_capsule(q1, q2, w, fill)
			_draw_capsule(p1 + Vector2(-0.6, -1.0), p2 + Vector2(-0.6, -1.0), w * 0.32, Color(hi.r, hi.g, hi.b, 0.65))
			_draw_capsule(q1 + Vector2(-0.6, -1.0), q2 + Vector2(-0.6, -1.0), w * 0.32, Color(hi.r, hi.g, hi.b, 0.65))
		elif kind == "back" or kind == "arrow":
			var dir := -1.0 if kind == "back" else 1.0
			var w := maxf(4.0, s * 0.19)
			var tip := c + Vector2(dir * s * 0.30, 0.0)
			var tail := c + Vector2(-dir * s * 0.26, 0.0)
			var wing_t := c + Vector2(dir * s * 0.04, -s * 0.25)
			var wing_b := c + Vector2(dir * s * 0.04, s * 0.25)
			for seg in [[tail, tip], [tip, wing_t], [tip, wing_b]]:
				_draw_capsule(seg[0] + Vector2(0, 2.0), seg[1] + Vector2(0, 2.0), w + 2.0, sh)
			for seg in [[tail, tip], [tip, wing_t], [tip, wing_b]]:
				_draw_capsule(seg[0], seg[1], w + 3.2, cream)
			for seg in [[tail, tip], [tip, wing_t], [tip, wing_b]]:
				_draw_capsule(seg[0], seg[1], w, fill)
			_draw_capsule(tail + Vector2(0, -1.1), tip + Vector2(0, -1.1), w * 0.32, Color(hi.r, hi.g, hi.b, 0.65))
		elif kind == "play":
			var r := s * 0.35
			var raw := PackedVector2Array([
				c + Vector2(-r * 0.66, -r * 0.92),
				c + Vector2(r * 0.98, 0.0),
				c + Vector2(-r * 0.66, r * 0.92),
			])
			var pts := ShapeCanvas.round_polygon(raw, r * 0.32, 5)
			var sh_pts := ShapeCanvas.shift_polygon(pts, Vector2(0, 2.2))
			var back_pts := ShapeCanvas.offset_polygon(pts, 2.8)
			draw_colored_polygon(sh_pts, sh)
			draw_colored_polygon(back_pts, cream)
			draw_colored_polygon(pts, fill)
			var hi_pts := ShapeCanvas.scale_about(pts, c + Vector2(-r * 0.14, -r * 0.22), 0.56)
			draw_colored_polygon(hi_pts, Color(hi.r, hi.g, hi.b, 0.36))
			if s > 40.0:
				var st_pts := ShapeCanvas.scale_about(pts, c, 0.72)
				UIFactory.draw_dashed_yarn_loop(self, st_pts, cream, 5.0, 4.0, 1.6, true)
		elif kind == "stop":
			var r := s * 0.29
			var raw := PackedVector2Array([
				c + Vector2(-r, -r), c + Vector2(r, -r),
				c + Vector2(r, r), c + Vector2(-r, r),
			])
			var pts := ShapeCanvas.round_polygon(raw, r * 0.38, 5)
			var sh_pts := ShapeCanvas.shift_polygon(pts, Vector2(0, 2.2))
			var back_pts := ShapeCanvas.offset_polygon(pts, 2.8)
			draw_colored_polygon(sh_pts, sh)
			draw_colored_polygon(back_pts, cream)
			draw_colored_polygon(pts, fill)
			var hi_pts := ShapeCanvas.scale_about(pts, c + Vector2(-r * 0.16, -r * 0.22), 0.58)
			draw_colored_polygon(hi_pts, Color(hi.r, hi.g, hi.b, 0.36))
			if s > 40.0:
				var st_pts := ShapeCanvas.scale_about(pts, c, 0.72)
				UIFactory.draw_dashed_yarn_loop(self, st_pts, cream, 5.0, 4.0, 1.6, true)


# Puffy stuffed wool-felt Shape cutout renderer (all 8 shapes: rounded corners, cream backing, 3D dome, yarn stitches)
class ShapeCanvas extends Control:
	var shape_name: String = "circle"
	var fill_color: Color = Color("#ff7b7b")

	static func shift_polygon(pts: PackedVector2Array, delta: Vector2) -> PackedVector2Array:
		var out := PackedVector2Array()
		out.resize(pts.size())
		for i in range(pts.size()):
			out[i] = pts[i] + delta
		return out

	static func scale_about(pts: PackedVector2Array, center: Vector2, factor: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		out.resize(pts.size())
		for i in range(pts.size()):
			out[i] = center + (pts[i] - center) * factor
		return out

	static func round_polygon(verts: PackedVector2Array, corner_r: float, arc_steps: int = 5) -> PackedVector2Array:
		var n := verts.size()
		if n < 3:
			return verts
		var out := PackedVector2Array()
		for i in range(n):
			var p_prev := verts[(i - 1 + n) % n]
			var p := verts[i]
			var p_next := verts[(i + 1) % n]
			var v_in := p_prev - p
			var v_out := p_next - p
			var len_in := v_in.length()
			var len_out := v_out.length()
			if len_in < 0.01 or len_out < 0.01:
				out.append(p)
				continue
			var d := minf(corner_r, minf(len_in, len_out) * 0.44)
			var a := p + (v_in / len_in) * d
			var b := p + (v_out / len_out) * d
			for s in range(arc_steps + 1):
				var t := float(s) / float(arc_steps)
				var u := 1.0 - t
				out.append(a * (u * u) + p * (2.0 * u * t) + b * (t * t))
		return out

	static func offset_polygon(pts: PackedVector2Array, dist: float, centroid: Vector2 = Vector2.ZERO) -> PackedVector2Array:
		var n := pts.size()
		if n < 3:
			return pts
		var area2 := 0.0
		for i in range(n):
			var p0 := pts[i]
			var p1 := pts[(i + 1) % n]
			area2 += p0.x * p1.y - p1.x * p0.y
		# In Godot screen coords (Y down), CW has area2 > 0 -> outward edge normal of (p1-p0) is (dy, -dx)
		var wsign := 1.0 if area2 >= 0.0 else -1.0
		var out := PackedVector2Array()
		out.resize(n)
		for i in range(n):
			var p_prev := pts[(i - 1 + n) % n]
			var p := pts[i]
			var p_next := pts[(i + 1) % n]
			var e0 := (p - p_prev).normalized()
			var e1 := (p_next - p).normalized()
			var n0 := Vector2(e0.y, -e0.x) * wsign
			var n1 := Vector2(e1.y, -e1.x) * wsign
			var avg := (n0 + n1)
			if avg.length() < 0.05:
				avg = n0
			else:
				avg = avg.normalized()
			if dist < 0.0 and centroid != Vector2.ZERO:
				var rad := (p - centroid).normalized()
				var safe_dir := (avg * 0.65 + rad * 0.35).normalized()
				out[i] = p + safe_dir * dist
			else:
				out[i] = p + avg * dist
		return out

	func _build_contour(c: Vector2, r: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		match shape_name:
			"circle":
				for i in range(44):
					var a := TAU * float(i) / 44.0
					pts.append(c + Vector2(cos(a), sin(a)) * (r * 0.94))
			"square":
				var hs := r * 0.86
				var raw := PackedVector2Array([
					c + Vector2(-hs, -hs), c + Vector2(hs, -hs),
					c + Vector2(hs, hs), c + Vector2(-hs, hs),
				])
				pts = round_polygon(raw, r * 0.28, 6)
			"rectangle":
				var hx := r * 1.00
				var hy := r * 0.64
				var raw := PackedVector2Array([
					c + Vector2(-hx, -hy), c + Vector2(hx, -hy),
					c + Vector2(hx, hy), c + Vector2(-hx, hy),
				])
				pts = round_polygon(raw, r * 0.24, 6)
			"triangle":
				var raw := PackedVector2Array([
					c + Vector2(0.0, -r * 0.92),
					c + Vector2(r * 0.92, r * 0.76),
					c + Vector2(-r * 0.92, r * 0.76),
				])
				pts = round_polygon(raw, r * 0.26, 6)
			"diamond":
				var raw := PackedVector2Array([
					c + Vector2(0.0, -r * 0.98),
					c + Vector2(r * 0.76, 0.0),
					c + Vector2(0.0, r * 0.98),
					c + Vector2(-r * 0.76, 0.0),
				])
				pts = round_polygon(raw, r * 0.24, 6)
			"oval":
				for i in range(44):
					var a := TAU * float(i) / 44.0
					pts.append(c + Vector2(cos(a) * r * 1.02, sin(a) * r * 0.70))
			"star":
				var raw := PackedVector2Array()
				for i in range(10):
					var a := -PI * 0.5 + TAU * float(i) / 10.0
					var rad := r * 1.00 if i % 2 == 0 else r * 0.52
					raw.append(c + Vector2(cos(a) * rad, sin(a) * rad))
				pts = round_polygon(raw, r * 0.20, 4)
			"heart":
				for i in range(48):
					var t := TAU * float(i) / 48.0
					var hx := 16.0 * pow(sin(t), 3.0)
					var hy := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
					pts.append(c + Vector2(hx, hy) * (r / 17.5))
			_:
				for i in range(40):
					var a := TAU * float(i) / 40.0
					pts.append(c + Vector2(cos(a), sin(a)) * (r * 0.92))
		return pts

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.39
		var pts := _build_contour(c, r)
		if pts.size() < 3:
			return

		var cream := Color("#fff8ee")
		var cream_lip := Color("#e5d3bc")
		var sh_col := Color(0.28, 0.19, 0.14, 0.20)
		var body_lip := fill_color.darkened(0.20)
		var body_hi := fill_color.lightened(0.17)
		var pad_px := clampf(r * 0.13, 3.2, 5.5)

		# 1. Soft warm drop shadow
		var back_pts := offset_polygon(pts, pad_px, c)
		draw_colored_polygon(shift_polygon(back_pts, Vector2(0.0, 4.2)), sh_col)

		# 2. Cream wool-felt backing pad + lower cushion lip
		draw_colored_polygon(shift_polygon(back_pts, Vector2(0.0, 2.0)), cream_lip)
		draw_colored_polygon(back_pts, cream)

		# 3. Plump stuffed cutout body + lower 3D lip
		draw_colored_polygon(shift_polygon(pts, Vector2(0.0, 2.4)), body_lip)
		draw_colored_polygon(pts, fill_color)

		# 4. Smooth graduated 3D top-left studio pillow dome highlight (zero hard polygon step)
		var dome_c := c + Vector2(-r * 0.12, -r * 0.14)
		for step in [
			[0.92, 0.16, body_hi],
			[0.78, 0.18, body_hi],
			[0.62, 0.18, body_hi.lerp(cream, 0.35)],
			[0.44, 0.14, cream],
		]:
			var dp := scale_about(pts, dome_c, float(step[0]))
			var dc: Color = step[2]
			draw_colored_polygon(dp, Color(dc.r, dc.g, dc.b, float(step[1])))

		# 5. Chunky two-tone dashed embroidery stitches along inner contour
		var st_pts: PackedVector2Array
		if shape_name == "star" or shape_name == "heart":
			var st_center := c + (Vector2(0.0, r * 0.05) if shape_name == "heart" else Vector2.ZERO)
			st_pts = scale_about(pts, st_center, 0.78 if shape_name == "star" else 0.80)
		else:
			var stitch_inset := clampf(r * 0.16, 4.0, 7.5)
			st_pts = offset_polygon(pts, -stitch_inset, c)
		var thread := fill_color.darkened(0.32).lerp(Color("#fff8ee"), 0.24)
		UIFactory.draw_dashed_yarn_loop(self, st_pts, thread, clampf(r * 0.16, 5.0, 8.0), clampf(r * 0.12, 3.8, 6.0), clampf(r * 0.055, 1.8, 2.5), true)


# Studio wool-plush Clock face (assets/felt/ui/clock_face.png) + dynamic stitched felt hands overlay
class ClockHandsOverlay extends Control:
	var owner_clock: ClockCanvas

	func _draw() -> void:
		if owner_clock == null:
			return
		var w := size.x
		var h := size.y
		var s := minf(w, h)
		if s < 20.0:
			return
		var ox := (w - s) * 0.5
		var oy := (h - s) * 0.5
		var c := Vector2(ox + s * 0.50, oy + s * 0.578)
		var face_r := s * 0.225

		owner_clock._draw_hand(self, c, c + Vector2(0.0, -face_r * 0.78), 4.4, Color("#4a90d9"))
		var ha := -PI * 0.5 + TAU * float(owner_clock.hour % 12) / 12.0
		owner_clock._draw_hand(self, c, c + Vector2(cos(ha), sin(ha)) * (face_r * 0.54), 5.6, Color("#e55b5b"))

		draw_circle(c + Vector2(0.0, 1.6), 5.8, Color(0.28, 0.19, 0.14, 0.24))
		draw_circle(c, 5.4, Color("#5b3b2e"))
		draw_circle(c + Vector2(-1.2, -1.2), 2.2, Color("#856050", 0.75))
		draw_line(c + Vector2(-1.6, -1.6), c + Vector2(1.6, 1.6), Color("#fff5e6", 0.55), 1.2, true)
		draw_line(c + Vector2(1.6, -1.6), c + Vector2(-1.6, 1.6), Color("#fff5e6", 0.55), 1.2, true)


class ClockCanvas extends Control:
	var hour: int = 3:
		set(v):
			hour = v
			if is_instance_valid(_hands_overlay):
				_hands_overlay.queue_redraw()
			queue_redraw()

	var _face_tex: Texture2D
	var _face_rect: TextureRect
	var _hands_overlay: ClockHandsOverlay

	func _ready() -> void:
		_face_tex = UIFactory.load_tex("res://assets/felt/ui/clock_face.png")
		if _face_tex != null:
			_face_rect = TextureRect.new()
			_face_rect.name = "ClockFacePlush"
			_face_rect.texture = _face_tex
			_face_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_face_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_face_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_face_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_face_rect.material = UIFactory.make_plush_item_mat()
			add_child(_face_rect)

			_hands_overlay = ClockHandsOverlay.new()
			_hands_overlay.name = "ClockHandsOverlay"
			_hands_overlay.owner_clock = self
			_hands_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_hands_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_hands_overlay.material = FeltPuppets.get_plush_mat()
			add_child(_hands_overlay)
		else:
			material = FeltPuppets.get_plush_mat()

	func _draw_hand(canvas: CanvasItem, from: Vector2, to: Vector2, width: float, col: Color) -> void:
		var sh := Color(0.28, 0.19, 0.14, 0.22)
		var sh_off := Vector2(0.0, 2.2)
		canvas.draw_line(from + sh_off, to + sh_off, sh, width + 1.0, true)
		canvas.draw_circle(from + sh_off, (width + 1.0) * 0.5, sh)
		canvas.draw_circle(to + sh_off, (width + 1.0) * 0.5, sh)

		canvas.draw_line(from, to, col, width, true)
		canvas.draw_circle(from, width * 0.5, col)
		canvas.draw_circle(to, width * 0.5, col)

		var hi := col.lightened(0.28)
		var hi_off := Vector2(-0.5, -0.8)
		canvas.draw_line(from + hi_off, to + hi_off, Color(hi.r, hi.g, hi.b, 0.55), width * 0.36, true)

	func _draw() -> void:
		if _face_tex != null:
			return
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.43

		# Fallback procedural clock if clock_face.png is unavailable
		draw_circle(c + Vector2(0.0, 4.5), r * 1.02, Color(0.28, 0.19, 0.14, 0.22))
		draw_circle(c + Vector2(0.0, 2.4), r, Color("#c97936"))
		draw_circle(c, r, Color("#eba157"))
		draw_circle(c + Vector2(-r * 0.10, -r * 0.12), r * 0.86, Color("#f4b672", 0.55))

		var rim_pts := PackedVector2Array()
		for i in range(40):
			var a := TAU * float(i) / 40.0
			rim_pts.append(c + Vector2(cos(a), sin(a)) * (r * 0.89))
		UIFactory.draw_dashed_yarn_loop(self, rim_pts, Color("#fff3df"), 5.5, 4.5, 1.8, true)

		var face_r := r * 0.77
		draw_circle(c, face_r + 1.5, Color(0.32, 0.20, 0.12, 0.20))
		draw_circle(c, face_r, Color("#f7ebd6"))
		draw_circle(c + Vector2(-r * 0.04, -r * 0.06), face_r * 0.90, Color("#fff6e6", 0.65))
		draw_circle(c + Vector2(-r * 0.08, -r * 0.10), face_r * 0.74, Color("#fffdf7", 0.55))

		for i in range(12):
			var a := -PI * 0.5 + TAU * float(i) / 12.0
			var is_cardinal := (i % 3 == 0)
			var p1 := c + Vector2(cos(a), sin(a)) * (face_r * (0.70 if is_cardinal else 0.77))
			var p2 := c + Vector2(cos(a), sin(a)) * (face_r * 0.89)
			var tick_w := 3.8 if is_cardinal else 2.2
			var tick_col := Color("#654233") if is_cardinal else Color("#8f6c58")
			draw_line(p1, p2, tick_col, tick_w, true)
			draw_circle(p1, tick_w * 0.5, tick_col)
			draw_circle(p2, tick_w * 0.5, tick_col)

		_draw_hand(self, c, c + Vector2(0.0, -face_r * 0.72), 5.0, Color("#4a90d9"))
		var ha := -PI * 0.5 + TAU * float(hour % 12) / 12.0
		_draw_hand(self, c, c + Vector2(cos(ha), sin(ha)) * (face_r * 0.50), 6.6, Color("#e55b5b"))

		draw_circle(c + Vector2(0.0, 2.0), 7.4, Color(0.28, 0.19, 0.14, 0.24))
		draw_circle(c, 7.2, Color("#5b3b2e"))
		draw_circle(c + Vector2(-1.6, -1.6), 3.0, Color("#856050", 0.75))
		draw_line(c + Vector2(-2.0, -2.0), c + Vector2(2.0, 2.0), Color("#fff5e6", 0.55), 1.3, true)
		draw_line(c + Vector2(2.0, -2.0), c + Vector2(-2.0, 2.0), Color("#fff5e6", 0.55), 1.3, true)
