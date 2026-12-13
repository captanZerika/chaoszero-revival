extends Control
## Peta run: pilih satu node di lantai saat ini. Autosave tiap kembali ke peta.

const NODE_INFO: Dictionary = {
	"battle": ["Battle", "#d9574f"],
	"elite": ["Elite", "#e0902f"],
	"event": ["Event", "#9a62d6"],
	"shop": ["Toko", "#f2c14e"],
	"rest": ["Rest", "#5fd38d"],
	"treasure": ["Harta", "#40b8e6"],
	"boss": ["BOSS", "#ff3d6e"],
}

var hud: Hud
var scroll: ScrollContainer


func _ready() -> void:
	Game.run["node"] = {}
	Game.save_run()
	UIKit.add_background(self)
	hud = Hud.new(self)
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var hint: Label = UIKit.label("Pilih jalurmu — geser ke samping untuk melihat lantai lain", 28, UIKit.COL_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hint.offset_top = 100.0
	hint.offset_bottom = 150.0
	scroll = ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_top = 160.0
	scroll.offset_bottom = -20.0
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	scroll.add_child(row)
	var cur: int = int(Game.run["floor"])
	var map: Array = Game.run["map"]
	var picked: Array = Game.run["picked"]
	for f in range(map.size()):
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(210, 0)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 18)
		col.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var head: Label = UIKit.label("Lantai %d" % (f + 1), 26, UIKit.COL_ACCENT if f == cur else UIKit.COL_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		col.add_child(head)
		var nodes: Array = map[f]
		for i in range(nodes.size()):
			col.add_child(_make_node_button(f, i, nodes[i], cur, picked))
		row.add_child(col)
		if f < map.size() - 1:
			var arrow: Label = UIKit.label(">", 40, Color("#2c3a5c"), HORIZONTAL_ALIGNMENT_CENTER)
			arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(arrow)
	Game.back_requested.connect(func() -> void: UIKit.pause_menu(self, false))
	await get_tree().process_frame
	await get_tree().process_frame
	scroll.scroll_horizontal = maxi(0, cur * 250 - 500)


func _make_node_button(f: int, i: int, node: Dictionary, cur: int, picked: Array) -> Button:
	var t: String = node["type"]
	var info: Array = NODE_INFO[t]
	var col: Color = Color.html(info[1])
	var b: Button = UIKit.button(String(info[0]), Vector2(190, 150), 30, col)
	if f < cur:
		b.disabled = true
		var was: bool = f < picked.size() and int(picked[f]) == i
		b.modulate = Color(1, 1, 1, 0.85 if was else 0.25)
		if was:
			b.text = String(info[0]) + "\n(selesai)"
			b.add_theme_font_size_override("font_size", 24)
	elif f > cur:
		b.disabled = true
		b.modulate = Color(1, 1, 1, 0.45)
	else:
		b.pressed.connect(func() -> void:
			Sfx.play("click")
			Game.choose_node(i))
		var tw: Tween = b.create_tween().set_loops()
		tw.tween_property(b, "scale", Vector2(1.05, 1.05), 0.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(b, "scale", Vector2(1.0, 1.0), 0.6).set_trans(Tween.TRANS_SINE)
		b.pivot_offset = Vector2(95, 75)
	return b
