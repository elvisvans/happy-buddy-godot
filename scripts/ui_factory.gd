class_name UIFactory
extends RefCounted

const COL_BG := Color("#b8e0d2")
const COL_BG_DEEP := Color("#8ecfb8")
const COL_ROOM := Color("#fff6e8")
const COL_FLOOR := Color("#f0d9b5")
const COL_CREAM := Color("#fffaf3")
const COL_INK := Color("#3d2c29")
const COL_INK_SOFT := Color("#6b534e")
const COL_PINK := Color("#ffb4c8")
const COL_YELLOW := Color("#ffe066")
const COL_ORANGE := Color("#ffb347")
const COL_BLUE := Color("#a8d8ff")
const COL_GREEN := Color("#9be7a8")
const COL_GREEN_DEEP := Color("#43b567")
const COL_PURPLE := Color("#d4b8ff")
const COL_RED_SOFT := Color("#ff9aa2")
const COL_SHADOW := Color(0.24, 0.17, 0.16, 0.16)

static var _tex_cache: Dictionary = {}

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

static func make_box(
	bg: Color,
	radius: int = 24,
	border_width: int = 0,
	border_col: Color = Color(0, 0, 0, 0),
	shadow_y: int = 6,
	pad_x: int = 16,
	pad_y: int = 12
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if border_width > 0:
		sb.set_border_width_all(border_width)
		sb.border_color = border_col
	if shadow_y > 0:
		sb.shadow_color = COL_SHADOW
		sb.shadow_size = 2
		sb.shadow_offset = Vector2(0, shadow_y)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb

static func style_button(btn: Button, bg: Color, radius: int = 28, border_col: Color = Color(0.24, 0.17, 0.16, 0.10), font_size: int = 22, shadow_y: int = 6) -> void:
	var normal := make_box(bg, radius, 3, border_col, shadow_y, 18, 12)
	var hover := make_box(bg.lightened(0.06), radius, 3, border_col, shadow_y, 18, 12)
	var pressed := make_box(bg.darkened(0.05), radius, 3, border_col, 2, 18, 14)
	var disabled := make_box(bg.lerp(Color(0.9, 0.9, 0.9), 0.35), radius, 3, border_col, 2, 18, 12)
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

static func make_pill_button(text: String, bg: Color, icon_path: String = "", font_size: int = 20, min_h: int = 56) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, min_h)
	style_button(b, bg, min_h / 2, Color(0.24, 0.17, 0.16, 0.10), font_size, 5)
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

static func make_icon_circle_button(icon_path: String, fallback_text: String, bg: Color, diameter: int = 60) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(diameter, diameter)
	style_button(b, bg, diameter / 2, Color(0.24, 0.17, 0.16, 0.12), 26, 5)
	if icon_path != "":
		var tex := load_tex(icon_path)
		if tex:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tr.offset_left = 12
			tr.offset_right = -12
			tr.offset_top = 12
			tr.offset_bottom = -12
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(tr)
			return b
	b.text = fallback_text
	return b

