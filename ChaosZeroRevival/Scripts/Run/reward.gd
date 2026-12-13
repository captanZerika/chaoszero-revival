extends Control
## Hadiah setelah battle / peti harta: gold, pilihan kartu, relik.

var hud: Hud
var cards_box: VBoxContainer
var continue_btn: Button
var kind: String = "battle"


func _ready() -> void:
	UIKit.add_background(self)
	hud = Hud.new(self)
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var rw: Dictionary = Game.run.get("reward", {"gold": 0, "kind": "battle"})
	kind = String(rw.get("kind", "battle"))
	var gold: int = int(rw.get("gold", 0))
	if kind == "treasure":
		gold = randi_range(40, 70)
	Game.add_gold(gold)
	hud.refresh()

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 22)
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_top = 110.0
	col.offset_bottom = -30.0
	var title_text: String = "Hadiah Battle"
	if kind == "treasure":
		title_text = "Peti Harta"
	elif kind == "elite":
		title_text = "Elite Dikalahkan!"
	elif kind == "boss":
		title_text = "Boss Dikalahkan!"
	col.add_child(UIKit.label(title_text, 56, UIKit.COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	if gold > 0:
		Sfx.play("coin")
		col.add_child(UIKit.label("+%d Gold" % gold, 36, UIKit.COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER))

	if kind == "elite" or kind == "boss" or kind == "treasure":
		var rid: String = Data.random_relic(Game.run["relics"])
		if rid != "":
			Game.add_relic(rid)
			hud.refresh()
			var rd: Dictionary = Data.RELICS[rid]
			var pc := PanelContainer.new()
			pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			pc.add_theme_stylebox_override("panel", UIKit.box(Color("#1d1a0c"), UIKit.COL_GOLD, 16, 3, 20))
			var rv := VBoxContainer.new()
			pc.add_child(rv)
			rv.add_child(UIKit.label("RELIK BARU: " + String(rd["name"]), 36, UIKit.COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER))
			rv.add_child(UIKit.label(String(rd["desc"]), 28, UIKit.COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER))
			col.add_child(pc)

	cards_box = VBoxContainer.new()
	cards_box.add_theme_constant_override("separation", 16)
	cards_box.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(cards_box)
	if kind != "treasure":
		_show_card_choices()

	continue_btn = UIKit.button("LANJUT", Vector2(360, 84), 36, UIKit.COL_ACCENT)
	continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_btn.pressed.connect(func() -> void: Game.finish_node())
	col.add_child(continue_btn)
	Game.back_requested.connect(func() -> void: UIKit.pause_menu(self, false))


func _show_card_choices() -> void:
	var count: int = 3
	if Game.has_relic("memory_shard"):
		count = 4
	var ids: Array = Data.random_card_choices(String(Game.run["char"]), count, kind == "elite" or kind == "boss")
	cards_box.add_child(UIKit.label("Pilih 1 kartu untuk ditambahkan ke deck", 30, UIKit.COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	cards_box.add_child(row)
	for id in ids:
		var cid: String = String(id)
		var cv: Button = UIKit.card_view({"id": cid, "up": false}, 1.15)
		cv.pressed.connect(func() -> void:
			Sfx.play("card")
			Game.add_card(cid)
			_clear_choices("Kartu %s ditambahkan ke deck." % String(Data.CARDS[cid]["name"])))
		row.add_child(cv)
	var skip: Button = UIKit.button("Lewati kartu", Vector2(300, 64), 28)
	skip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skip.pressed.connect(func() -> void: _clear_choices("Kartu dilewati."))
	cards_box.add_child(skip)


func _clear_choices(msg: String) -> void:
	for ch in cards_box.get_children():
		cards_box.remove_child(ch)
		ch.queue_free()
	cards_box.add_child(UIKit.label(msg, 32, UIKit.COL_GREEN, HORIZONTAL_ALIGNMENT_CENTER))
