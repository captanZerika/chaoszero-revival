class_name UIKit
extends RefCounted
## Kumpulan helper UI (semua dibuat lewat kode agar mudah dirawat & ramah sentuhan Android).

const COL_BG_TOP := Color("#0b1020")
const COL_BG_BOT := Color("#141c36")
const COL_TEXT := Color("#e6f1ff")
const COL_DIM := Color("#8d99ae")
const COL_ACCENT := Color("#40b8e6")
const COL_GOLD := Color("#f2c14e")
const COL_RED := Color("#e0605a")
const COL_GREEN := Color("#5fd38d")

const CARD_SIZE := Vector2(226, 306)


static func box(bg: Color, border: Color = Color(0, 0, 0, 0), radius: int = 12, bw: int = 0, margin: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	return s


static func _circle_texture(d: int, col: Color) -> ImageTexture:
	var img := Image.create(d, d, false, Image.FORMAT_RGBA8)
	var c: float = float(d) / 2.0
	for y in range(d):
		for x in range(d):
			var dist: float = Vector2(float(x) + 0.5 - c, float(y) + 0.5 - c).length()
			var a: float = clampf(c - dist, 0.0, 1.0)
			img.set_pixel(x, y, Color(col.r, col.g, col.b, a))
	return ImageTexture.create_from_image(img)


static func build_theme() -> Theme:
	var th := Theme.new()
	th.default_font_size = 28
	th.set_stylebox("normal", "Button", box(Color("#1b2742"), Color("#36528a"), 12, 2, 14))
	th.set_stylebox("hover", "Button", box(Color("#243558"), Color("#5fa8e8"), 12, 2, 14))
	th.set_stylebox("pressed", "Button", box(Color("#2f4a7c"), Color("#8fd0ff"), 12, 2, 14))
	th.set_stylebox("disabled", "Button", box(Color("#131a2c"), Color("#252f48"), 12, 2, 14))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", COL_TEXT)
	th.set_color("font_hover_color", "Button", Color.WHITE)
	th.set_color("font_pressed_color", "Button", Color.WHITE)
	th.set_color("font_disabled_color", "Button", Color("#56627d"))
	th.set_stylebox("panel", "PanelContainer", box(Color("#10182d"), Color("#2c4272"), 16, 2, 22))
	th.set_color("font_color", "Label", COL_TEXT)
	th.set_stylebox("background", "ProgressBar", box(Color("#0a0f1c"), Color("#2c3a5c"), 8, 2, 0))
	th.set_stylebox("fill", "ProgressBar", box(COL_ACCENT, Color(0, 0, 0, 0), 8, 0, 0))
	var track: StyleBoxFlat = box(Color("#0a0f1c"), Color("#2c3a5c"), 8, 2, 8)
	var fill: StyleBoxFlat = box(COL_ACCENT, Color(0, 0, 0, 0), 8, 0, 8)
	th.set_stylebox("slider", "HSlider", track)
	th.set_stylebox("grabber_area", "HSlider", fill)
	th.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var knob: ImageTexture = _circle_texture(52, Color("#dff3ff"))
	th.set_icon("grabber", "HSlider", knob)
	th.set_icon("grabber_highlight", "HSlider", knob)
	th.set_icon("grabber_disabled", "HSlider", knob)
	return th


static func button(text: String, min_size: Vector2 = Vector2(300, 72), fsize: int = 30, accent: Color = Color(0, 0, 0, 0)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fsize)
	if accent.a > 0.0:
		b.add_theme_stylebox_override("normal", box(accent.darkened(0.55), accent, 12, 2, 14))
		b.add_theme_stylebox_override("hover", box(accent.darkened(0.4), accent.lightened(0.2), 12, 2, 14))
		b.add_theme_stylebox_override("pressed", box(accent.darkened(0.25), accent.lightened(0.4), 12, 2, 14))
		b.add_theme_stylebox_override("disabled", box(Color("#131a2c"), Color("#252f48"), 12, 2, 14))
	return b


static func label(text: String, fsize: int = 28, color: Color = Color("#e6f1ff"), align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align as HorizontalAlignment
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func wrap_label(text: String, fsize: int = 26, color: Color = Color("#e6f1ff"), align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l: Label = label(text, fsize, color, align)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func add_background(parent: Control, top: Color = COL_BG_TOP, bottom: Color = COL_BG_BOT) -> void:
	var g := Gradient.new()
	g.set_color(0, top)
	g.set_color(1, bottom)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 256
	var tr := TextureRect.new()
	tr.texture = gt
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var strip := ColorRect.new()
	strip.color = COL_ACCENT
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	strip.offset_bottom = 6.0


# ------------------------------------------------------------------ modal
static func modal(parent: Node, width: float = 900.0) -> Dictionary:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.74)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0)
	center.add_child(panel)
	var box_v := VBoxContainer.new()
	box_v.add_theme_constant_override("separation", 18)
	panel.add_child(box_v)
	return {"root": dim, "box": box_v}


static func message(parent: Node, title: String, body: String, on_close: Callable = Callable(), btn_text: String = "OK") -> void:
	var m: Dictionary = modal(parent, 900.0)
	var vb: VBoxContainer = m["box"]
	vb.add_child(label(title, 40, COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(wrap_label(body, 28, COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var b: Button = button(btn_text, Vector2(300, 76), 30, COL_ACCENT)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var root: Control = m["root"]
	b.pressed.connect(func() -> void:
		root.queue_free()
		if not on_close.is_null():
			on_close.call())
	vb.add_child(b)


static func confirm(parent: Node, title: String, body: String, on_yes: Callable, yes_text: String = "Ya", no_text: String = "Batal") -> void:
	var m: Dictionary = modal(parent, 900.0)
	var vb: VBoxContainer = m["box"]
	var root: Control = m["root"]
	vb.add_child(label(title, 40, COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(wrap_label(body, 28, COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	var no: Button = button(no_text, Vector2(280, 76), 30)
	no.pressed.connect(func() -> void: root.queue_free())
	var yes: Button = button(yes_text, Vector2(280, 76), 30, COL_RED)
	yes.pressed.connect(func() -> void:
		root.queue_free()
		on_yes.call())
	row.add_child(no)
	row.add_child(yes)
	vb.add_child(row)


static func toast(parent: Node, text: String) -> void:
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.anchor_left = 0.0
	holder.anchor_right = 1.0
	holder.anchor_top = 0.5
	holder.anchor_bottom = 0.5
	holder.offset_top = -10.0
	holder.offset_bottom = 70.0
	holder.z_index = 50
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", box(Color(0.05, 0.08, 0.16, 0.92), COL_ACCENT, 14, 2, 14))
	p.add_child(label(text, 30, COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	holder.add_child(p)
	parent.add_child(holder)
	var tw: Tween = holder.create_tween()
	tw.tween_interval(1.1)
	tw.tween_property(holder, "modulate:a", 0.0, 0.35)
	tw.tween_callback(holder.queue_free)


# ------------------------------------------------------------------ kartu
static func type_color(t: String) -> Color:
	match t:
		"attack": return Color("#d9574f")
		"skill": return Color("#3f86c8")
		"power": return Color("#9a62d6")
	return Color("#6b7280")


static func rarity_color(r: String) -> Color:
	match r:
		"uncommon": return Color("#4fc3b0")
		"rare": return Color("#f2c14e")
		"curse": return Color("#555a66")
	return Color("#8d99ae")


static func type_name(t: String) -> String:
	match t:
		"attack": return "SERANGAN"
		"skill": return "SKILL"
		"power": return "POWER"
	return "KUTUKAN"


static func card_view(inst: Dictionary, scale: float = 1.0) -> Button:
	var c: Dictionary = Data.get_card(inst)
	var sz: Vector2 = CARD_SIZE * scale
	var b := Button.new()
	b.custom_minimum_size = sz
	b.size = sz
	b.focus_mode = Control.FOCUS_NONE
	var tcol: Color = type_color(String(c["type"]))
	var rcol: Color = rarity_color(String(c["rarity"]))
	var bg: Color = tcol.darkened(0.7)
	var r: int = int(14.0 * scale)
	b.add_theme_stylebox_override("normal", box(bg, rcol, r, 3, 0))
	b.add_theme_stylebox_override("hover", box(bg.lightened(0.1), rcol.lightened(0.3), r, 3, 0))
	b.add_theme_stylebox_override("pressed", box(bg.lightened(0.18), Color.WHITE, r, 3, 0))
	b.add_theme_stylebox_override("disabled", box(bg.darkened(0.3), rcol.darkened(0.4), r, 3, 0))
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", int(6.0 * scale))
	b.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(12.0 * scale))
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", int(8.0 * scale))
	vb.add_child(top)
	var cost_l := Label.new()
	cost_l.text = str(c["cost"]) if not bool(c["unplayable"]) else "X"
	cost_l.add_theme_font_size_override("font_size", int(32.0 * scale))
	cost_l.custom_minimum_size = Vector2(54, 54) * scale
	cost_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cost_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_l.add_theme_stylebox_override("normal", box(tcol, Color.WHITE, 40, 2, 2))
	top.add_child(cost_l)
	var name_l: Label = label(String(c["name"]), int(26.0 * scale), Color.WHITE)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if bool(c["up"]):
		name_l.add_theme_color_override("font_color", COL_GREEN)
	top.add_child(name_l)
	vb.add_child(label(type_name(String(c["type"])), int(18.0 * scale), tcol.lightened(0.35), HORIZONTAL_ALIGNMENT_CENTER))
	var art := AvatarView.new(tcol.lightened(0.1), (c["id"] as String).hash() % 4, 70.0 * scale)
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(art)
	var desc: Label = wrap_label(String(c["text"]), int(22.0 * scale), COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vb.add_child(desc)
	return b


## Modal grid kartu. on_pick(index_asli) dipanggil jika kartu diketuk (kosongkan untuk mode lihat saja).
static func card_grid(parent: Node, title: String, cards: Array, on_pick: Callable = Callable(), cancel_text: String = "Tutup", sorted: bool = false, only_upgradable: bool = false) -> void:
	var m: Dictionary = modal(parent, 1560.0)
	var vb: VBoxContainer = m["box"]
	var root: Control = m["root"]
	vb.add_child(label(title, 40, COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	var order: Array = []
	for i in range(cards.size()):
		if only_upgradable and not Data.can_upgrade(cards[i]):
			continue
		order.append(i)
	if sorted:
		order.sort_custom(func(a: int, b: int) -> bool:
			var na: String = Data.CARDS[cards[a]["id"]]["name"]
			var nb: String = Data.CARDS[cards[b]["id"]]["name"]
			return na < nb)
	if order.is_empty():
		vb.add_child(wrap_label("Tidak ada kartu yang bisa dipilih.", 30, COL_DIM))
	else:
		var sc := ScrollContainer.new()
		sc.custom_minimum_size = Vector2(0, 600)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		vb.add_child(sc)
		var cc := CenterContainer.new()
		cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(cc)
		var grid := GridContainer.new()
		grid.columns = 7
		grid.add_theme_constant_override("h_separation", 14)
		grid.add_theme_constant_override("v_separation", 14)
		cc.add_child(grid)
		for idx in order:
			var cv: Button = card_view(cards[idx], 0.78)
			if on_pick.is_null():
				cv.mouse_filter = Control.MOUSE_FILTER_PASS
			else:
				var captured: int = idx
				cv.pressed.connect(func() -> void:
					root.queue_free()
					on_pick.call(captured))
			grid.add_child(cv)
	var close: Button = button(cancel_text, Vector2(300, 72), 30)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void: root.queue_free())
	vb.add_child(close)


static func relic_list(parent: Node) -> void:
	var m: Dictionary = modal(parent, 1000.0)
	var vb: VBoxContainer = m["box"]
	var root: Control = m["root"]
	vb.add_child(label("Relik", 40, COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	var relics: Array = Game.run.get("relics", [])
	if relics.is_empty():
		vb.add_child(wrap_label("Belum punya relik. Kalahkan elite atau buka peti harta!", 28, COL_DIM))
	for id in relics:
		var rd: Dictionary = Data.RELICS[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		row.add_child(label(String(rd["name"]), 30, COL_GOLD))
		var d: Label = wrap_label(String(rd["desc"]), 26, COL_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(d)
		vb.add_child(row)
	var close: Button = button("Tutup", Vector2(300, 72), 30)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void: root.queue_free())
	vb.add_child(close)


# ------------------------------------------------------------------ pengaturan & jeda
static func settings_modal(parent: Node) -> void:
	var m: Dictionary = modal(parent, 1000.0)
	var vb: VBoxContainer = m["box"]
	var root: Control = m["root"]
	vb.add_child(label("Pengaturan", 40, COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	for key in ["music", "sfx"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		var nm: Label = label("Musik" if key == "music" else "Efek suara", 30)
		nm.custom_minimum_size = Vector2(240, 0)
		row.add_child(nm)
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(Game.settings[key])
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.custom_minimum_size = Vector2(0, 60)
		var k: String = key
		sl.value_changed.connect(func(v: float) -> void:
			Game.settings[k] = v
			Sfx.apply_volumes())
		row.add_child(sl)
		vb.add_child(row)
	vb.add_child(_toggle_row("Guncangan layar", "shake"))
	vb.add_child(_toggle_row("Getar (haptic)", "vibrate"))
	var sp_row := HBoxContainer.new()
	sp_row.add_theme_constant_override("separation", 20)
	var sp_l: Label = label("Kecepatan battle", 30)
	sp_l.custom_minimum_size = Vector2(240, 0)
	sp_row.add_child(sp_l)
	var sp_b: Button = button("%sx" % str(Game.settings["speed"]), Vector2(200, 64), 30)
	sp_b.pressed.connect(func() -> void:
		var cur: float = float(Game.settings["speed"])
		var nxt: float = 1.5 if cur < 1.4 else (2.0 if cur < 1.9 else 1.0)
		Game.settings["speed"] = nxt
		sp_b.text = "%sx" % str(nxt))
	sp_row.add_child(sp_b)
	vb.add_child(sp_row)
	var fps_row := HBoxContainer.new()
	fps_row.add_theme_constant_override("separation", 20)
	var fps_l: Label = label("Frame rate (30 = hemat baterai)", 30)
	fps_l.custom_minimum_size = Vector2(540, 0)
	fps_row.add_child(fps_l)
	var fps_b: Button = button("%d FPS" % int(Game.settings["fps"]), Vector2(200, 64), 30)
	fps_b.pressed.connect(func() -> void:
		Game.settings["fps"] = 60 if int(Game.settings["fps"]) == 30 else 30
		Game.apply_fps()
		fps_b.text = "%d FPS" % int(Game.settings["fps"]))
	fps_row.add_child(fps_b)
	vb.add_child(fps_row)
	var close: Button = button("Selesai", Vector2(300, 76), 30, COL_ACCENT)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void:
		Game.save_settings()
		root.queue_free())
	vb.add_child(close)


static func _toggle_row(text: String, key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var l: Label = label(text, 30)
	l.custom_minimum_size = Vector2(440, 0)
	row.add_child(l)
	var b: Button = button("", Vector2(200, 64), 30)
	b.toggle_mode = true
	b.button_pressed = bool(Game.settings[key])
	b.text = "ON" if b.button_pressed else "OFF"
	b.toggled.connect(func(on: bool) -> void:
		Game.settings[key] = on
		b.text = "ON" if on else "OFF")
	row.add_child(b)
	return row


static func pause_menu(parent: Node, in_battle: bool = false) -> void:
	var m: Dictionary = modal(parent, 700.0)
	var vb: VBoxContainer = m["box"]
	var root: Control = m["root"]
	vb.add_child(label("Jeda", 44, COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	var resume: Button = button("Lanjutkan", Vector2(500, 80), 32, COL_ACCENT)
	resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	resume.pressed.connect(func() -> void: root.queue_free())
	vb.add_child(resume)
	var st: Button = button("Pengaturan", Vector2(500, 80), 32)
	st.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	st.pressed.connect(func() -> void: settings_modal(parent))
	vb.add_child(st)
	var mm: Button = button("Menu Utama", Vector2(500, 80), 32, COL_RED)
	mm.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mm.pressed.connect(func() -> void:
		var msg: String = "Progres tersimpan di awal node terakhir."
		if in_battle:
			msg = "Battle ini akan dibatalkan. Run kembali ke titik simpan terakhir (sebelum memilih node ini)."
		confirm(parent, "Kembali ke menu?", msg, func() -> void: Game.goto(Game.SCENE_MENU)))
	vb.add_child(mm)