static func make_label(text: String, font_size: int = 24, col: Color = COL_INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER, autowrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if autowrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func make_tex_rect(path: String, min_size: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load_tex(path)
	tr.custom_minimum_size = min_size
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

# Build crisp visual widget for any item (SVG, Color Swatch, Number+Dots, Shape, Letter, Word)
static func make_item_visual(item: Dictionary, size_px: int = 110) -> Control:
	var itype: String = item.get("type", "svg")

	if itype == "svg":
		return make_tex_rect(item.get("icon", ""), Vector2(size_px, size_px))

	if itype == "color":
		var holder := CenterContainer.new()
		holder.custom_minimum_size = Vector2(size_px, size_px)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var d := int(size_px * 0.84)
		var circle := Panel.new()
		circle.custom_minimum_size = Vector2(d, d)
		circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var c: Color = item.get("color", Color.RED)
		var border_c := Color(0.24, 0.17, 0.16, 0.28) if c == Color.WHITE else Color(1, 1, 1, 0.9)
		circle.add_theme_stylebox_override("panel", make_box(c, d / 2, 5, border_c, 4, 0, 0))
		# Cute glossy highlight dot
		var shine := Panel.new()
		shine.position = Vector2(d * 0.22, d * 0.18)
		shine.size = Vector2(d * 0.24, d * 0.16)
		shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var shine_col := Color(0.85, 0.92, 1.0, 0.45) if c == Color.WHITE else Color(1, 1, 1, 0.45)
		shine.add_theme_stylebox_override("panel", make_box(shine_col, 12, 0, Color.TRANSPARENT, 0, 0, 0))
		circle.add_child(shine)
		holder.add_child(circle)
		return holder

	if itype == "number":
		var n: int = int(item.get("value", 1))
		var vb := VBoxContainer.new()
		vb.custom_minimum_size = Vector2(size_px, size_px)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var num_lbl := make_label(str(n), int(size_px * 0.56), Color("#2c5ea8"))
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(num_lbl)
		if n <= 10:
			var dots := GridContainer.new()
			dots.columns = mini(5, n)
			dots.add_theme_constant_override("h_separation", 5)
			dots.add_theme_constant_override("v_separation", 4)
			dots.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var dot_sz := maxi(8, int(size_px * 0.11))
			for _i in range(n):
				var dp := Panel.new()
				dp.custom_minimum_size = Vector2(dot_sz, dot_sz)
				dp.mouse_filter = Control.MOUSE_FILTER_IGNORE
				dp.add_theme_stylebox_override("panel", make_box(Color("#ff8fa3"), dot_sz / 2, 0, Color.TRANSPARENT, 0, 0, 0))
				dots.add_child(dp)
			vb.add_child(dots)
		return vb

	if itype == "shape":
		var sc := ShapeCanvas.new()
		sc.shape_name = item.get("shape", "circle")
		sc.fill_color = item.get("color", Color("#ff7b7b"))
		sc.custom_minimum_size = Vector2(size_px, size_px)
		sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return sc

	if itype == "letter":
		var lbl := make_label(item.get("text", "A"), int(size_px * 0.64), Color("#7a3db8"))
		lbl.custom_minimum_size = Vector2(size_px, size_px)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return lbl

	# word card
	var txt: String = item.get("text", item.get("en", ""))
	var fsz := int(size_px * 0.34) if txt.length() <= 4 else int(size_px * 0.24)
	var wlbl := make_label(txt, fsz, Color("#2b4c7e"))
	wlbl.custom_minimum_size = Vector2(size_px, size_px)
	wlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return wlbl

# Build visual clue card for Math (count/add/sub/clock), Patterns, Pictures, Big Letters
static func make_question_visual(visual: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_box(Color(1, 1, 1, 0.92), 22, 3, Color(0.24, 0.17, 0.16, 0.12), 4, 16, 10))
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vtype: String = visual.get("type", "")
	if vtype == "picture":
		var it := GameData.get_item(visual.get("item_id", "star"))
		panel.add_child(make_item_visual(it, 92))
	elif vtype == "big-letter":
		var l := make_label(visual.get("text", "A"), 68, Color("#7a3db8"))
		l.custom_minimum_size = Vector2(96, 86)
		panel.add_child(l)
	elif vtype == "clock":
		var clk := ClockCanvas.new()
		clk.hour = int(visual.get("hour", 3))
		clk.custom_minimum_size = Vector2(116, 116)
		panel.add_child(clk)
	elif vtype == "count":
		var cnt: int = int(visual.get("count", 3))
		var it := GameData.get_item(visual.get("item_id", "apple"))
		var grid := GridContainer.new()
		grid.columns = mini(6, cnt) if cnt <= 12 else 6
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 6)
		var icon_sz := 44 if cnt <= 6 else (38 if cnt <= 10 else 32)
		for _i in range(cnt):
			grid.add_child(make_item_visual(it, icon_sz))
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
		ga.add_theme_constant_override("h_separation", 4)
		for _i in range(a):
			ga.add_child(make_item_visual(it, 38))
		var plus := make_label("+", 38, Color("#e66a2e"))
		var gb := GridContainer.new()
		gb.columns = mini(3, b)
		gb.add_theme_constant_override("h_separation", 4)
		for _i in range(b):
			gb.add_child(make_item_visual(it, 38))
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
			var w := make_item_visual(it, 40)
			if i >= tot - tk:
				w.modulate = Color(1, 0.55, 0.55, 0.32)
			hb.add_child(w)
		panel.add_child(hb)
	elif vtype == "pattern":
		var seq: Array = visual.get("seq", [])
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 8)
		for sid in seq:
			hb.add_child(make_item_visual(GameData.get_item(str(sid)), 48))
		var qbox := PanelContainer.new()
		qbox.add_theme_stylebox_override("panel", make_box(COL_YELLOW, 14, 2, COL_ORANGE, 0, 12, 4))
		qbox.add_child(make_label("?", 34, COL_INK))
		hb.add_child(qbox)
		panel.add_child(hb)
	return panel


