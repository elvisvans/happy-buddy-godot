class_name UIFactory
extends RefCounted

# Handcrafted Wool-Felt Toy UI Factory (stitched patchwork cushions, felt appliqué icons, elastic bounce)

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
static var _fabric_mat: ShaderMaterial = null
static var _applique_shader: Shader = null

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

# Plush 3D wool-felt cushion StyleBox (thick tactile bottom lip + soft cream rim)
static func make_box(
	bg: Color,
	radius: int = 26,
	border_width: int = 3,
	border_col: Color = Color(0.32, 0.21, 0.16, 0.16),
	shadow_y: int = 7,
	pad_x: int = 18,
	pad_y: int = 12,
	cushion_lip: int = 5
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if border_width > 0 or cushion_lip > 0:
		sb.border_width_left = border_width
		sb.border_width_right = border_width
		sb.border_width_top = border_width
		sb.border_width_bottom = maxi(border_width, cushion_lip)
		sb.border_color = border_col if border_col.a > 0.05 else bg.darkened(0.20)
	if shadow_y > 0:
		sb.shadow_color = COL_SHADOW
		sb.shadow_size = 5
		sb.shadow_offset = Vector2(0, shadow_y)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y + maxi(0, cushion_lip - border_width)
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

	# Add subtle hand-stitched dashed embroidery seam inside the wool-felt patch!
	if add_stitches:
		var old := btn.get_node_or_null("_StitchedSeam")
		if old:
			old.set("stitch_color", bg.darkened(0.28))
			old.set("corner_radius", maxf(10.0, float(radius) - 8.0))
			old.queue_redraw()
		else:
			var seam := StitchedSeam.new()
			seam.name = "_StitchedSeam"
			seam.stitch_color = bg.darkened(0.28)
			seam.corner_radius = maxf(10.0, float(radius) - 8.0)
			seam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(seam)

static func add_stitch_to_panel(panel: PanelContainer, bg: Color, radius: int = 24) -> void:
	panel.material = get_fabric_mat()
	var seam := StitchedSeam.new()
	seam.name = "_StitchedSeam"
	seam.stitch_color = bg.darkened(0.24)
	seam.corner_radius = maxf(10.0, float(radius) - 8.0)
	seam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(seam)

static func make_pill_button(text: String, bg: Color, icon_path: String = "", font_size: int = 20, min_h: int = 56) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, min_h)
	style_button(b, bg, min_h / 2, Color(0, 0, 0, 0), font_size, 5, true)
	if icon_path != "":
		var tex := load_tex(icon_path)
		if tex:
			b.text = text
			b.icon = tex
			b.expand_icon = true
			var ic_sz := clampi(min_h - 22, 22, 32)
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
		var tex := load_tex(icon_path)
		if tex:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tr.offset_left = 13
			tr.offset_right = -13
			tr.offset_top = 13
			tr.offset_bottom = -13
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.material = make_applique_mat(2.2)
			b.add_child(tr)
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
	var tr := TextureRect.new()
	tr.texture = load_tex(path)
	tr.custom_minimum_size = min_size
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if use_applique:
		tr.material = make_applique_mat(border_px)
	return tr

