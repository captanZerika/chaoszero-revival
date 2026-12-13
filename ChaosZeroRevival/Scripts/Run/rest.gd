extends Control
## Titik Simpan: istirahat (pulih), tempa (upgrade), atau hapus kartu. Pilih salah satu.

var hud: Hud
var col: VBoxContainer
var done: bool = false


func _ready() -> void:
	UIKit.add_background(self, Color("#0a1410"), Color("#102a1f"))
	hud = Hud.new(self)
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	col = VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 26)
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_top = 100.0
	col.offset_bottom = -20.0
	col.add_child(UIKit.label("Titik Simpan", 56, UIKit.COL_GREEN, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label("Sebuah tempat aman di tengah kekacauan. Pilih satu.", 30, UIKit.COL_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var heal_amt: int = int(float(Game.run["max_hp"]) * 0.3)
	var opts: Array = [
		["Istirahat\nPulihkan %d HP" % heal_amt, _on_rest.bind(heal_amt)],
		["Tempa\nUpgrade 1 kartu", _on_upgrade],
		["Hapus\nBuang 1 kartu dari deck", _on_remove],
	]
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 30)
	col.add_child(row)
	for o in opts:
		var b: Button = UIKit.button(String(o[0]), Vector2(480, 220), 36, UIKit.COL_GREEN)
		b.pressed.connect(o[1])
		row.add_child(b)
	Game.back_requested.connect(func() -> void: UIKit.pause_menu(self, false))


func _finish(msg: String) -> void:
	done = true
	hud.refresh()
	for ch in col.get_children():
		col.remove_child(ch)
		ch.queue_free()
	col.add_child(UIKit.label("Titik Simpan", 56, UIKit.COL_GREEN, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label(msg, 36, UIKit.COL_TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var go: Button = UIKit.button("LANJUT", Vector2(360, 84), 36, UIKit.COL_ACCENT)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func() -> void: Game.finish_node())
	col.add_child(go)


func _on_rest(amt: int) -> void:
	if done:
		return
	Game.heal(amt)
	Sfx.play("heal")
	_finish("HP dipulihkan %d." % amt)


func _on_upgrade() -> void:
	if done:
		return
	var deck: Array = Game.run["deck"]
	UIKit.card_grid(self, "Pilih kartu untuk di-upgrade", deck, func(idx: int) -> void:
		(deck[idx] as Dictionary)["up"] = true
		Sfx.play("buff")
		_finish("Kartu berhasil di-upgrade."), "Batal", true, true)


func _on_remove() -> void:
	if done:
		return
	var deck: Array = Game.run["deck"]
	if deck.size() <= 5:
		UIKit.toast(self, "Deck terlalu kecil untuk dikurangi")
		return
	UIKit.card_grid(self, "Pilih kartu yang dibuang", deck, func(idx: int) -> void:
		deck.remove_at(idx)
		Sfx.play("kill")
		_finish("Kartu dibuang dari deck."), "Batal", true)
