extends Control
## Event acak dengan pilihan berisiko / menguntungkan.

const EVENT_IDS: Array = ["terminal", "mirror", "wanderer", "altar", "rift"]

var hud: Hud
var col: VBoxContainer
var event_id: String = ""


func _ready() -> void:
	UIKit.add_background(self, Color("#120d1f"), Color("#1f1433"))
	hud = Hud.new(self)
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	col = VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 22)
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_top = 100.0
	col.offset_bottom = -20.0
	col.offset_left = 260.0
	col.offset_right = -260.0
	event_id = EVENT_IDS[randi() % EVENT_IDS.size()]
	_show_event()
	Game.back_requested.connect(func() -> void: UIKit.pause_menu(self, false))


func _title_text() -> Array:
	match event_id:
		"terminal":
			return ["Terminal Terbengkalai", "Sebuah terminal tua masih berpendar di reruntuhan. Layarnya menampilkan akses ke brankas data yang terkunci."]
		"mirror":
			return ["Cermin Berbisik", "Cermin retak itu berbisik menawarkan kekuatan... untuk harga yang tidak disebutkan."]
		"wanderer":
			return ["Pengembara Terluka", "Seorang pengembara tergeletak di tepi jalan, tasnya penuh perbekalan. Ia menatapmu lemah."]
		"altar":
			return ["Altar Bercahaya", "Altar kecil memancarkan cahaya hangat. Ukiran di dasarnya meminta persembahan."]
	return ["Retakan Chaos", "Sebuah retakan dimensi berdenyut di udara. Energi mentahnya memanggil siapa pun yang berani."]


func _options() -> Array:
	var gold: int = int(Game.run["gold"])
	var hp: int = int(Game.run["hp"])
	match event_id:
		"terminal":
			return [
				{"t": "Retas brankas  (-8 HP, +80 Gold)", "ok": hp > 8, "f": _terminal_hack},
				{"t": "Cari suku cadang  (dapat 1 kartu acak)", "ok": true, "f": _terminal_card},
				{"t": "Tinggalkan", "ok": true, "f": _leave},
			]
		"mirror":
			return [
				{"t": "Sentuh cermin  (dapat relik, tapi +1 kartu kutukan)", "ok": true, "f": _mirror_touch},
				{"t": "Bayar 40 Gold  (upgrade 1 kartu acak)", "ok": gold >= 40, "f": _mirror_pay},
				{"t": "Pergi", "ok": true, "f": _leave},
			]
		"wanderer":
			return [
				{"t": "Bantu  (-20 Gold, +6 Max HP, pulih 15 HP)", "ok": gold >= 20, "f": _wanderer_help},
				{"t": "Rampok  (+60 Gold, +1 kartu kutukan)", "ok": true, "f": _wanderer_rob},
				{"t": "Abaikan", "ok": true, "f": _leave},
			]
		"altar":
			return [
				{"t": "Persembahkan 10 HP  (hapus 1 kartu)", "ok": hp > 10 and (Game.run["deck"] as Array).size() > 5, "f": _altar_offer},
				{"t": "Berdoa  (pulihkan 25% HP)", "ok": true, "f": _altar_pray},
				{"t": "Pergi", "ok": true, "f": _leave},
			]
	return [
		{"t": "Masuki retakan  (50%: +100 Gold / 50%: -15 HP)", "ok": hp > 15, "f": _rift_gamble},
		{"t": "Segel retakan  (aman: +20 Gold)", "ok": true, "f": _rift_seal},
		{"t": "Menjauh", "ok": true, "f": _leave},
	]


func _show_event() -> void:
	for ch in col.get_children():
		col.remove_child(ch)
		ch.queue_free()
	var tt: Array = _title_text()
	col.add_child(UIKit.label(String(tt[0]), 56, Color("#c490ff"), HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.wrap_label(String(tt[1]), 32, UIKit.COL_TEXT))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 16)
	col.add_child(sp)
	for o in _options():
		var b: Button = UIKit.button(String(o["t"]), Vector2(0, 96), 30, Color("#9a62d6"))
		b.disabled = not bool(o["ok"])
		var fn: Callable = o["f"]
		b.pressed.connect(func() -> void:
			Sfx.play("click")
			_result(String(fn.call())))
		col.add_child(b)


