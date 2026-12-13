extends Node
## Uji otomatis (dev only): bot memainkan battle + memuat semua scene. Jalankan:
## godot --headless --path . res://tools/Sim.tscn

var results: Array = []


func _ready() -> void:
	await get_tree().process_frame
	Game._changing = true   # matikan pindah scene supaya sim tidak ikut dibuang
	Engine.max_fps = 0
	Game.settings["speed"] = 200.0
	Game.settings["sfx"] = 0.0
	Game.settings["music"] = 0.0
	Game.settings["vibrate"] = false
	# 1. data kartu
	for id in Data.CARDS.keys():
		for up in [false, true]:
			var c: Dictionary = Data.get_card({"id": id, "up": up})
			if c["text"] == null:
				print("BAD CARD ", id)
	print("kartu OK: ", Data.CARDS.size())
	# 2. peta
	for i in range(30):
		var m: Array = Game.gen_map()
		assert(m.size() == Game.TOTAL_FLOORS)
	print("peta OK")
	# 3. save/load
	Game.new_run("lyra")
	Game.add_relic("titan_blood")
	Game.save_run()
	var snap: Dictionary = Game.run.duplicate(true)
	Game.run = {}
	assert(Game.continue_run())
	assert(int(Game.run["max_hp"]) == int(snap["max_hp"]))
	print("save/load OK hp=", Game.run["hp"], "/", Game.run["max_hp"])
	# 4. battle bot
	var encs: Array = []
	for e in Data.ENCOUNTERS_EARLY: encs.append(e)
	for e in Data.ENCOUNTERS_MID: encs.append(e)
	for e in Data.ENCOUNTERS_LATE: encs.append(e)
	for e in Data.ELITES: encs.append(e)
	for e in Data.BOSSES: encs.append(e)
	for cid in ["kael", "lyra", "nox"]:
		var wins: int = 0
		var losses: int = 0
		for enc in encs:
			Game.new_run(cid)
			for rid in ["iron_charm", "sharp_edge", "thorn_ring", "chaos_prism", "adrenal_gland", "bag_of_cards", "bloodstone", "lucky_coin"]:
				Game.add_relic(rid)
			# deck lebih lengkap: semua kartu pool + kutukan
			for id in Data.CARDS.keys():
				var cd: Dictionary = Data.CARDS[id]
				if cd["pool"] == "any" or cd["pool"] == cid:
					Game.add_card(id, randf() < 0.5)
			Game.run["max_hp"] = 120
			Game.run["hp"] = 120
			Game.run["node"] = {"type": "battle", "enc": enc, "idx": 0}
			var b: Control = load(Game.SCENE_BATTLE).instantiate()
			add_child(b)
			await get_tree().process_frame
			var ticks: int = 0
			while not b.finished and ticks < 1500:
				ticks += 1
				await get_tree().create_timer(0.02).timeout
				if b.busy:
					continue
				_bot_step(b)
			if b.finished:
				if b.player.hp > 0: wins += 1
				else: losses += 1
			else:
				print("!! TIMEOUT battle ", cid, " ", enc, " turn=", b.turn, " hand=", b.hand.size(), " energy=", b.energy)
			b.queue_free()
			await get_tree().process_frame
		print("bot ", cid, ": menang=", wins, " kalah=", losses)
	# 5. scene lain
	Game.new_run("kael")
	var scenes: Dictionary = {
		"menu": Game.SCENE_MENU, "select": Game.SCENE_SELECT, "map": Game.SCENE_MAP,
		"shop": Game.SCENE_SHOP, "rest": Game.SCENE_REST, "event": Game.SCENE_EVENT,
		"reward": Game.SCENE_REWARD, "result": Game.SCENE_RESULT,
	}
	for k in scenes.keys():
		Game.run["reward"] = {"gold": 20, "kind": "elite"}
		Game.run["node"] = {"type": "shop", "idx": 0}
		for rep in range(3 if k == "event" else 1):
			var s: Control = load(scenes[k]).instantiate()
			add_child(s)
			await get_tree().create_timer(0.1).timeout
			s.queue_free()
			await get_tree().process_frame
		print("scene OK: ", k)
	Game.last_result = {"won": false, "ended": true, "char": "kael", "floor": 3, "chapter": 1, "gold": 5, "deck": 12, "relics": 1, "stats": {"battles": 2}}
	var rs: Control = load(Game.SCENE_RESULT).instantiate()
	add_child(rs)
	await get_tree().create_timer(0.1).timeout
	rs.queue_free()
	# modal kartu
	var host := Control.new()
	add_child(host)
	UIKit.card_grid(host, "tes", Game.run["deck"], Callable(), "Tutup", true)
	UIKit.settings_modal(host)
	UIKit.relic_list(host)
	UIKit.pause_menu(host, true)
	await get_tree().create_timer(0.1).timeout
	print("SIM SELESAI")
	get_tree().quit()


func _bot_step(b: Control) -> void:
	for i in range(b.hand.size()):
		var c: Dictionary = Data.get_card(b.hand[i])
		if bool(c["unplayable"]) or int(c["cost"]) > b.energy:
			continue
		b._on_card_pressed(i)
		var alive: Array = b._alive_enemies()
		if c["target"] == "enemy" and alive.size() > 1:
			b._on_enemy_pressed(alive[randi() % alive.size()])
		else:
			b._on_card_pressed(i)
		return
	if b.chaos >= 100:
		b._on_ego()
		return
	b._on_end_turn()
