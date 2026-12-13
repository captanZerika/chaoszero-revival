class_name Combatant
extends RefCounted
## Data runtime untuk pemain/musuh di dalam battle.

var id: String = ""
var display_name: String = ""
var is_player: bool = false
var hp: int = 1
var max_hp: int = 1
var block: int = 0
var statuses: Dictionary = {}
var moves: Array = []
var pattern: String = "cycle"
var move_idx: int = 0
var color: Color = Color.WHITE
var kind: int = 0
var boss: bool = false
var elite: bool = false
var view: Dictionary = {}


func is_alive() -> bool:
	return hp > 0


func get_status(k: String) -> int:
	return int(statuses.get(k, 0))


func add_status(k: String, n: int) -> void:
	var v: int = get_status(k) + n
	if v == 0:
		statuses.erase(k)
	else:
		statuses[k] = v


func setup_enemy(enemy_id: String, hp_mult: float, dmg_mult: float) -> void:
	var d: Dictionary = Data.ENEMIES[enemy_id]
	id = enemy_id
	display_name = d["name"]
	max_hp = maxi(1, roundi(float(d["hp"]) * hp_mult))
	hp = max_hp
	color = Color.html(d["color"])
	kind = int(d.get("kind", 0))
	boss = bool(d.get("boss", false))
	elite = bool(d.get("elite", false))
	pattern = d["pattern"]
	moves = (d["moves"] as Array).duplicate(true)
	for mv in moves:
		for st in mv["steps"]:
			var s: Array = st
			if s[0] == "attack":
				s[1] = maxi(1, roundi(float(s[1]) * dmg_mult))
	if pattern == "random":
		move_idx = randi() % moves.size()


func current_move() -> Dictionary:
	return moves[move_idx]


func choose_next_move() -> void:
	if pattern == "random":
		var n: int = randi() % moves.size()
		if moves.size() > 1 and n == move_idx:
			n = (n + 1) % moves.size()
		move_idx = n
	else:
		move_idx = (move_idx + 1) % moves.size()
