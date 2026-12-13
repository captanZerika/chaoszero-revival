extends Node
## State global (autoload "Game"): run aktif, pengaturan, progres meta, simpan/muat OFFLINE
## (semua disimpan lokal di user://, tidak butuh internet).

signal back_requested

const SAVE_PATH := "user://run_save.dat"
const SETTINGS_PATH := "user://settings.dat"
const META_PATH := "user://meta.dat"

const SCENE_MENU := "res://Scenes/MainMenu/MainMenu.tscn"
const SCENE_SELECT := "res://Scenes/Menu/CharacterSelect.tscn"
const SCENE_MAP := "res://Scenes/Map/Map.tscn"
const SCENE_BATTLE := "res://Scenes/Battle/Battle.tscn"
const SCENE_REWARD := "res://Scenes/Run/Reward.tscn"
const SCENE_SHOP := "res://Scenes/Run/Shop.tscn"
const SCENE_REST := "res://Scenes/Run/Rest.tscn"
const SCENE_EVENT := "res://Scenes/Run/Event.tscn"
const SCENE_RESULT := "res://Scenes/Run/Result.tscn"

const TOTAL_FLOORS := 13   # lantai terakhir (index 12) = boss

var run: Dictionary = {}
var last_result: Dictionary = {}
var settings: Dictionary = {"music": 0.6, "sfx": 0.8, "shake": true, "vibrate": true, "speed": 1.0, "fps": 30}
var meta: Dictionary = {"runs": 0, "wins": 0, "best_floor": 0, "kills": 0}

var _fade: ColorRect
var _changing: bool = false


func _ready() -> void:
	randomize()
	get_tree().auto_accept_quit = false
	_load_settings()
	_load_meta()
	apply_fps()
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().root.theme = UIKit.build_theme()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back_requested.emit()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_save_settings()


# ---------------------------------------------------------------- scene
func goto(path: String) -> void:
	if _changing:
		return
	_changing = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.16)
	await tw.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.2)
	await tw2.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_changing = false


func apply_fps() -> void:
	Engine.max_fps = int(settings.get("fps", 30))


func speed_wait(t: float) -> float:
	return t / maxf(0.5, float(settings["speed"]))


# ---------------------------------------------------------------- run
func new_run(char_id: String) -> void:
	var ch: Dictionary = Data.CHARACTERS[char_id]
	var deck: Array = []
	for pair in ch["start"]:
		var p: Array = pair
		for i in int(p[1]):
			deck.append({"id": p[0], "up": false})
	run = {
		"char": char_id,
		"hp": int(ch["hp"]),
		"max_hp": int(ch["hp"]),
		"gold": 60,
		"deck": deck,
		"relics": [],
		"chapter": 1,
		"floor": 0,
		"map": gen_map(),
		"picked": [],
		"node": {},
		"stats": {"battles": 0, "kills": 0},
	}
	meta["runs"] = int(meta["runs"]) + 1
	_save_meta()
	save_run()


func gen_map() -> Array:
	var m: Array = []
	for f in range(TOTAL_FLOORS):
		var opts: Array = []
		if f == TOTAL_FLOORS - 1:
			opts = ["boss"]
		elif f == TOTAL_FLOORS - 2:
			opts = ["rest", "shop"]
		elif f == 0:
			opts = ["battle", "battle"]
		elif f == 6:
			opts = ["elite", "treasure", "battle"]
		else:
			var count: int = 2 + (randi() % 2)
			opts.append("battle")
			var guard: int = 0
			while opts.size() < count and guard < 50:
				guard += 1
				var t: String = _roll_node_type(f)
				if t != "battle" and opts.has(t):
					continue
				opts.append(t)
			opts.shuffle()
		var nodes: Array = []
		for t in opts:
			nodes.append({"type": t})
		m.append(nodes)
	return m


func _roll_node_type(f: int) -> String:
	var table: Array = [["battle", 40], ["event", 22]]
	if f >= 2:
		table.append(["shop", 10])
	if f >= 3:
		table.append(["rest", 12])
	if f >= 4:
		table.append(["elite", 12])
	var total: int = 0
	for e in table:
		total += int(e[1])
	var r: int = randi() % total
	for e in table:
		r -= int(e[1])
		if r < 0:
			return e[0]
	return "battle"


func enemy_hp_mult() -> float:
	return 1.0 + 0.4 * float(int(run.get("chapter", 1)) - 1)


func enemy_dmg_mult() -> float:
	return 1.0 + 0.25 * float(int(run.get("chapter", 1)) - 1)


