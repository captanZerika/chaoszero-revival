extends Control
## Toko: beli kartu & relik, hapus kartu dengan Gold.

var hud: Hud
var remove_btn: Button


func _ready() -> void:
	UIKit.add_background(self, Color("#14110a"), Color("#231a0c"))
	hud = Hud.new(self)
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 20)
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_top = 100.0
	col.offset_bottom = -20.0
	col.add_child(UIKit.label("Toko Rongsokan", 52, UIKit.COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	col.add_child(row)
	var char_id: String = String(Game.run["char"])
	var rarities: Array = ["common", "common", "uncommon", "uncommon", "rare"]
	var used: Array = []
	for r in rarities:
		var pool: Array = Data.card_pool(char_id, String(r))
		pool.shuffle()
		var pick: String = ""
		for id in pool:
			if not used.has(id):
				pick = String(id)
				break
		if pick == "":
			continue
		used.append(pick)
		var base: int = 50
		if r == "uncommon":
			base = 80
		elif r == "rare":
			base = 150
		row.add_child(_card_item(pick, base + randi_range(-8, 8)))

	var rrow := HBoxContainer.new()
	rrow.alignment = BoxContainer.ALIGNMENT_CENTER
	rrow.add_theme_constant_override("separation", 20)
	col.add_child(rrow)
	var owned: Array = (Game.run["relics"] as Array).duplicate()
	for i in range(2):
		var rid: String = Data.random_relic(owned)
		if rid == "":
			break
		owned.append(rid)
		var price: int = 150
		match String(Data.RELICS[rid]["rarity"]):
			"uncommon": price = 200
			"rare": price = 280
		rrow.add_child(_relic_item(rid, price))
	remove_btn = UIKit.button("", Vector2(420, 110), 28, UIKit.COL_RED)
	remove_btn.pressed.connect(_on_remove)
	rrow.add_child(remove_btn)
	_update_remove_btn()

	var leave: Button = UIKit.button("TINGGALKAN TOKO", Vector2(420, 80), 32, UIKit.COL_ACCENT)
	leave.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	leave.pressed.connect(func() -> void: Game.finish_node())
	col.add_child(leave)
	Game.back_requested.connect(func() -> void: UIKit.pause_menu(self, false))


func _can_pay(price: int) -> bool:
	if int(Game.run["gold"]) < price:
		UIKit.toast(self, "Gold tidak cukup")
		Sfx.play("deny")
		return false
	return true


func _pay(price: int) -> void:
	Game.add_gold(-price)
	Sfx.play("coin")
	hud.refresh()
	_update_remove_btn()


func _card_item(id: String, price: int) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	var cv: Button = UIKit.card_view({"id": id, "up": false}, 0.95)
	cv.mouse_filter = Control.MOUSE_FILTER_PASS
	vb.add_child(cv)
	var buy: Button = UIKit.button("Beli  %d G" % price, Vector2(0, 64), 28, UIKit.COL_GOLD)
	buy.pressed.connect(func() -> void:
		if _can_pay(price):
			_pay(price)
			Game.add_card(id)
			buy.text = "Terjual"
			buy.disabled = true)
	vb.add_child(buy)
	return vb


func _relic_item(id: String, price: int) -> PanelContainer:
	var rd: Dictionary = Data.RELICS[id]
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(420, 0)
	pc.add_theme_stylebox_override("panel", UIKit.box(Color("#1d1a0c"), UIKit.COL_GOLD, 16, 3, 16))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)
	vb.add_child(UIKit.label("RELIK: " + String(rd["name"]), 28, UIKit.COL_GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	vb.add_child(UIKit.wrap_label(String(rd["desc"]), 24, UIKit.COL_TEXT))
	var buy: Button = UIKit.button("Beli  %d G" % price, Vector2(0, 64), 28, UIKit.COL_GOLD)
	buy.pressed.connect(func() -> void:
		if _can_pay(price):
			_pay(price)
			Game.add_relic(id)
			buy.text = "Terjual"
			buy.disabled = true
			hud.refresh())
	vb.add_child(buy)
	return pc


func _update_remove_btn() -> void:
	var cost: int = Game.remove_cost()
	remove_btn.text = "Hapus 1 kartu\n%d Gold" % cost
	remove_btn.disabled = int(Game.run["gold"]) < cost or (Game.run["deck"] as Array).size() <= 5


func _on_remove() -> void:
	var cost: int = Game.remove_cost()
	if int(Game.run["gold"]) < cost:
		return
	UIKit.card_grid(self, "Pilih kartu yang dihapus (%d Gold)" % cost, Game.run["deck"], func(idx: int) -> void:
		_pay(cost)
		(Game.run["deck"] as Array).remove_at(idx)
		Game.run["removed"] = int(Game.run.get("removed", 0)) + 1
		_update_remove_btn()
		UIKit.toast(self, "Kartu dihapus"), "Batal", true)