# Crisp antialiased vector shape renderer
class ShapeCanvas extends Control:
	var shape_name: String = "circle"
	var fill_color: Color = Color("#ff7b7b")

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.40
		var outline := Color("#3d2c29")
		match shape_name:
			"circle":
				draw_circle(c, r, fill_color)
				draw_arc(c, r, 0, TAU, 48, outline, 3.5, true)
			"square":
				var rect := Rect2(c - Vector2(r * 0.88, r * 0.88), Vector2(r * 1.76, r * 1.76))
				draw_rect(rect, fill_color, true)
				draw_rect(rect, outline, false, 3.5)
			"rectangle":
				var rect := Rect2(c - Vector2(r * 1.05, r * 0.66), Vector2(r * 2.1, r * 1.32))
				draw_rect(rect, fill_color, true)
				draw_rect(rect, outline, false, 3.5)
			"triangle":
				var pts := PackedVector2Array([
					c + Vector2(0, -r * 0.95),
					c + Vector2(r * 0.98, r * 0.82),
					c + Vector2(-r * 0.98, r * 0.82),
				])
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, outline, 3.5, true)
			"diamond":
				var pts := PackedVector2Array([
					c + Vector2(0, -r),
					c + Vector2(r * 0.78, 0),
					c + Vector2(0, r),
					c + Vector2(-r * 0.78, 0),
				])
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, outline, 3.5, true)
			"oval":
				var pts := PackedVector2Array()
				for i in range(40):
					var a := TAU * float(i) / 40.0
					pts.append(c + Vector2(cos(a) * r * 1.08, sin(a) * r * 0.74))
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, outline, 3.5, true)
			"star":
				var pts := PackedVector2Array()
				for i in range(10):
					var a := -PI * 0.5 + TAU * float(i) / 10.0
					var rad := r * 1.02 if i % 2 == 0 else r * 0.46
					pts.append(c + Vector2(cos(a) * rad, sin(a) * rad))
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, outline, 3.2, true)
			"heart":
				var pts := PackedVector2Array()
				for i in range(44):
					var t := TAU * float(i) / 44.0
					var hx := 16.0 * pow(sin(t), 3.0)
					var hy := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
					pts.append(c + Vector2(hx, hy) * (r / 16.5))
				draw_colored_polygon(pts, fill_color)
				pts.append(pts[0])
				draw_polyline(pts, outline, 3.2, true)


