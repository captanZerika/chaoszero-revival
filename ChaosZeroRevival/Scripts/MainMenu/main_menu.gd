extends Control
## Menu utama: Lanjutkan, Game Baru, Cara Bermain, Pengaturan, Keluar.

var continue_btn: Button


func _ready() -> void:
	UIKit.add_background(self)
	_decor()
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 16)
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.custom_minimum_size = Vector2(560, 0)
	col.add_child(UIKit.label("CHAOS ZERO", 100, Color("#d9efff"), HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label("R E V I V A L", 42, UIKit.COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	col.add_child(UIKit.label("Roguelike deckbuilder fan-made  •  100% offline", 24, UIKit.COL_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 24)
	col.add_child(sp)

	continue_btn = UIKit.button("LANJUTKAN", Vector2(520, 84), 34, UIKit.COL_ACCENT)
	continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	continue_btn.disabled = not Game.has_save()
	continue_btn.pressed.connect(_on_continue)
	col.add_child(continue_btn)
	var items: Array = [
		["GAME BARU", _on_new_game],
		["CARA BERMAIN", _on_howto],
		["PENGATURAN", func() -> void: UIKit.settings_modal(self)],
		["KELUAR", _on_exit],
	]
	for it in items:
		var b: Button = UIKit.button(String(it[0]), Vector2(520, 84), 34)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(it[1])
		col.add_child(b)

	var m: Dictionary = Game.meta
	var stats: Label = UIKit.label("Run: %d   Menang: %d   Lantai terjauh: %d   Musuh dikalahkan: %d" % [
		int(m["runs"]), int(m["wins"]), int(m["best_floor"]), int(m["kills"])], 22, UIKit.COL_DIM)
	add_child(stats)
	stats.anchor_top = 1.0
	stats.anchor_bottom = 1.0
	stats.offset_left = 30.0
	stats.offset_top = -52.0
	var ver: Label = UIKit.label("v0.2 Android/Offline", 22, UIKit.COL_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	add_child(ver)
	ver.anchor_left = 1.0
	ver.anchor_right = 1.0
	ver.anchor_top = 1.0
	ver.anchor_bottom = 1.0
	ver.offset_left = -330.0
	ver.offset_right = -30.0
	ver.offset_top = -52.0
	Game.back_requested.connect(_on_exit)


func _decor() -> void:
	var cols: Array = ["#40b8e6", "#b567e0", "#d9674f", "#58c47a", "#f2c14e", "#6fa8dc"]
	for i in range(7):
		var c: Color = Color.html(cols[i % cols.size()])
		c.a = 0.16
		var av := AvatarView.new(c, i, 160.0 + float(i % 3) * 70.0, false)
		add_child(av)
		var start := Vector2(120.0 + float(i) * 260.0, 140.0 + float((i * 137) % 700))
		av.position = start
		var tw: Tween = av.create_tween().set_loops()
		tw.tween_property(av, "position", start + Vector2(30, -60), 5.0 + float(i)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(av, "position", start + Vector2(-30, 40), 5.0 + float(i)).set_trans(Tween.TRANS_SINE)


func _on_continue() -> void:
	if Game.continue_run():
		Sfx.play("click")
		Game.goto(Game.SCENE_MAP)
	else:
		UIKit.message(self, "Gagal memuat", "Data simpanan rusak atau tidak ditemukan.")


func _on_new_game() -> void:
	Sfx.play("click")
	if Game.has_save():
		UIKit.confirm(self, "Mulai game baru?", "Run tersimpan yang sedang berjalan akan dihapus.", func() -> void:
			Game.clear_save()
			Game.goto(Game.SCENE_SELECT), "Mulai baru")
	else:
		Game.goto(Game.SCENE_SELECT)


func _on_howto() -> void:
	var m: Dictionary = UIKit.modal(self, 1300.0)
	var vb: VBoxContainer = m["box"]
	var root: Control = m["root"]
	vb.add_child(UIKit.label("Cara Bermain", 42, UIKit.COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 640)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var txt: Label = UIKit.wrap_label(
		"TUJUAN\nTembus 13 lantai tiap chapter dan kalahkan boss. Setelah boss, kamu bisa lanjut ke chapter berikutnya (musuh makin kuat).\n\n" +
		"GILIRAN\nTiap giliran kamu dapat 3 Energi dan 5 kartu. Ketuk kartu untuk memilih, ketuk lagi untuk memainkan. Kartu serangan ke satu musuh: ketuk musuh yang dituju. Kartu sisa dibuang saat giliran berakhir.\n\n" +
		"INTENT MUSUH\nDi atas tiap musuh terlihat aksi berikutnya (Serang / Bertahan / Menguat / Debuff). Rencanakan Block-mu!\n\n" +
		"STATUS\nStrength: +damage. Vulnerable: terima +50% damage. Weak: damage -25%. Burn: kehilangan HP tiap giliran lalu berkurang 1. Duri: membalas tiap serangan musuh. Debuff berkurang 1 tiap giliran.\n\n" +
		"CHAOS & EGO\nMain kartu dan terima damage untuk mengisi gauge Chaos. Saat penuh, ketuk tombol EGO untuk skill pamungkas karaktermu.\n\n" +
		"NODE PETA\nBattle, Elite (hadiah relik), Event (pilihan berisiko), Toko, Rest (pulih / upgrade / hapus kartu), Harta (relik).\n\n" +
		"OFFLINE\nProgres tersimpan otomatis di perangkat setiap kembali ke peta. Tidak butuh internet. Tombol Back di Android membuka menu jeda.",
		26, UIKit.COL_TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(txt)
	var close: Button = UIKit.button("Tutup", Vector2(300, 76), 30, UIKit.COL_ACCENT)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func() -> void: root.queue_free())
	vb.add_child(close)


func _on_exit() -> void:
	UIKit.confirm(self, "Keluar?", "Tutup game sekarang?", func() -> void: get_tree().quit(), "Keluar")
