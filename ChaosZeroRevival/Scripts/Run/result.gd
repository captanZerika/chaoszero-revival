extends Control
## Layar hasil: chapter selesai (lanjut / akhiri) atau run berakhir (menang/kalah).


func _ready() -> void:
	var res: Dictionary = Game.last_result
	var ended: bool = bool(res.get("ended", true))
	var won: bool = bool(res.get("won", false))
	if won and not ended:
		UIKit.add_background(self, Color("#1a1405"), Color("#33260a"))
	elif won:
		UIKit.add_background(self, Color("#1a1405"), Color("#33260a"))
	else:
		UIKit.add_background(self, Color("#1a0808"), Color("#2c0f14"))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 22)
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 300.0
	col.offset_right = -300.0

	if won and not ended:
		var ch: int = int(Game.run.get("chapter", 1))
		Sfx.play("win")
		col.add_child(UIKit.label("CHAPTER %d SELESAI!" % ch, 76, UIKit.COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		col.add_child(UIKit.wrap_label("Sang boss telah tumbang. Lanjut ke Chapter %d? Musuh akan lebih kuat, tapi kamu pulih 40%% HP dan deck/relikmu dibawa serta." % (ch + 1), 32, UIKit.COL_TEXT))
		var next: Button = UIKit.button("LANJUT KE CHAPTER %d" % (ch + 1), Vector2(640, 90), 36, UIKit.COL_GOLD)
		next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		next.pressed.connect(func() -> void: Game.next_chapter())
		col.add_child(next)
		var stop: Button = UIKit.button("Akhiri run (Menang)", Vector2(640, 80), 32)
		stop.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		stop.pressed.connect(func() -> void: Game.end_run(true))
		col.add_child(stop)
		return

	if won:
		Sfx.play("win")
	col.add_child(UIKit.label("KEMENANGAN!" if won else "RUN BERAKHIR", 80, UIKit.COL_GOLD if won else UIKit.COL_RED, HORIZONTAL_ALIGNMENT_CENTER))
	var cname: String = String(Data.CHARACTERS[res.get("char", "kael")]["name"])
	var st: Dictionary = res.get("stats", {})
	var lines: PackedStringArray = PackedStringArray([
		"Karakter: %s" % cname,
		"Chapter %d  •  Lantai %d" % [int(res.get("chapter", 1)), int(res.get("floor", 0))],
		"Battle dimenangkan: %d" % int(st.get("battles", 0)),
		"Gold: %d   Kartu: %d   Relik: %d" % [int(res.get("gold", 0)), int(res.get("deck", 0)), int(res.get("relics", 0))],
	])
	col.add_child(UIKit.wrap_label("\n".join(lines), 34, UIKit.COL_TEXT))
	var again: Button = UIKit.button("MAIN LAGI", Vector2(520, 88), 36, UIKit.COL_ACCENT)
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(func() -> void: Game.goto(Game.SCENE_SELECT))
	col.add_child(again)
	var menu: Button = UIKit.button("Menu Utama", Vector2(520, 80), 32)
	menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu.pressed.connect(func() -> void: Game.goto(Game.SCENE_MENU))
	col.add_child(menu)
	Game.back_requested.connect(func() -> void: Game.goto(Game.SCENE_MENU))
