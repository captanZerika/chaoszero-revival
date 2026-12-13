extends Control
## Pilih karakter (Examiner) sebelum memulai run baru.

var chosen: String = "kael"
var cards: Dictionary = {}
var info: Label
var start_btn: Button


func _ready() -> void:
	UIKit.add_background(self)
	var title: Label = UIKit.label("Pilih Karakter", 56, UIKit.COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 40.0
	title.offset_bottom = 120.0
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 40)
	add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_top = 140.0
	row.offset_bottom = -200.0
	for id in ["kael", "lyra", "nox"]:
		row.add_child(_make_card(String(id)))
	info = UIKit.wrap_label("", 28, UIKit.COL_TEXT)
	add_child(info)
	info.anchor_top = 1.0
	info.anchor_bottom = 1.0
	info.anchor_right = 1.0
	info.offset_top = -190.0
	info.offset_bottom = -110.0
	info.offset_left = 120.0
	info.offset_right = -120.0
	var back: Button = UIKit.button("Kembali", Vector2(260, 76), 30)
	add_child(back)
	back.anchor_top = 1.0
	back.anchor_bottom = 1.0
	back.offset_left = 40.0
	back.offset_right = 300.0
	back.offset_top = -100.0
	back.offset_bottom = -24.0
	back.pressed.connect(func() -> void: Game.goto(Game.SCENE_MENU))
	start_btn = UIKit.button("MULAI RUN", Vector2(360, 84), 36, UIKit.COL_GOLD)
	add_child(start_btn)
	start_btn.anchor_left = 1.0
	start_btn.anchor_right = 1.0
	start_btn.anchor_top = 1.0
	start_btn.anchor_bottom = 1.0
	start_btn.offset_left = -400.0
	start_btn.offset_right = -40.0
	start_btn.offset_top = -108.0
	start_btn.offset_bottom = -24.0
	start_btn.pressed.connect(func() -> void:
		Game.new_run(chosen)
		Game.goto(Game.SCENE_MAP))
	Game.back_requested.connect(func() -> void: Game.goto(Game.SCENE_MENU))
	_select(chosen)


func _make_card(id: String) -> Button:
	var ch: Dictionary = Data.CHARACTERS[id]
	var col: Color = Color.html(ch["color"])
	var b := Button.new()
	b.custom_minimum_size = Vector2(520, 0)
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	cards[id] = b
	b.pressed.connect(func() -> void:
		Sfx.play("click")
		_select(id))
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 10)
	b.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
	var av := AvatarView.new(col, int(ch["kind"]), 200.0, true)
	av.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(av)
	vb.add_child(UIKit.label(String(ch["name"]), 52, col.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(UIKit.label("%s  •  HP %d" % [ch["title"], int(ch["hp"])], 28, UIKit.COL_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var d: Label = UIKit.wrap_label(String(ch["desc"]), 26, UIKit.COL_TEXT)
	vb.add_child(d)
	var eg: Label = UIKit.wrap_label("EGO — %s:\n%s" % [ch["ego"]["name"], ch["ego"]["text"]], 24, Color("#c490ff"))
	vb.add_child(eg)
	return b


func _select(id: String) -> void:
	chosen = id
	for k in cards.keys():
		var b: Button = cards[k]
		var col: Color = Color.html(Data.CHARACTERS[k]["color"])
		var on: bool = k == id
		var bg: Color = col.darkened(0.8) if on else Color("#0f1528")
		var br: Color = col if on else Color("#2a3556")
		var bw: int = 6 if on else 2
		b.add_theme_stylebox_override("normal", UIKit.box(bg, br, 22, bw, 0))
		b.add_theme_stylebox_override("hover", UIKit.box(bg.lightened(0.05), br.lightened(0.2), 22, bw, 0))
		b.add_theme_stylebox_override("pressed", UIKit.box(bg.lightened(0.1), Color.WHITE, 22, bw, 0))
	var ch: Dictionary = Data.CHARACTERS[id]
	var names: PackedStringArray = PackedStringArray()
	for pair in ch["start"]:
		var p: Array = pair
		names.append("%dx %s" % [int(p[1]), String(Data.CARDS[p[0]]["name"])])
	info.text = "Deck awal: " + ", ".join(names)