func choose_node(idx: int) -> void:
	var f: int = int(run["floor"])
	var node: Dictionary = (run["map"][f][idx] as Dictionary).duplicate(true)
	node["idx"] = idx
	var t: String = node["type"]
	if t == "battle" or t == "elite" or t == "boss":
		node["enc"] = Data.pick_encounter(t, f)
	run["node"] = node
	match t:
		"battle", "elite", "boss": goto(SCENE_BATTLE)
		"shop": goto(SCENE_SHOP)
		"rest": goto(SCENE_REST)
		"event": goto(SCENE_EVENT)
		"treasure":
			run["reward"] = {"gold": 0, "kind": "treasure"}
			goto(SCENE_REWARD)


func finish_node() -> void:
	## Dipanggil setelah sebuah node selesai.
	var was_boss: bool = String(run["node"].get("type", "")) == "boss"
	(run["picked"] as Array).append(int(run["node"].get("idx", 0)))
	run["floor"] = int(run["floor"]) + 1
	run["node"] = {}
	run.erase("reward")
	if was_boss:
		_record_floor()
		last_result = {"won": true, "ended": false}
		goto(SCENE_RESULT)
	else:
		save_run()
		goto(SCENE_MAP)


func next_chapter() -> void:
	run["chapter"] = int(run["chapter"]) + 1
	run["floor"] = 0
	run["picked"] = []
	run["map"] = gen_map()
	run["hp"] = mini(int(run["max_hp"]), int(run["hp"]) + int(int(run["max_hp"]) * 0.4))
	save_run()
	goto(SCENE_MAP)


func end_run(won: bool) -> void:
	_record_floor()
	if won:
		meta["wins"] = int(meta["wins"]) + 1
	last_result = {"won": won, "ended": true, "char": run.get("char", "kael"),
		"floor": int(run.get("floor", 0)), "chapter": int(run.get("chapter", 1)),
		"gold": int(run.get("gold", 0)), "deck": (run.get("deck", []) as Array).size(),
		"relics": (run.get("relics", []) as Array).size(), "stats": run.get("stats", {})}
	_save_meta()
	clear_save()
	goto(SCENE_RESULT)


func _record_floor() -> void:
	var total: int = (int(run.get("chapter", 1)) - 1) * TOTAL_FLOORS + int(run.get("floor", 0))
	meta["best_floor"] = maxi(int(meta["best_floor"]), total)
	var st: Dictionary = run.get("stats", {})
	meta["kills"] = int(meta["kills"]) + int(st.get("kills", 0))
	st["kills"] = 0
	_save_meta()


# ---------------------------------------------------------------- helper run
func has_relic(id: String) -> bool:
	return (run.get("relics", []) as Array).has(id)


func add_relic(id: String) -> void:
	if id == "" or has_relic(id):
		return
	(run["relics"] as Array).append(id)
	if id == "titan_blood":
		run["max_hp"] = int(run["max_hp"]) + 15
		run["hp"] = int(run["hp"]) + 15


func add_card(id: String, up: bool = false) -> void:
	(run["deck"] as Array).append({"id": id, "up": up})


func heal(n: int) -> void:
	run["hp"] = mini(int(run["max_hp"]), int(run["hp"]) + n)


func lose_hp(n: int) -> void:
	run["hp"] = maxi(1, int(run["hp"]) - n)


func add_gold(n: int) -> void:
	run["gold"] = maxi(0, int(run["gold"]) + n)


func remove_cost() -> int:
	return 75 + 25 * int(run.get("removed", 0))


# ---------------------------------------------------------------- simpan
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_run() -> void:
	_write(SAVE_PATH, run)


func continue_run() -> bool:
	var d: Variant = _read(SAVE_PATH)
	if d is Dictionary and (d as Dictionary).has("char") and (d as Dictionary).has("map"):
		run = d
		return true
	return false


func clear_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func save_settings() -> void:
	_save_settings()


func reset_all_data() -> void:
	clear_save()
	meta = {"runs": 0, "wins": 0, "best_floor": 0, "kills": 0}
	_save_meta()


func _save_settings() -> void:
	_write(SETTINGS_PATH, settings)


func _load_settings() -> void:
	var d: Variant = _read(SETTINGS_PATH)
	if d is Dictionary:
		for k in (d as Dictionary).keys():
			settings[k] = d[k]


func _save_meta() -> void:
	_write(META_PATH, meta)


func _load_meta() -> void:
	var d: Variant = _read(META_PATH)
	if d is Dictionary:
		for k in (d as Dictionary).keys():
			meta[k] = d[k]


func _write(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("Gagal menyimpan: " + path)
		return
	f.store_var(data)
	f.close()


func _read(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var v: Variant = f.get_var()
	f.close()
	return v
