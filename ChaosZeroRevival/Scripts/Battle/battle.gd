extends Control
## Battle deckbuilder: energi, kartu, intent musuh, status, gauge Chaos + skill EGO.
## Kontrol sentuh: ketuk kartu = pilih, ketuk lagi = mainkan (serangan: ketuk musuh).

const HAND_SIZE := 5
const BASE_ENERGY := 3
const CHAOS_MAX := 100
const MAX_HAND := 10

var player: Combatant
var enemies: Array = []
var draw_pile: Array = []
var discard_pile: Array = []
var exhaust_pile: Array = []
var hand: Array = []
var energy: int = 0
var chaos: int = 0
var turn: int = 0
var selected: int = -1
var busy: bool = true
var finished: bool = false

# UI
var enemy_box: HBoxContainer
var hand_box: HBoxContainer
var turn_label: Label
var hint_label: Label
var energy_label: Label
var end_btn: Button
var ego_btn: Button
var draw_btn: Button
var discard_btn: Button
var exhaust_btn: Button
var chaos_bar: ProgressBar
var chaos_lbl: Label
var ego_data: Dictionary = {}


func _ready() -> void:
	UIKit.add_background(self, Color("#0d1124"), Color("#1b1233"))
	_build_ui()
	_setup_battle()
	Game.back_requested.connect(_on_back)
	_start_battle()


func _on_back() -> void:
	UIKit.pause_menu(self, true)