func _result(text: String) -> void:
	hud.refresh()
	for ch in col.get_children():
		col.remove_child(ch)
		ch.queue_free()
	var tt: Array = _title_text()
	col.add_child(UIKit.label(String(tt[0]), 56, Color("#c490ff"), HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.wrap_label(text, 34, UIKit.COL_TEXT))
	var go: Button = UIKit.button("LANJUT", Vector2(360, 84), 36, UIKit.COL_ACCENT)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func() -> void: Game.finish_node())
	col.add_child(go)


func _upgrade_random() -> String:
	var deck: Array = Game.run["deck"]
	var idxs: Array = []
	for i in range(deck.size()):
		if Data.can_upgrade(deck[i]):
			idxs.append(i)
	if idxs.is_empty():
		return ""
	var pick: int = idxs[randi() % idxs.size()]
	(deck[pick] as Dictionary)["up"] = true
	return String(Data.CARDS[deck[pick]["id"]]["name"])


# --- aksi ---
func _leave() -> String:
	return "Kamu melanjutkan perjalanan tanpa menoleh."


func _terminal_hack() -> String:
	Game.lose_hp(8)
	Game.add_gold(80)
	Sfx.play("coin")
	return "Sengatan listrik menyakitkan, tapi brankas terbuka. Kamu mendapat 80 Gold (-8 HP)."


func _terminal_card() -> String:
	var id: String = Data.random_card_id(String(Game.run["char"]), false)
	Game.add_card(id)
	return "Kamu menemukan kartu: %s." % String(Data.CARDS[id]["name"])


func _mirror_touch() -> String:
	var rid: String = Data.random_relic(Game.run["relics"])
	Game.add_card("static_noise")
	if rid == "":
		return "Cermin hanya memberi bisikan kosong. Sebuah kutukan (Static Noise) menempel di deckmu."
	Game.add_relic(rid)
	Sfx.play("buff")
	return "Kamu mendapat relik: %s! Namun sebuah kutukan (Static Noise) menempel di deckmu." % String(Data.RELICS[rid]["name"])


func _mirror_pay() -> String:
	Game.add_gold(-40)
	var n: String = _upgrade_random()
	if n == "":
		return "Cermin bergetar, tapi tak ada kartu yang bisa ditingkatkan."
	Sfx.play("buff")
	return "Kartu %s bersinar dan ter-upgrade." % n


func _wanderer_help() -> String:
	Game.add_gold(-20)
	Game.run["max_hp"] = int(Game.run["max_hp"]) + 6
	Game.run["hp"] = int(Game.run["hp"]) + 6
	Game.heal(15)
	Sfx.play("heal")
	return "Pengembara berterima kasih dan membalas dengan ramuan. Max HP +6, HP pulih."


func _wanderer_rob() -> String:
	Game.add_gold(60)
	Game.add_card("static_noise")
	Sfx.play("coin")
	return "Kamu mengambil 60 Gold. Tatapan pengembara itu menghantuimu: kutukan (Static Noise) masuk deck."


func _altar_offer() -> String:
	Game.lose_hp(10)
	var deck: Array = Game.run["deck"]
	# hapus kartu pertama bertipe kutukan, jika tidak ada hapus Strike/Guard, lalu sembarang
	var idx: int = -1
	for i in range(deck.size()):
		if String(deck[i]["id"]) == "static_noise":
			idx = i
			break
	if idx < 0:
		for i in range(deck.size()):
			if String(deck[i]["id"]) == "strike" or String(deck[i]["id"]) == "guard":
				idx = i
				break
	if idx < 0:
		idx = randi() % deck.size()
	var nm: String = String(Data.CARDS[deck[idx]["id"]]["name"])
	deck.remove_at(idx)
	Sfx.play("kill")
	return "Altar menerima persembahanmu (-10 HP) dan melenyapkan kartu: %s." % nm


func _altar_pray() -> String:
	var amt: int = int(float(Game.run["max_hp"]) * 0.25)
	Game.heal(amt)
	Sfx.play("heal")
	return "Cahaya hangat menyelimutimu. HP dipulihkan %d." % amt


func _rift_gamble() -> String:
	if randf() < 0.5:
		Game.add_gold(100)
		Sfx.play("coin")
		return "Retakan memuntahkan harta! +100 Gold."
	Game.lose_hp(15)
	Sfx.play("hit")
	return "Energi liar menghantammu. -15 HP."


func _rift_seal() -> String:
	Game.add_gold(20)
	Sfx.play("coin")
	return "Kamu menyegel retakan dan memungut serpihannya. +20 Gold."
