extends Node
## Uji keseimbangan (dev only).

func _ready() -> void:
	await get_tree().process_frame
	Game._changing = true
	Game.settings["speed"] = 200.0
	Game.settings["sfx"] = 0.0
	Game.settings["music"] = 0.0
	var groups: Dictionary = {
		"early": Data.ENCOUNTERS_EARLY, "mid": Data.ENCOUNTERS_MID, "late": Data.ENCOUNTERS_LATE,
		"elite": Data.ELITES, "boss": Data.BOSSES}
	for cid in ["kael", "lyra", "nox"]:
		for g in ["early", "mid", "late", "elite", "boss"]:
			var wins: int = 0
			var total: int = 0
			var hp_left: int = 0
			for enc in groups[g]:
				for rep in range(4):
					Game.new_run(cid)
					# simulasikan deck yang sudah tumbuh: mid +4 kartu, late +8
					var extra: int = {"early": 0, "mid": 4, "late": 8, "elite": 6, "boss": 10}[g]
					for k in range(extra):
						Game.add_card(Data.random_card_id(cid, false))
					Game.run["node"] = {"type": "battle", "enc": enc, "idx": 0}
					var b: Control = load(Game.SCENE_BATTLE).instantiate()
					add_child(b)
					await get_tree().process_frame
					var ticks: int = 0
					while not b.finished and ticks < 2500:
						ticks += 1
						await get_tree().create_timer(0.01).timeout
						if b.busy:
							continue
						_bot(b)
					total += 1
					if b.finished and b.player.hp > 0:
						wins += 1
						hp_left += b.player.hp
					b.queue_free()
					await get_tree().process_frame
			print("%s %-5s menang %d/%d  rata2 sisa HP %d" % [cid, g, wins, total, hp_left / maxi(1, wins)])
	get_tree().quit()


func _bot(b: Control) -> void:
	var incoming: int = 0
	for e in b._alive_enemies():
		var mv: Dictionary = e.current_move()
		for st in mv["steps"]:
			if st[0] == "attack":
				incoming += b.calc_damage(int(st[1]), e, b.player) * int(st[2])
	var need_block: bool = incoming > b.player.block
	var best: int = -1
	var best_score: float = -1.0
	for i in range(b.hand.size()):
		var c: Dictionary = Data.get_card(b.hand[i])
		if bool(c["unplayable"]) or int(c["cost"]) > b.energy:
			continue
		var score: float = 1.0
		var has_block: bool = false
		for f in c["fx"]:
			if f[0] == "block": has_block = true
			if f[0] == "damage": score += float(f[1]) * float(f[2]) * 0.3
			if f[0] in ["strength", "energy", "draw", "ritual", "extra_draw", "smolder"]: score += 6.0
			if f[0] in ["vuln", "weak", "burn"]: score += 2.5
		if has_block and need_block: score += 8.0
		if c["type"] == "power": score += 6.0
		score -= float(c["cost"]) * 0.5
		if score > best_score:
			best_score = score
			best = i
	if best >= 0:
		var c2: Dictionary = Data.get_card(b.hand[best])
		b._on_card_pressed(best)
		var alive: Array = b._alive_enemies()
		if c2["target"] == "enemy" and alive.size() > 1:
			alive.sort_custom(func(x, y): return x.hp < y.hp)
			b._on_enemy_pressed(alive[0])
		else:
			b._on_card_pressed(best)
		return
	if b.chaos >= 100:
		b._on_ego()
		return
	b._on_end_turn()