# Build crisp wool-felt appliqué visual for ANY item (SVG -> felt appliqué, Color wool ball, Number+felt dots, Stitched Shape, Letter/Word)
static func make_item_visual(item: Dictionary, size_px: int = 112, border_px: float = 4.8) -> Control:
	var itype: String = item.get("type", "svg")

	if itype == "svg":
		return make_tex_rect(item.get("icon", ""), Vector2(size_px, size_px), true, border_px)

	if itype == "color":
		var holder := CenterContainer.new()
		holder.custom_minimum_size = Vector2(size_px, size_px)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var d := int(size_px * 0.84)
		var circle := Panel.new()
		circle.custom_minimum_size = Vector2(d, d)
		circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		circle.material = get_fabric_mat()
		var c: Color = item.get("color", Color.RED)
		var border_c := Color(0.45, 0.34, 0.28, 0.32) if c == Color.WHITE else Color(1, 0.98, 0.94, 0.95)
		circle.add_theme_stylebox_override("panel", make_box(c, d / 2, 5, border_c, 5, 0, 0, 5))
		var seam := StitchedSeam.new()
		seam.stitch_color = Color(0.55, 0.45, 0.40, 0.45) if c == Color.WHITE else Color(1, 1, 1, 0.52)
		seam.corner_radius = float(d) * 0.5 - 8.0
		seam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
		circle.add_child(seam)
		holder.add_child(circle)
		return holder

	if itype == "number":
		var n: int = int(item.get("value", 1))
		var vb := VBoxContainer.new()
		vb.custom_minimum_size = Vector2(size_px, size_px)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var num_lbl := make_label(str(n), int(size_px * 0.56), Color("#3b6ab0"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(num_lbl)
		if n <= 10:
			var dots := GridContainer.new()
			dots.columns = mini(5, n)
			dots.add_theme_constant_override("h_separation", 6)
			dots.add_theme_constant_override("v_separation", 4)
			dots.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var dot_sz := maxi(9, int(size_px * 0.12))
			for _i in range(n):
				var dp := Panel.new()
				dp.custom_minimum_size = Vector2(dot_sz, dot_sz)
				dp.mouse_filter = Control.MOUSE_FILTER_IGNORE
				dp.add_theme_stylebox_override("panel", make_box(Color("#f2869a"), dot_sz / 2, 0, Color.TRANSPARENT, 2, 0, 0, 0))
				dots.add_child(dp)
			vb.add_child(dots)
		return vb

	if itype == "shape":
		var sc := ShapeCanvas.new()
		sc.shape_name = item.get("shape", "circle")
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
		clk.custom_minimum_size = Vector2(120, 120)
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
		for _i in range(a):
			ga.add_child(make_item_visual(it, 40, 2.5))
		var plus := make_label("+", 38, Color("#e06d38"))
		var gb := GridContainer.new()
		gb.columns = mini(3, b)
		for _i in range(b):
			gb.add_child(make_item_visual(it, 40, 2.5))
		var eq := make_label("= ?", 34, COL_INK_SOFT)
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
		qbox.add_theme_stylebox_override("panel", make_box(COL_YELLOW, 16, 2, COL_ORANGE, 2, 12, 4, 3))
		qbox.add_child(make_label("?", 34, COL_INK))
		hb.add_child(qbox)
		panel.add_child(hb)
	return panel


# Hand-stitched dashed thread seam drawn cleanly inside rounded wool-felt cards!
class StitchedSeam extends Control:
	var stitch_color: Color = Color(0.45, 0.32, 0.25, 0.38)
	var corner_radius: float = 18.0
	var inset: float = 8.0

	func _draw() -> void:
		var w := size.x - inset * 2.0
		var h := size.y - inset * 2.0 - 3.0
		if w < 18.0 or h < 18.0:
			return
		var r := minf(corner_radius, minf(w, h) * 0.48)
		var ox := inset
		var oy := inset
		var pts := PackedVector2Array()
		var arc_steps := 5
		# Build smooth rounded-rect perimeter polyline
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
		pts.append(pts[0])

		# Walk perimeter at constant dash/gap spacing
		var dash_len := 7.0
		var gap_len := 5.5
		var draw_on := true
		var rem := dash_len
		var col := Color(stitch_color.r, stitch_color.g, stitch_color.b, 0.44)
		for i in range(pts.size() - 1):
			var p0 := pts[i]
			var p1 := pts[i + 1]
			var seg_len := p0.distance_to(p1)
			if seg_len < 0.01:
				continue
			var dir := (p1 - p0) / seg_len
			var cur := 0.0
			while cur < seg_len:
				var take := minf(rem, seg_len - cur)
				if draw_on:
					draw_line(p0 + dir * cur, p0 + dir * (cur + take), col, 2.0, true)
				cur += take
				rem -= take
				if rem <= 0.01:
					draw_on = not draw_on
					rem = dash_len if draw_on else gap_len


# Plush stitched felt Shape renderer (warm thread outline instead of harsh black!)
class ShapeCanvas extends Control:
	var shape_name: String = "circle"
	var fill_color: Color = Color("#ff7b7b")

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.40
		var thread := fill_color.darkened(0.32)
		var cream := Color("#fff8ee")
		match shape_name:
			"circle":
				draw_circle(c + Vector2(0, 3), r * 1.05, Color(0.28, 0.19, 0.14, 0.18))
				draw_circle(c, r * 1.04, cream)
				draw_circle(c, r * 0.94, fill_color)
				draw_arc(c, r * 0.80, 0, TAU, 36, thread, 2.5, true)
			"square":
				var rect := Rect2(c - Vector2(r * 0.88, r * 0.88), Vector2(r * 1.76, r * 1.76))
				draw_rect(Rect2(rect.position - Vector2(4, 4), rect.size + Vector2(8, 8)), cream, true)
				draw_rect(rect, fill_color, true)
				draw_rect(Rect2(rect.position + Vector2(7, 7), rect.size - Vector2(14, 14)), thread, false, 2.5)
			"rectangle":
				var rect := Rect2(c - Vector2(r * 1.04, r * 0.66), Vector2(r * 2.08, r * 1.32))
				draw_rect(Rect2(rect.position - Vector2(4, 4), rect.size + Vector2(8, 8)), cream, true)
				draw_rect(rect, fill_color, true)
				draw_rect(Rect2(rect.position + Vector2(7, 7), rect.size - Vector2(14, 14)), thread, false, 2.5)
			"triangle":
				var pts := PackedVector2Array([
					c + Vector2(0, -r * 0.94),
					c + Vector2(r * 0.96, r * 0.80),
					c + Vector2(-r * 0.96, r * 0.80),
				])
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, thread, 3.0, true)
			"diamond":
				var pts := PackedVector2Array([
					c + Vector2(0, -r), c + Vector2(r * 0.78, 0),
					c + Vector2(0, r), c + Vector2(-r * 0.78, 0),
				])
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, thread, 3.0, true)
			"oval":
				var pts := PackedVector2Array()
				for i in range(40):
					var a := TAU * float(i) / 40.0
					pts.append(c + Vector2(cos(a) * r * 1.06, sin(a) * r * 0.74))
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, thread, 3.0, true)
			"star":
				var pts := PackedVector2Array()
				for i in range(10):
					var a := -PI * 0.5 + TAU * float(i) / 10.0
					var rad := r * 1.02 if i % 2 == 0 else r * 0.46
					pts.append(c + Vector2(cos(a) * rad, sin(a) * rad))
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, thread, 2.8, true)
			"heart":
				var pts := PackedVector2Array()
				for i in range(44):
					var t := TAU * float(i) / 44.0
					var hx := 16.0 * pow(sin(t), 3.0)
					var hy := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
					pts.append(c + Vector2(hx, hy) * (r / 16.5))
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, thread, 2.8, true)


class ClockCanvas extends Control:
	var hour: int = 3

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.44
		draw_circle(c, r, Color("#fffaf0"))
		draw_arc(c, r, 0, TAU, 48, Color("#eba157"), 6.0, true)
		for i in range(12):
			var a := -PI * 0.5 + TAU * float(i) / 12.0
			var p1 := c + Vector2(cos(a), sin(a)) * (r * 0.78)
			var p2 := c + Vector2(cos(a), sin(a)) * (r * 0.90)
			draw_line(p1, p2, Color("#5b3b2e"), 3.2 if i % 3 == 0 else 1.8, true)
		draw_line(c, c + Vector2(0, -r * 0.70), Color("#4a90d9"), 4.2, true)
		var ha := -PI * 0.5 + TAU * float(hour % 12) / 12.0
		draw_line(c, c + Vector2(cos(ha), sin(ha)) * (r * 0.48), Color("#e55b5b"), 6.2, true)
		draw_circle(c, 5.8, Color("#5b3b2e"))