# ======================================================================= setup
func _build_ui() -> void:
	var top := HBoxContainer.new()
	add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24.0
	top.offset_right = -24.0
	top.offset_top = 16.0
	top.offset_bottom = 80.0
	turn_label = UIKit.label("", 30, UIKit.COL_ACCENT)
	turn_label.custom_minimum_size = Vector2(380, 0)
	top.add_child(turn_label)
	hint_label = UIKit.label("", 28, UIKit.COL_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(hint_label)
	var menu_b: Button = UIKit.button("Menu", Vector2(160, 60), 26)
	menu_b.pressed.connect(func() -> void: UIKit.pause_menu(self, true))
	top.add_child(menu_b)

	enemy_box = HBoxContainer.new()
	enemy_box.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_box.add_theme_constant_override("separation", 30)
	add_child(enemy_box)
	enemy_box.anchor_right = 1.0
	enemy_box.anchor_bottom = 1.0
	enemy_box.offset_top = 96.0
	enemy_box.offset_bottom = -590.0

	# panel pemain
	var pp := PanelContainer.new()
	add_child(pp)
	pp.anchor_top = 1.0
	pp.anchor_bottom = 1.0
	pp.offset_left = 30.0
	pp.offset_right = 690.0
	pp.offset_top = -605.0
	pp.offset_bottom = -395.0
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 18)
	pp.add_child(prow)
	var ch: Dictionary = Data.CHARACTERS[Game.run["char"]]
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(150, 150)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prow.add_child(holder)
	var av := AvatarView.new(Color.html(ch["color"]), int(ch["kind"]), 150.0, true)
	holder.add_child(av)
	var pcol := VBoxContainer.new()
	pcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pcol.add_theme_constant_override("separation", 6)
	prow.add_child(pcol)
	var name_row := HBoxContainer.new()
	pcol.add_child(name_row)
	var nm: Label = UIKit.label(String(ch["name"]), 32, Color.html(ch["color"]).lightened(0.3))
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(nm)
	var blk: Label = UIKit.label("", 28, Color("#7fc8ff"), HORIZONTAL_ALIGNMENT_RIGHT)
	name_row.add_child(blk)
	var hpb := ProgressBar.new()
	hpb.custom_minimum_size = Vector2(0, 34)
	hpb.show_percentage = false
	hpb.add_theme_stylebox_override("fill", UIKit.box(UIKit.COL_RED, Color(0, 0, 0, 0), 8, 0, 0))
	pcol.add_child(hpb)
	var hpl: Label = UIKit.label("", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	hpb.add_child(hpl)
	hpl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hpl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var stat := HFlowContainer.new()
	stat.custom_minimum_size = Vector2(0, 40)
	pcol.add_child(stat)
	chaos_bar = ProgressBar.new()
	chaos_bar.custom_minimum_size = Vector2(0, 26)
	chaos_bar.show_percentage = false
	chaos_bar.max_value = CHAOS_MAX
	chaos_bar.add_theme_stylebox_override("fill", UIKit.box(Color("#b567e0"), Color(0, 0, 0, 0), 8, 0, 0))
	pcol.add_child(chaos_bar)
	chaos_lbl = UIKit.label("CHAOS", 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	chaos_bar.add_child(chaos_lbl)
	chaos_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chaos_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	player = Combatant.new()
	player.is_player = true
	player.display_name = String(ch["name"])
	player.view = {"avatar": av, "holder": holder, "hp_bar": hpb, "hp_lbl": hpl, "block": blk, "status": stat, "slot": pp}

	# energi
	energy_label = Label.new()
	add_child(energy_label)
	energy_label.anchor_top = 1.0
	energy_label.anchor_bottom = 1.0
	energy_label.offset_left = 715.0
	energy_label.offset_right = 855.0
	energy_label.offset_top = -565.0
	energy_label.offset_bottom = -425.0
	energy_label.add_theme_font_size_override("font_size", 56)
	energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	energy_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	energy_label.add_theme_stylebox_override("normal", UIKit.box(Color("#0f3b52"), UIKit.COL_ACCENT, 70, 5, 6))
	energy_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var en_cap: Label = UIKit.label("ENERGI", 22, UIKit.COL_ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	add_child(en_cap)
	en_cap.anchor_top = 1.0
	en_cap.anchor_bottom = 1.0
	en_cap.offset_left = 715.0
	en_cap.offset_right = 855.0
	en_cap.offset_top = -420.0
	en_cap.offset_bottom = -385.0

	# tombol EGO
	ego_btn = UIKit.button("EGO", Vector2(220, 100), 34, Color("#b567e0"))
	add_child(ego_btn)
	ego_btn.anchor_top = 1.0
	ego_btn.anchor_bottom = 1.0
	ego_btn.offset_left = 880.0
	ego_btn.offset_right = 1100.0
	ego_btn.offset_top = -565.0
	ego_btn.offset_bottom = -465.0
	ego_btn.pressed.connect(_on_ego)

	# akhiri giliran
	end_btn = UIKit.button("AKHIRI\nGILIRAN", Vector2(230, 130), 32, UIKit.COL_GOLD)
	add_child(end_btn)
	end_btn.anchor_left = 1.0
	end_btn.anchor_right = 1.0
	end_btn.anchor_top = 1.0
	end_btn.anchor_bottom = 1.0
	end_btn.offset_left = -260.0
	end_btn.offset_right = -30.0
	end_btn.offset_top = -560.0
	end_btn.offset_bottom = -430.0
	end_btn.pressed.connect(_on_end_turn)

	# tumpukan
	draw_btn = UIKit.button("Draw", Vector2(170, 86), 24)
	discard_btn = UIKit.button("Discard", Vector2(170, 86), 24)
	exhaust_btn = UIKit.button("Exhaust", Vector2(170, 64), 22)
	var y: float = -345.0
	for b in [draw_btn, discard_btn, exhaust_btn]:
		var bb: Button = b
		add_child(bb)
		bb.anchor_top = 1.0
		bb.anchor_bottom = 1.0
		bb.offset_left = 24.0
		bb.offset_right = 194.0
		bb.offset_top = y
		bb.offset_bottom = y + bb.custom_minimum_size.y
		y += bb.custom_minimum_size.y + 12.0
	draw_btn.pressed.connect(func() -> void: UIKit.card_grid(self, "Draw pile (urutan disembunyikan)", draw_pile, Callable(), "Tutup", true))
	discard_btn.pressed.connect(func() -> void: UIKit.card_grid(self, "Discard pile", discard_pile, Callable(), "Tutup", true))
	exhaust_btn.pressed.connect(func() -> void: UIKit.card_grid(self, "Exhaust pile", exhaust_pile, Callable(), "Tutup", true))

	# tangan
	hand_box = HBoxContainer.new()
	hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(hand_box)
	hand_box.anchor_left = 0.0
	hand_box.anchor_right = 1.0
	hand_box.anchor_top = 1.0
	hand_box.anchor_bottom = 1.0
	hand_box.offset_left = 210.0
	hand_box.offset_right = -30.0
	hand_box.offset_top = -350.0
	hand_box.offset_bottom = -12.0


func _setup_battle() -> void:
	var run: Dictionary = Game.run
	player.max_hp = int(run["max_hp"])
	player.hp = int(run["hp"])
	ego_data = Data.CHARACTERS[run["char"]]["ego"]
	ego_btn.text = "EGO\n" + String(ego_data["name"])
	ego_btn.add_theme_font_size_override("font_size", 24)
	for inst in run["deck"]:
		draw_pile.append((inst as Dictionary).duplicate())
	draw_pile.shuffle()
	var node: Dictionary = run["node"]
	var enc: Array = node.get("enc", [])
	if enc.is_empty():
		enc = Data.pick_encounter("battle", int(run["floor"]))
	for id in enc:
		var e := Combatant.new()
		e.setup_enemy(String(id), Game.enemy_hp_mult(), Game.enemy_dmg_mult())
		enemies.append(e)
		_make_enemy_view(e)
	# relik awal battle
	if Game.has_relic("sharp_edge"):
		player.add_status("strength", 1)
	if Game.has_relic("thorn_ring"):
		player.add_status("thorns", 2)
	if Game.has_relic("chaos_prism"):
		chaos = 40
	_refresh_player()


func _make_enemy_view(e: Combatant) -> void:
	var slot := Button.new()
	slot.custom_minimum_size = Vector2(360, 390)
	slot.focus_mode = Control.FOCUS_NONE
	_style_slot(slot, false)
	slot.pressed.connect(_on_enemy_pressed.bind(e))
	enemy_box.add_child(slot)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 6)
	slot.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	var intent: Label = UIKit.wrap_label("", 28, UIKit.COL_RED, HORIZONTAL_ALIGNMENT_CENTER)
	intent.custom_minimum_size = Vector2(0, 76)
	intent.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vb.add_child(intent)
	var size_px: float = 190.0 if (e.boss or e.elite) else 160.0
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, 170)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(holder)
	var av := AvatarView.new(e.color, e.kind, size_px, e.boss or e.elite)
	holder.add_child(av)
	av.position = Vector2((336.0 - size_px) / 2.0, 170.0 - size_px)
	var nm: Label = UIKit.label(e.display_name, 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(nm)
	var hpb := ProgressBar.new()
	hpb.custom_minimum_size = Vector2(0, 30)
	hpb.show_percentage = false
	hpb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hpb.add_theme_stylebox_override("fill", UIKit.box(UIKit.COL_RED, Color(0, 0, 0, 0), 8, 0, 0))
	vb.add_child(hpb)
	var hpl: Label = UIKit.label("", 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	hpb.add_child(hpl)
	hpl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hpl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var blk: Label = UIKit.label("", 26, Color("#7fc8ff"), HORIZONTAL_ALIGNMENT_CENTER)
	blk.custom_minimum_size = Vector2(0, 34)
	vb.add_child(blk)
	var stat := HFlowContainer.new()
	stat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat.alignment = FlowContainer.ALIGNMENT_CENTER
	vb.add_child(stat)
	e.view = {"slot": slot, "intent": intent, "avatar": av, "holder": holder, "hp_bar": hpb,
		"hp_lbl": hpl, "block": blk, "status": stat}
	av.set_meta("bx", av.position.x)
	av.set_meta("by", av.position.y)
	# animasi napas
	var tw: Tween = av.create_tween().set_loops()
	tw.tween_property(av, "scale", Vector2(1.04, 0.97), 0.9 + randf() * 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(av, "scale", Vector2(0.98, 1.03), 0.9 + randf() * 0.4).set_trans(Tween.TRANS_SINE)
	av.pivot_offset = Vector2(size_px / 2.0, size_px)
	_refresh_enemy(e)


func _style_slot(slot: Button, glow: bool) -> void:
	var border: Color = UIKit.COL_ACCENT if glow else Color(0.2, 0.25, 0.4, 0.5)
	var bw: int = 4 if glow else 1
	slot.add_theme_stylebox_override("normal", UIKit.box(Color(0.08, 0.1, 0.2, 0.45), border, 16, bw, 0))
	slot.add_theme_stylebox_override("hover", UIKit.box(Color(0.12, 0.15, 0.28, 0.55), UIKit.COL_ACCENT, 16, 3, 0))
	slot.add_theme_stylebox_override("pressed", UIKit.box(Color(0.15, 0.2, 0.34, 0.6), Color.WHITE, 16, 3, 0))
	slot.add_theme_stylebox_override("disabled", UIKit.box(Color(0.05, 0.05, 0.08, 0.2), Color(0.1, 0.1, 0.15, 0.3), 16, 1, 0))


# ======================================================================= alur giliran
func _wait(t: float) -> void:
	await get_tree().create_timer(Game.speed_wait(t)).timeout


func _start_battle() -> void:
	busy = true
	_begin_player_turn()


func _alive_enemies() -> Array:
	var out: Array = []
	for e in enemies:
		if (e as Combatant).is_alive():
			out.append(e)
	return out


func _begin_player_turn() -> void:
	busy = true
	turn += 1
	player.block = 0
	energy = BASE_ENERGY
	var draw_n: int = HAND_SIZE + player.get_status("extra_draw")
	if turn == 1:
		if Game.has_relic("iron_charm"):
			player.block += 6
		if Game.has_relic("adrenal_gland"):
			energy += 1
		if Game.has_relic("bag_of_cards"):
			draw_n += 2
	var rit: int = player.get_status("ritual")
	if rit > 0:
		player.add_status("strength", rit)
		_float_on(player, "+%d Strength" % rit, Data.status_color("strength"))
	var sm: int = player.get_status("smolder")
	if sm > 0:
		for e in _alive_enemies():
			(e as Combatant).add_status("burn", sm)
	_refresh_all()
	for i in range(draw_n):
		if not _draw_one():
			break
	selected = -1
	_rebuild_hand(true)
	_refresh_all()
	await _wait(0.35)
	busy = false
	_refresh_all()


func _draw_one() -> bool:
	if hand.size() >= MAX_HAND:
		return false
	if draw_pile.is_empty():
		if discard_pile.is_empty():
			return false
		draw_pile = discard_pile.duplicate()
		discard_pile.clear()
		draw_pile.shuffle()
	hand.append(draw_pile.pop_back())
	return true


func _on_end_turn() -> void:
	if busy or finished:
		return
	busy = true
	selected = -1
	Sfx.play("click")
	for inst in hand:
		discard_pile.append(inst)
	hand.clear()
	_rebuild_hand(false)
	_tick_down(player)
	_refresh_all()
	await _wait(0.3)
	await _enemy_phase()
	if finished:
		return
	_begin_player_turn()


func _tick_down(c: Combatant) -> void:
	for k in ["weak", "vuln"]:
		if c.get_status(k) > 0:
			c.add_status(k, -1)


func _enemy_phase() -> void:
	for e in enemies:
		var en: Combatant = e
		if finished:
			return
		if not en.is_alive():
			continue
		en.block = 0
		var burn: int = en.get_status("burn")
		if burn > 0:
			await _lose_hp(en, burn, Data.status_color("burn"))
			en.add_status("burn", -1)
			_refresh_enemy(en)
			if _check_end():
				return
			if not en.is_alive():
				continue
			await _wait(0.2)
		await _enemy_act(en)
		if _check_end():
			return
		_tick_down(en)
		en.choose_next_move()
		_refresh_enemy(en)
		await _wait(0.25)
	_refresh_all()


func _enemy_act(e: Combatant) -> void:
	var mv: Dictionary = e.current_move()
	var av: Control = e.view["avatar"]
	for st in mv["steps"]:
		var s: Array = st
		match String(s[0]):
			"attack":
				for i in range(int(s[2])):
					if player.hp <= 0:
						return
					_lunge(av)
					await _wait(0.18)
					var dmg: int = calc_damage(int(s[1]), e, player)
					await _damage(e, player, dmg)
					var th: int = player.get_status("thorns")
					if th > 0 and e.is_alive():
						await _lose_hp(e, th, Data.status_color("thorns"))
					await _wait(0.18)
			"block":
				e.block += int(s[1])
				_float_on(e, "+%d Block" % int(s[1]), Color("#7fc8ff"))
				Sfx.play("block")
				await _wait(0.3)
			"buff":
				e.add_status(String(s[1]), int(s[2]))
				_float_on(e, "%s +%d" % [Data.status_name(String(s[1])), int(s[2])], Data.status_color(String(s[1])))
				Sfx.play("buff")
				await _wait(0.3)
			"debuff":
				player.add_status(String(s[1]), int(s[2]))
				_float_on(player, "%s %d" % [Data.status_name(String(s[1])), int(s[2])], Data.status_color(String(s[1])))
				Sfx.play("debuff")
				await _wait(0.3)
			"heal":
				e.hp = mini(e.max_hp, e.hp + int(s[1]))
				_float_on(e, "+%d HP" % int(s[1]), UIKit.COL_GREEN)
				Sfx.play("heal")
				await _wait(0.3)
		_refresh_all()


# ======================================================================= kalkulasi
func calc_damage(base: int, src: Combatant, tgt: Combatant) -> int:
	var d: float = float(base + src.get_status("strength"))
	if src.get_status("weak") > 0:
		d *= 0.75
	if tgt.get_status("vuln") > 0:
		d *= 1.5
	return maxi(0, floori(d))


func _damage(src: Combatant, tgt: Combatant, dmg: int) -> void:
	var absorbed: int = mini(tgt.block, dmg)
	tgt.block -= absorbed
	var lost: int = dmg - absorbed
	if lost > 0:
		tgt.hp = maxi(0, tgt.hp - lost)
		_float_on(tgt, str(lost), Color("#ff6b5e"))
		Sfx.play("hit")
		_hit_fx(tgt)
		if tgt.is_player:
			_gain_chaos(maxi(2, int(lost * 0.5)))
			Sfx.vibrate(40)
			if bool(Game.settings["shake"]):
				_screen_shake(10.0)
	else:
		_float_on(tgt, "Block", Color("#7fc8ff"))
		Sfx.play("block")
	_refresh_view(tgt)
	if tgt.hp <= 0 and not tgt.is_player:
		_on_enemy_dead(tgt)
	await _wait(0.12)


func _lose_hp(c: Combatant, n: int, col: Color) -> void:
	c.hp = maxi(0, c.hp - n)
	_float_on(c, str(n), col)
	Sfx.play("hit")
	_hit_fx(c)
	_refresh_view(c)
	if c.hp <= 0 and not c.is_player:
		_on_enemy_dead(c)
	await _wait(0.15)


func _on_enemy_dead(e: Combatant) -> void:
	Sfx.play("kill")
	var st: Dictionary = Game.run["stats"]
	st["kills"] = int(st.get("kills", 0)) + 1
	var slot: Control = e.view["slot"]
	(slot as Button).disabled = true
	var tw: Tween = slot.create_tween()
	tw.tween_property(slot, "modulate:a", 0.0, 0.5)


func _gain_chaos(n: int) -> void:
	chaos = mini(CHAOS_MAX, chaos + n)
	_refresh_player()


# ======================================================================= kartu
func _on_enemy_pressed(e: Combatant) -> void:
	if busy or finished or selected < 0 or not e.is_alive():
		return
	var c: Dictionary = Data.get_card(hand[selected])
	if c["target"] == "enemy":
		_play_card(selected, e)


func _on_card_pressed(i: int) -> void:
	if busy or finished or i >= hand.size():
		return
	var c: Dictionary = Data.get_card(hand[i])
	if bool(c["unplayable"]):
		UIKit.toast(self, "Kartu ini tidak bisa dimainkan")
		Sfx.play("deny")
		return
	if int(c["cost"]) > energy:
		UIKit.toast(self, "Energi tidak cukup")
		Sfx.play("deny")
		return
	if selected != i:
		selected = i
		Sfx.play("click")
		_refresh_hand_selection()
		return
	if c["target"] == "enemy":
		var alive: Array = _alive_enemies()
		if alive.size() == 1:
			_play_card(i, alive[0])
		else:
			UIKit.toast(self, "Ketuk musuh sebagai target")
	else:
		_play_card(i, null)


func _play_card(i: int, target: Combatant) -> void:
	busy = true
	var inst: Dictionary = hand[i]
	var c: Dictionary = Data.get_card(inst)
	energy -= int(c["cost"])
	hand.remove_at(i)
	selected = -1
	_rebuild_hand(false)
	_refresh_all()
	Sfx.play("card")
	var targets: Array = []
	if c["target"] == "enemy":
		if target != null and target.is_alive():
			targets = [target]
		elif not _alive_enemies().is_empty():
			targets = [_alive_enemies()[0]]
	elif c["target"] == "all":
		targets = _alive_enemies()
	await _resolve_fx(c["fx"], targets)
	if c["type"] == "power":
		pass
	elif c["exhaust"]:
		exhaust_pile.append(inst)
	else:
		discard_pile.append(inst)
	_gain_chaos(8)
	_refresh_all()
	if _check_end():
		return
	busy = false
	_refresh_all()


func _resolve_fx(fx_list: Array, targets: Array) -> void:
	for f in fx_list:
		var a: Array = f
		var t: String = a[0]
		var v: int = a[1]
		var n: int = a[2]
		match t:
			"damage":
				for hit in range(maxi(1, n)):
					for tg in targets:
						var en: Combatant = tg
						if en.is_alive():
							_lunge_player()
							await _damage(player, en, calc_damage(v, player, en))
					if n > 1:
						await _wait(0.08)
			"block":
				player.block += v
				_float_on(player, "+%d Block" % v, Color("#7fc8ff"))
				Sfx.play("block")
			"draw":
				var got: int = 0
				for k in range(v):
					if _draw_one():
						got += 1
				_rebuild_hand(true)
			"energy":
				energy += v
				_float_on(player, "+%d Energi" % v, UIKit.COL_ACCENT)
				Sfx.play("buff")
			"strength", "thorns", "ritual", "extra_draw", "smolder":
				player.add_status(t, v)
				_float_on(player, "%s +%d" % [Data.status_name(t), v], Data.status_color(t))
				Sfx.play("buff")
			"heal":
				player.hp = mini(player.max_hp, player.hp + v)
				_float_on(player, "+%d HP" % v, UIKit.COL_GREEN)
				Sfx.play("heal")
			"hp_loss":
				await _lose_hp(player, v, Color("#ff6b5e"))
			"chaos":
				_gain_chaos(v)
			"burn", "vuln", "weak":
				for tg in targets:
					var en2: Combatant = tg
					if en2.is_alive():
						en2.add_status(t, v)
						_float_on(en2, "%s +%d" % [Data.status_name(t), v], Data.status_color(t))
				Sfx.play("debuff")
			"burn_double":
				for tg in targets:
					var en3: Combatant = tg
					if en3.is_alive() and en3.get_status("burn") > 0:
						en3.add_status("burn", en3.get_status("burn"))
						_float_on(en3, "Burn x2", Data.status_color("burn"))
				Sfx.play("debuff")
		_refresh_all()
		await _wait(0.1)


func _on_ego() -> void:
	if busy or finished or chaos < CHAOS_MAX:
		return
	busy = true
	chaos = 0
	selected = -1
	Sfx.play("ego")
	Sfx.vibrate(80)
	_flash_screen(Color(0.7, 0.4, 1.0, 0.45))
	_refresh_all()
	var targets: Array = []
	if ego_data["target"] == "all":
		targets = _alive_enemies()
	await _wait(0.3)
	await _resolve_fx(_ego_fx(), targets)
	_refresh_all()
	if _check_end():
		return
	busy = false
	_refresh_all()


func _ego_fx() -> Array:
	return ego_data["fx"]


# ======================================================================= akhir battle
func _check_end() -> bool:
	if finished:
		return true
	if player.hp <= 0:
		_defeat()
		return true
	if _alive_enemies().is_empty():
		_victory()
		return true
	return false


func _banner(text: String, col: Color) -> void:
	var l: Label = UIKit.label(text, 120, col, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 14)
	l.z_index = 80
	add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.grow_vertical = Control.GROW_DIRECTION_BOTH
	l.pivot_offset = l.size / 2.0
	l.scale = Vector2(0.4, 0.4)
	var tw: Tween = l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _victory() -> void:
	finished = true
	busy = true
	selected = -1
	Sfx.play("win")
	_banner("MENANG!", UIKit.COL_GOLD)
	var node: Dictionary = Game.run["node"]
	var kind: String = String(node.get("type", "battle"))
	var g: int = randi_range(15, 25)
	if kind == "elite":
		g = randi_range(35, 50)
	elif kind == "boss":
		g = randi_range(90, 110)
	if Game.has_relic("lucky_coin"):
		g = int(float(g) * 1.3)
	var hp: int = player.hp
	if Game.has_relic("bloodstone"):
		hp = mini(player.max_hp, hp + 6)
	Game.run["hp"] = hp
	Game.run["reward"] = {"gold": g, "kind": kind}
	var stt: Dictionary = Game.run["stats"]
	stt["battles"] = int(stt.get("battles", 0)) + 1
	await _wait(1.3)
	Game.goto(Game.SCENE_REWARD)


func _defeat() -> void:
	finished = true
	busy = true
	Sfx.play("lose")
	_banner("KALAH", UIKit.COL_RED)
	await _wait(1.6)
	Game.end_run(false)


# ======================================================================= UI refresh
func _refresh_all() -> void:
	turn_label.text = "Lantai %d  •  Giliran %d" % [int(Game.run["floor"]) + 1, turn]
	energy_label.text = str(energy)
	draw_btn.text = "Draw\n%d" % draw_pile.size()
	discard_btn.text = "Discard\n%d" % discard_pile.size()
	exhaust_btn.text = "Exhaust %d" % exhaust_pile.size()
	end_btn.disabled = busy or finished
	_refresh_player()
	for e in enemies:
		_refresh_enemy(e)
	if selected >= 0 and selected < hand.size():
		var c: Dictionary = Data.get_card(hand[selected])
		hint_label.text = "Pilih target musuh" if (c["target"] == "enemy" and _alive_enemies().size() > 1) else "Ketuk lagi untuk memainkan"
	else:
		hint_label.text = "Ketuk kartu untuk memilih"
	_refresh_targets()


func _refresh_targets() -> void:
	var need: bool = false
	if selected >= 0 and selected < hand.size() and not busy:
		var c: Dictionary = Data.get_card(hand[selected])
		need = c["target"] == "enemy" and _alive_enemies().size() > 1
	for e in enemies:
		var en: Combatant = e
		if en.is_alive():
			_style_slot(en.view["slot"], need)


func _refresh_view(c: Combatant) -> void:
	if c.is_player:
		_refresh_player()
	else:
		_refresh_enemy(c)


func _refresh_player() -> void:
	_fill_common(player)
	chaos_bar.value = chaos
	chaos_lbl.text = "CHAOS %d%%" % chaos
	ego_btn.disabled = not (chaos >= CHAOS_MAX and not busy and not finished)


func _fill_common(c: Combatant) -> void:
	var v: Dictionary = c.view
	var hpb: ProgressBar = v["hp_bar"]
	hpb.max_value = c.max_hp
	hpb.value = c.hp
	(v["hp_lbl"] as Label).text = "%d / %d" % [c.hp, c.max_hp]
	var bl: Label = v["block"]
	if c.is_player:
		bl.text = ("Block %d" % c.block) if c.block > 0 else ""
	else:
		bl.text = ("Block %d" % c.block) if c.block > 0 else " "
	var box_s: HFlowContainer = v["status"]
	var key: String = str(c.statuses)
	if box_s.has_meta("key") and String(box_s.get_meta("key")) == key:
		return
	box_s.set_meta("key", key)
	for ch in box_s.get_children():
		box_s.remove_child(ch)
		ch.queue_free()
	for k in c.statuses.keys():
		var chip: Label = UIKit.label("%s %d" % [Data.status_name(String(k)), int(c.statuses[k])], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		chip.add_theme_stylebox_override("normal", UIKit.box(Data.status_color(String(k)).darkened(0.55), Data.status_color(String(k)), 8, 2, 4))
		box_s.add_child(chip)


func _refresh_enemy(e: Combatant) -> void:
	if e.view.is_empty():
		return
	_fill_common(e)
	var il: Label = e.view["intent"]
	if not e.is_alive():
		il.text = ""
		return
	var info: Array = _intent_info(e)
	il.text = info[0]
	il.add_theme_color_override("font_color", info[1])


func _intent_info(e: Combatant) -> Array:
	var mv: Dictionary = e.current_move()
	var parts: PackedStringArray = PackedStringArray()
	var col: Color = Color("#ffd166")
	var has_attack: bool = false
	var has_debuff: bool = false
	for st in mv["steps"]:
		var s: Array = st
		match String(s[0]):
			"attack":
				var d: int = calc_damage(int(s[1]), e, player)
				var hits: int = int(s[2])
				parts.append("Serang %d%s" % [d, (" x%d" % hits) if hits > 1 else ""])
				has_attack = true
			"block": parts.append("Bertahan %d" % int(s[1]))
			"buff": parts.append("Menguat")
			"debuff":
				parts.append("Debuff %s" % Data.status_name(String(s[1])))
				has_debuff = true
			"heal": parts.append("Pulih %d" % int(s[1]))
	if has_attack:
		col = Color("#ff6b5e")
	elif has_debuff:
		col = Color("#c490ff")
	elif parts.size() > 0 and parts[0].begins_with("Bertahan"):
		col = Color("#7fc8ff")
	return ["%s\n%s" % [" + ".join(parts), String(mv["name"])], col]


func _rebuild_hand(animate: bool) -> void:
	for ch in hand_box.get_children():
		hand_box.remove_child(ch)
		ch.queue_free()
	var n: int = hand.size()
	var avail: float = get_viewport_rect().size.x - 240.0
	var sep: float = 14.0
	if n > 1 and float(n) * UIKit.CARD_SIZE.x + float(n - 1) * sep > avail:
		sep = (avail - float(n) * UIKit.CARD_SIZE.x) / float(n - 1)
	hand_box.add_theme_constant_override("separation", int(sep))
	for i in range(n):
		var holder := Control.new()
		holder.custom_minimum_size = UIKit.CARD_SIZE
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hand_box.add_child(holder)
		var cv: Button = UIKit.card_view(hand[i], 1.0)
		holder.add_child(cv)
		cv.position = Vector2(0, 0)
		cv.pressed.connect(_on_card_pressed.bind(i))
		var c: Dictionary = Data.get_card(hand[i])
		if int(c["cost"]) > energy or bool(c["unplayable"]):
			cv.modulate = Color(0.62, 0.62, 0.7)
		if animate:
			cv.modulate.a = 0.0
			cv.position.y = 60.0
			var tw: Tween = cv.create_tween().set_parallel(true)
			tw.tween_property(cv, "modulate:a", 1.0, 0.25).set_delay(0.05 * i)
			tw.tween_property(cv, "position:y", 0.0, 0.25).set_delay(0.05 * i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_refresh_hand_selection()


func _refresh_hand_selection() -> void:
	var i: int = 0
	for holder in hand_box.get_children():
		if holder.get_child_count() == 0:
			continue
		var cv: Control = holder.get_child(0)
		var tw: Tween = cv.create_tween()
		tw.tween_property(cv, "position:y", -40.0 if i == selected else 0.0, 0.12)
		holder.z_index = 5 if i == selected else 0
		# kartu yang dipilih tampil di atas tetangganya
		i += 1
	_refresh_all_light()


func _refresh_all_light() -> void:
	if selected >= 0 and selected < hand.size():
		var c: Dictionary = Data.get_card(hand[selected])
		hint_label.text = "Pilih target musuh" if (c["target"] == "enemy" and _alive_enemies().size() > 1) else "Ketuk lagi untuk memainkan"
	else:
		hint_label.text = "Ketuk kartu untuk memilih"
	_refresh_targets()


# ======================================================================= efek visual
func _view_center(c: Combatant) -> Vector2:
	var h: Control = c.view["holder"]
	return h.global_position + h.size / 2.0


func _float_on(c: Combatant, text: String, col: Color) -> void:
	_float_text(text, _view_center(c) + Vector2(randf_range(-30.0, 30.0), -20.0), col)


func _float_text(text: String, at: Vector2, col: Color, fsize: int = 46) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.z_index = 60
	add_child(l)
	l.reset_size()
	l.global_position = at - l.size / 2.0
	var tw: Tween = l.create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 90.0, 0.9)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.45)
	tw.chain().tween_callback(l.queue_free)


func _hit_fx(c: Combatant) -> void:
	var slot: Control = c.view["slot"]
	slot.modulate = Color(1.7, 0.6, 0.6)
	var tw: Tween = slot.create_tween()
	tw.tween_property(slot, "modulate", Color.WHITE, 0.25)
	var av: Control = c.view["avatar"]
	if not av.has_meta("bx"):
		av.set_meta("bx", av.position.x)
	var bx: float = float(av.get_meta("bx"))
	var tw2: Tween = av.create_tween()
	for i in range(4):
		tw2.tween_property(av, "position:x", bx + (14.0 if i % 2 == 0 else -14.0), 0.04)
	tw2.tween_property(av, "position:x", bx, 0.04)


func _lunge(av: Control) -> void:
	if not av.has_meta("by"):
		return
	var by: float = float(av.get_meta("by"))
	var tw: Tween = av.create_tween()
	tw.tween_property(av, "position:y", by + 42.0, 0.09)
	tw.tween_property(av, "position:y", by, 0.14)


func _lunge_player() -> void:
	var av: Control = player.view["avatar"]
	var tw: Tween = av.create_tween()
	tw.tween_property(av, "position:x", 40.0, 0.07)
	tw.tween_property(av, "position:x", 0.0, 0.1)


func _screen_shake(amp: float) -> void:
	var tw: Tween = create_tween()
	for i in range(5):
		tw.tween_property(self, "position", Vector2(randf_range(-amp, amp), randf_range(-amp, amp)), 0.03)
	tw.tween_property(self, "position", Vector2.ZERO, 0.03)


func _flash_screen(col: Color) -> void:
	var r := ColorRect.new()
	r.color = col
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.z_index = 70
	add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tw: Tween = r.create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.5)
	tw.tween_callback(r.queue_free)