# Crisp analog clock renderer for Math o'clock questions
class ClockCanvas extends Control:
	var hour: int = 3

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.44
		draw_circle(c, r, Color("#fffdf7"))
		draw_arc(c, r, 0, TAU, 48, Color("#ff9f43"), 5.0, true)
		for i in range(12):
			var a := -PI * 0.5 + TAU * float(i) / 12.0
			var p1 := c + Vector2(cos(a), sin(a)) * (r * 0.80)
			var p2 := c + Vector2(cos(a), sin(a)) * (r * 0.92)
			draw_line(p1, p2, Color("#3d2c29"), 3.0 if i % 3 == 0 else 1.8, true)
		# Minute hand pointing to 12
		draw_line(c, c + Vector2(0, -r * 0.72), Color("#3b82f6"), 4.0, true)
		# Hour hand pointing to hour
		var ha := -PI * 0.5 + TAU * float(hour % 12) / 12.0
		draw_line(c, c + Vector2(cos(ha), sin(ha)) * (r * 0.50), Color("#ef4444"), 6.0, true)
		draw_circle(c, 5.5, Color("#3d2c29"))


# Joyful floating sparkles & confetti FX overlay
class FXBurst extends Control:
	var particles: Array = []
	var is_confetti: bool = false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func trigger_sparkles(origin: Vector2, count: int = 18) -> void:
		is_confetti = false
		var cols := [Color("#ffe066"), Color("#ff8fa3"), Color("#7bdff2"), Color("#9be7a8"), Color("#d4b8ff")]
		for _i in range(count):
			var ang := randf() * TAU
			var spd := randf_range(90.0, 260.0)
			particles.append({
				"pos": origin,
				"vel": Vector2(cos(ang), sin(ang)) * spd - Vector2(0, 70),
				"life": randf_range(0.55, 0.95),
				"max_life": 0.95,
				"size": randf_range(7.0, 14.0),
				"col": cols[randi() % cols.size()],
			})

	func trigger_confetti(width_px: float, count: int = 55) -> void:
		is_confetti = true
		var cols := [Color("#ff6b8b"), Color("#ffd93d"), Color("#6bcb77"), Color("#4d96ff"), Color("#c77dff"), Color("#ff9f43")]
		for _i in range(count):
			particles.append({
				"pos": Vector2(randf_range(20.0, maxf(100.0, width_px - 20.0)), randf_range(-160.0, -10.0)),
				"vel": Vector2(randf_range(-55.0, 55.0), randf_range(130.0, 270.0)),
				"life": randf_range(2.2, 3.6),
				"max_life": 3.6,
				"size": randf_range(9.0, 16.0),
				"rot": randf() * TAU,
				"rspd": randf_range(-6.0, 6.0),
				"col": cols[randi() % cols.size()],
			})

	func _process(delta: float) -> void:
		if particles.is_empty():
			return
		var kept: Array = []
		for p in particles:
			p["life"] -= delta
			if p["life"] > 0.0:
				p["pos"] += p["vel"] * delta
				p["vel"].y += (120.0 if is_confetti else 380.0) * delta
				if p.has("rot"):
					p["rot"] += p["rspd"] * delta
				kept.append(p)
		particles = kept
		queue_redraw()

	func _draw() -> void:
		for p in particles:
			var a := clampf(p["life"] / p["max_life"], 0.0, 1.0)
			var c: Color = p["col"]
			c.a = a
			var s: float = p["size"]
			var pos: Vector2 = p["pos"]
			if is_confetti:
				draw_rect(Rect2(pos - Vector2(s * 0.5, s * 0.35), Vector2(s, s * 0.65)), c)
			else:
				# 4-point star sparkle
				var pts := PackedVector2Array([
					pos + Vector2(0, -s),
					pos + Vector2(s * 0.32, -s * 0.32),
					pos + Vector2(s, 0),
					pos + Vector2(s * 0.32, s * 0.32),
					pos + Vector2(0, s),
					pos + Vector2(-s * 0.32, s * 0.32),
					pos + Vector2(-s, 0),
					pos + Vector2(-s * 0.32, -s * 0.32),
				])
				draw_colored_polygon(pts, c)
