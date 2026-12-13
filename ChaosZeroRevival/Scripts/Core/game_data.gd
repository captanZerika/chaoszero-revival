extends Node
## Database game (autoload "Data"): kartu, musuh, relik, karakter.
## Semua nama, angka, dan desain adalah buatan sendiri (fan-made placeholder).

# Efek yang menarget pemain sendiri. Efek lain menarget musuh.
const SELF_FX: Array = ["block", "draw", "energy", "strength", "heal", "hp_loss", "thorns", "ritual", "extra_draw", "smolder", "chaos"]

const STATUS_INFO: Dictionary = {
	"strength": ["Strength", "#e8a33d"],
	"vuln": ["Vulnerable", "#d9534f"],
	"weak": ["Weak", "#8fa3b8"],
	"burn": ["Burn", "#ff7b2e"],
	"thorns": ["Duri", "#6fcf7f"],
	"ritual": ["Ritual", "#e8a33d"],
	"extra_draw": ["Tarik+", "#5bc0de"],
	"smolder": ["Bara", "#ff7b2e"],
}

const CHARACTERS: Dictionary = {
	"kael": {
		"name": "Kael", "title": "Vanguard", "hp": 80, "color": "#d9674f", "kind": 3,
		"desc": "Petarung garis depan. Block tebal, serangan berat, dan Strength yang menumpuk.",
		"start": [["strike", 5], ["guard", 4], ["bash", 1]],
		"ego": {"name": "Titan Overdrive", "target": "all", "text": "16 damage ke SEMUA musuh, +12 Block, +1 Strength.",
			"fx": [["damage", 16, 1], ["block", 12, 1], ["strength", 1, 1]]},
	},
	"lyra": {
		"name": "Lyra", "title": "Hexweaver", "hp": 70, "color": "#b567e0", "kind": 0,
		"desc": "Penyihir api. Menumpuk Burn dan melemahkan musuh sampai hangus.",
		"start": [["strike", 4], ["guard", 4], ["ember", 2]],
		"ego": {"name": "Crimson Eclipse", "target": "all", "text": "8 damage, 10 Burn, 2 Vulnerable ke SEMUA musuh.",
			"fx": [["damage", 8, 1], ["burn", 10, 1], ["vuln", 2, 1]]},
	},
	"nox": {
		"name": "Nox", "title": "Rift Runner", "hp": 65, "color": "#3fb8c9", "kind": 2,
		"desc": "Pelari celah dimensi. Kartu murah, tarik kartu, dan kombo energi beruntun.",
		"start": [["strike", 4], ["guard", 4], ["jab", 1], ["slipstream", 1]],
		"ego": {"name": "Zero Hour", "target": "self", "text": "+3 Energi, tarik 3 kartu, +10 Block.",
			"fx": [["energy", 3, 1], ["draw", 3, 1], ["block", 10, 1]]},
	},
}

# fx: [tipe, nilai, bonus_upgrade, (jumlah_hit)]
const CARDS: Dictionary = {
	# --- Kartu dasar ---
	"strike": {"name": "Strike", "cost": 1, "type": "attack", "target": "enemy", "rarity": "starter", "pool": "any", "fx": [["damage", 6, 3]]},
	"guard": {"name": "Guard", "cost": 1, "type": "skill", "target": "self", "rarity": "starter", "pool": "any", "fx": [["block", 5, 3]]},
	# --- Kael ---
	"bash": {"name": "Bash", "cost": 2, "type": "attack", "target": "enemy", "rarity": "starter", "pool": "kael", "fx": [["damage", 8, 3], ["vuln", 2, 1]]},
	"cleave": {"name": "Cleave", "cost": 1, "type": "attack", "target": "all", "rarity": "common", "pool": "kael", "fx": [["damage", 6, 3]]},
	"iron_wall": {"name": "Iron Wall", "cost": 2, "type": "skill", "target": "self", "rarity": "common", "pool": "kael", "fx": [["block", 14, 4]]},
	"rampage": {"name": "Rampage", "cost": 1, "type": "attack", "target": "enemy", "rarity": "common", "pool": "kael", "fx": [["damage", 10, 4], ["hp_loss", 2, 0]]},
	"warcry": {"name": "War Cry", "cost": 1, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "kael", "exhaust": true, "fx": [["strength", 2, 1], ["block", 4, 2]]},
	"crushing_blow": {"name": "Crushing Blow", "cost": 2, "type": "attack", "target": "enemy", "rarity": "uncommon", "pool": "kael", "fx": [["damage", 14, 4], ["vuln", 1, 1]]},
	"bulwark": {"name": "Bulwark", "cost": 1, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "kael", "fx": [["block", 8, 3], ["thorns", 2, 1]]},
	"titan_fist": {"name": "Titan Fist", "cost": 3, "type": "attack", "target": "enemy", "rarity": "rare", "pool": "kael", "fx": [["damage", 26, 8]]},
	"fortify": {"name": "Fortify", "cost": 2, "type": "skill", "target": "self", "rarity": "rare", "pool": "kael", "exhaust": true, "fx": [["block", 22, 8]]},
	"momentum": {"name": "Momentum", "cost": 1, "type": "power", "target": "self", "rarity": "rare", "pool": "kael", "up_cost": 0, "fx": [["ritual", 1, 0]]},
	# --- Lyra ---
	"ember": {"name": "Ember", "cost": 1, "type": "attack", "target": "enemy", "rarity": "starter", "pool": "lyra", "fx": [["damage", 3, 2], ["burn", 4, 2]]},
	"flame_lash": {"name": "Flame Lash", "cost": 1, "type": "attack", "target": "enemy", "rarity": "common", "pool": "lyra", "fx": [["damage", 5, 2], ["burn", 3, 2]]},
	"cinder_rain": {"name": "Cinder Rain", "cost": 2, "type": "attack", "target": "all", "rarity": "common", "pool": "lyra", "fx": [["damage", 3, 2], ["burn", 4, 2]]},
	"curse_mark": {"name": "Curse Mark", "cost": 1, "type": "skill", "target": "enemy", "rarity": "common", "pool": "lyra", "fx": [["vuln", 2, 1], ["weak", 2, 1]]},
	"ashen_veil": {"name": "Ashen Veil", "cost": 1, "type": "skill", "target": "all", "rarity": "common", "pool": "lyra", "fx": [["block", 7, 3], ["burn", 2, 1]]},
	"ignite": {"name": "Ignite", "cost": 1, "type": "skill", "target": "enemy", "rarity": "uncommon", "pool": "lyra", "up_cost": 0, "fx": [["burn_double", 0, 0]]},
	"blaze_pact": {"name": "Blaze Pact", "cost": 0, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "lyra", "fx": [["hp_loss", 3, 0], ["draw", 2, 1]]},
	"soul_siphon": {"name": "Soul Siphon", "cost": 2, "type": "attack", "target": "enemy", "rarity": "uncommon", "pool": "lyra", "fx": [["damage", 8, 3], ["heal", 4, 2]]},
	"inferno": {"name": "Inferno", "cost": 3, "type": "attack", "target": "all", "rarity": "rare", "pool": "lyra", "fx": [["damage", 10, 4], ["burn", 6, 3]]},
	"smolder": {"name": "Smolder", "cost": 1, "type": "power", "target": "self", "rarity": "rare", "pool": "lyra", "up_cost": 0, "fx": [["smolder", 2, 0]]},
	# --- Nox ---
	"jab": {"name": "Jab", "cost": 0, "type": "attack", "target": "enemy", "rarity": "starter", "pool": "nox", "fx": [["damage", 3, 2]]},
	"slipstream": {"name": "Slipstream", "cost": 0, "type": "skill", "target": "self", "rarity": "starter", "pool": "nox", "fx": [["draw", 1, 1]]},
	"blink_strike": {"name": "Blink Strike", "cost": 0, "type": "attack", "target": "enemy", "rarity": "common", "pool": "nox", "fx": [["damage", 4, 2], ["draw", 1, 0]]},
	"shadow_step": {"name": "Shadow Step", "cost": 1, "type": "skill", "target": "self", "rarity": "common", "pool": "nox", "fx": [["block", 6, 3], ["draw", 1, 0]]},
	"fan_knives": {"name": "Fan of Knives", "cost": 1, "type": "attack", "target": "all", "rarity": "common", "pool": "nox", "fx": [["damage", 4, 2]]},
	"exploit": {"name": "Exploit", "cost": 1, "type": "attack", "target": "enemy", "rarity": "common", "pool": "nox", "fx": [["damage", 8, 3], ["weak", 2, 1]]},
	"adrenaline": {"name": "Adrenaline", "cost": 0, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "nox", "exhaust": true, "fx": [["energy", 1, 1], ["draw", 1, 1]]},
	"phase_shift": {"name": "Phase Shift", "cost": 1, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "nox", "exhaust": true, "fx": [["block", 12, 4]]},
	"overclock": {"name": "Overclock", "cost": 1, "type": "skill", "target": "self", "rarity": "rare", "pool": "nox", "exhaust": true, "fx": [["energy", 2, 1], ["hp_loss", 3, 0]]},
	"thousand_cuts": {"name": "Thousand Cuts", "cost": 2, "type": "attack", "target": "enemy", "rarity": "rare", "pool": "nox", "fx": [["damage", 3, 1, 5]]},
	"afterimage": {"name": "Afterimage", "cost": 1, "type": "power", "target": "self", "rarity": "rare", "pool": "nox", "up_cost": 0, "fx": [["extra_draw", 1, 0]]},
	# --- Netral ---
	"haymaker": {"name": "Haymaker", "cost": 2, "type": "attack", "target": "enemy", "rarity": "common", "pool": "any", "fx": [["damage", 13, 4]]},
	"brace": {"name": "Brace", "cost": 1, "type": "skill", "target": "self", "rarity": "common", "pool": "any", "fx": [["block", 9, 3]]},
	"focus": {"name": "Focus", "cost": 1, "type": "skill", "target": "self", "rarity": "common", "pool": "any", "fx": [["draw", 2, 1]]},
	"mend": {"name": "Mend", "cost": 2, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "any", "exhaust": true, "fx": [["heal", 8, 4]]},
	"power_cell": {"name": "Power Cell", "cost": 0, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "any", "exhaust": true, "fx": [["energy", 1, 1]]},
	"chaos_burst": {"name": "Chaos Burst", "cost": 1, "type": "skill", "target": "self", "rarity": "uncommon", "pool": "any", "exhaust": true, "fx": [["chaos", 40, 20]]},
	# --- Kutukan ---
	"static_noise": {"name": "Static Noise", "cost": 0, "type": "curse", "target": "self", "rarity": "curse", "pool": "none", "unplayable": true, "fx": []},
}

const RELICS: Dictionary = {
	"iron_charm": {"name": "Jimat Besi", "desc": "Giliran pertama: dapat 6 Block.", "rarity": "common"},
	"sharp_edge": {"name": "Bilah Tajam", "desc": "Awal battle: +1 Strength.", "rarity": "common"},
	"bloodstone": {"name": "Batu Darah", "desc": "Setelah battle: pulihkan 6 HP.", "rarity": "common"},
	"thorn_ring": {"name": "Cincin Duri", "desc": "Awal battle: dapat 2 Duri.", "rarity": "common"},
	"lucky_coin": {"name": "Koin Keberuntungan", "desc": "Gold dari battle +30%.", "rarity": "common"},
	"adrenal_gland": {"name": "Kelenjar Adrenal", "desc": "Giliran pertama: +1 Energi.", "rarity": "uncommon"},
	"bag_of_cards": {"name": "Tas Kartu", "desc": "Giliran pertama: tarik +2 kartu.", "rarity": "uncommon"},
	"chaos_prism": {"name": "Prisma Chaos", "desc": "Battle dimulai dengan 40 Chaos.", "rarity": "uncommon"},
	"memory_shard": {"name": "Pecahan Memori", "desc": "Reward kartu menawarkan 1 pilihan tambahan.", "rarity": "uncommon"},
	"titan_blood": {"name": "Darah Titan", "desc": "+15 Max HP (langsung).", "rarity": "rare"},
}

const ENEMIES: Dictionary = {
	"rift_slime": {"name": "Rift Slime", "hp": 24, "color": "#58c47a", "kind": 0, "pattern": "cycle", "moves": [
		{"name": "Splash", "steps": [["attack", 6, 1]]},
		{"name": "Harden", "steps": [["block", 7]]},
		{"name": "Slam", "steps": [["attack", 9, 1]]}]},
	"glitch_hound": {"name": "Glitch Hound", "hp": 20, "color": "#e0a23a", "kind": 2, "pattern": "cycle", "moves": [
		{"name": "Bite", "steps": [["attack", 4, 2]]},
		{"name": "Snap", "steps": [["attack", 3, 1], ["debuff", "weak", 1]]},
		{"name": "Lunge", "steps": [["attack", 9, 1]]}]},
	"rust_sentinel": {"name": "Rust Sentinel", "hp": 36, "color": "#a0714d", "kind": 3, "pattern": "cycle", "moves": [
		{"name": "Guard Up", "steps": [["block", 9]]},
		{"name": "Pulse", "steps": [["attack", 10, 1]]},
		{"name": "Overheat", "steps": [["buff", "strength", 2]]},
		{"name": "Pulse", "steps": [["attack", 10, 1]]}]},
	"void_cultist": {"name": "Void Cultist", "hp": 28, "color": "#8a5cc2", "kind": 1, "pattern": "cycle", "moves": [
		{"name": "Chant", "steps": [["buff", "strength", 2]]},
		{"name": "Bolt", "steps": [["attack", 6, 1]]},
		{"name": "Hex", "steps": [["debuff", "vuln", 2]]},
		{"name": "Bolt", "steps": [["attack", 6, 1]]}]},
	"echo_wraith": {"name": "Echo Wraith", "hp": 26, "color": "#6fa8dc", "kind": 2, "pattern": "random", "moves": [
		{"name": "Wail", "steps": [["attack", 5, 1], ["debuff", "weak", 1]]},
		{"name": "Drain", "steps": [["attack", 8, 1]]},
		{"name": "Fade", "steps": [["block", 8]]}]},
	"shard_golem": {"name": "Shard Golem", "hp": 46, "color": "#7fa6b8", "kind": 1, "pattern": "cycle", "moves": [
		{"name": "Crush", "steps": [["attack", 12, 1]]},
		{"name": "Reform", "steps": [["block", 14]]},
		{"name": "Shatter", "steps": [["attack", 7, 2]]}]},
	"spore_mother": {"name": "Spore Mother", "hp": 34, "color": "#9bbf4a", "kind": 0, "pattern": "cycle", "moves": [
		{"name": "Spore Cloud", "steps": [["debuff", "weak", 2]]},
		{"name": "Lash", "steps": [["attack", 7, 1]]},
		{"name": "Bloom", "steps": [["heal", 6], ["block", 6]]},
		{"name": "Lash", "steps": [["attack", 7, 1]]}]},
	# Elite
	"iron_warden": {"name": "Iron Warden", "hp": 82, "color": "#c2c9d1", "kind": 3, "elite": true, "pattern": "cycle", "moves": [
		{"name": "Fortify", "steps": [["block", 14], ["buff", "strength", 2]]},
		{"name": "Hammer", "steps": [["attack", 16, 1]]},
		{"name": "Flurry", "steps": [["attack", 5, 3]]}]},
	"nightmare_knight": {"name": "Nightmare Knight", "hp": 96, "color": "#5a3a8c", "kind": 2, "elite": true, "pattern": "cycle", "moves": [
		{"name": "Dread Slash", "steps": [["attack", 11, 1], ["debuff", "vuln", 1]]},
		{"name": "Dark Oath", "steps": [["buff", "strength", 3]]},
		{"name": "Nightfall", "steps": [["attack", 7, 2]]},
		{"name": "Execute", "steps": [["attack", 18, 1]]}]},
	# Boss
	"hollow_regent": {"name": "The Hollow Regent", "hp": 170, "color": "#e04f6e", "kind": 1, "elite": true, "boss": true, "pattern": "cycle", "moves": [
		{"name": "Royal Decree", "steps": [["buff", "strength", 1], ["block", 15]]},
		{"name": "Scepter Strike", "steps": [["attack", 14, 1]]},
		{"name": "Court of Ruin", "steps": [["attack", 6, 3]]},
		{"name": "Chains of Oblivion", "steps": [["attack", 8, 1], ["debuff", "weak", 2], ["debuff", "vuln", 2]]},
		{"name": "Scepter Strike", "steps": [["attack", 14, 1]]},
		{"name": "Judgement", "steps": [["attack", 24, 1]]}]},
}

const ENCOUNTERS_EARLY: Array = [["rift_slime"], ["glitch_hound", "glitch_hound"], ["rift_slime", "glitch_hound"]]
const ENCOUNTERS_MID: Array = [["rust_sentinel"], ["void_cultist", "glitch_hound"], ["echo_wraith", "rift_slime"], ["spore_mother"], ["void_cultist", "void_cultist"]]
const ENCOUNTERS_LATE: Array = [["shard_golem"], ["rust_sentinel", "echo_wraith"], ["spore_mother", "void_cultist"], ["shard_golem", "glitch_hound"]]
const ELITES: Array = [["iron_warden"], ["nightmare_knight"]]
const BOSSES: Array = [["hollow_regent"]]


func get_card(inst: Dictionary) -> Dictionary:
	## Mengembalikan kartu yang sudah "diselesaikan" (upgrade diterapkan, teks dibuat).
	var base: Dictionary = CARDS[inst["id"]]
	var up: bool = bool(inst.get("up", false))
	var c: Dictionary = {}
	c["id"] = inst["id"]
	c["name"] = String(base["name"]) + ("+" if up else "")
	c["type"] = base["type"]
	c["target"] = base["target"]
	c["rarity"] = base["rarity"]
	c["exhaust"] = bool(base.get("exhaust", false))
	c["unplayable"] = bool(base.get("unplayable", false))
	c["up"] = up
	var cost: int = int(base["cost"])
	if up and base.has("up_cost"):
		cost = int(base["up_cost"])
	c["cost"] = cost
	var fx: Array = []
	for f in base["fx"]:
		var a: Array = f
		var v: int = int(a[1])
		if up:
			v += int(a[2])
		var hits: int = 1
		if a.size() > 3:
			hits = int(a[3])
		fx.append([a[0], v, hits])
	c["fx"] = fx
	c["text"] = card_text(c)
	return c


func can_upgrade(inst: Dictionary) -> bool:
	if bool(inst.get("up", false)):
		return false
	var base: Dictionary = CARDS[inst["id"]]
	if base["type"] == "curse":
		return false
	if base.has("up_cost"):
		return true
	for f in base["fx"]:
		var a: Array = f
		if int(a[2]) > 0:
			return true
	return false


func card_text(c: Dictionary) -> String:
	var lines: PackedStringArray = PackedStringArray()
	var all: bool = c["target"] == "all"
	for f in c["fx"]:
		var a: Array = f
		var t: String = a[0]
		var v: int = a[1]
		var n: int = a[2]
		var s: String = ""
		match t:
			"damage":
				s = "Serang %d" % v
				if n > 1:
					s += " x%d" % n
				if all:
					s += " ke SEMUA"
			"block": s = "Dapat %d Block" % v
			"draw": s = "Tarik %d kartu" % v
			"energy": s = "Dapat %d Energi" % v
			"strength": s = "Dapat %d Strength" % v
			"heal": s = "Pulihkan %d HP" % v
			"hp_loss": s = "Kehilangan %d HP" % v
			"thorns": s = "Dapat %d Duri" % v
			"ritual": s = "Tiap giliran: +%d Strength" % v
			"extra_draw": s = "Tiap giliran: tarik +%d kartu" % v
			"smolder": s = "Tiap giliran: %d Burn ke semua musuh" % v
			"chaos": s = "Isi %d Chaos" % v
			"burn":
				s = "Beri %d Burn" % v
				if all:
					s += " ke SEMUA"
			"vuln": s = "Beri %d Vulnerable" % v
			"weak": s = "Beri %d Weak" % v
			"burn_double": s = "Gandakan Burn musuh"
		if s != "":
			lines.append(s)
	if c["unplayable"]:
		lines.append("Tidak bisa dimainkan.")
	if c["exhaust"]:
		lines.append("Exhaust.")
	return "\n".join(lines)


func pick_encounter(kind: String, floor_idx: int) -> Array:
	var pool: Array
	if kind == "boss":
		pool = BOSSES
	elif kind == "elite":
		pool = ELITES
	elif floor_idx < 3:
		pool = ENCOUNTERS_EARLY
	elif floor_idx < 8:
		pool = ENCOUNTERS_MID
	else:
		pool = ENCOUNTERS_LATE
	var enc: Array = pool[randi() % pool.size()]
	return enc.duplicate()


func card_pool(char_id: String, rarity: String) -> Array:
	var out: Array = []
	for id in CARDS.keys():
		var c: Dictionary = CARDS[id]
		if c["rarity"] != rarity:
			continue
		if c["pool"] == "any" or c["pool"] == char_id:
			out.append(id)
	return out


func random_card_id(char_id: String, elite: bool = false) -> String:
	var r: float = randf()
	var rarity: String = "common"
	if elite:
		if r > 0.85: rarity = "rare"
		elif r > 0.40: rarity = "uncommon"
	else:
		if r > 0.93: rarity = "rare"
		elif r > 0.62: rarity = "uncommon"
	var pool: Array = card_pool(char_id, rarity)
	if pool.is_empty():
		pool = card_pool(char_id, "common")
	return pool[randi() % pool.size()]


func random_card_choices(char_id: String, count: int, elite: bool = false) -> Array:
	var ids: Array = []
	var guard: int = 0
	while ids.size() < count and guard < 100:
		guard += 1
		var id: String = random_card_id(char_id, elite)
		if not ids.has(id):
			ids.append(id)
	return ids


func random_relic(owned: Array) -> String:
	var pool: Array = []
	for id in RELICS.keys():
		if not owned.has(id):
			pool.append(id)
	if pool.is_empty():
		return ""
	return pool[randi() % pool.size()]


func status_name(k: String) -> String:
	if STATUS_INFO.has(k):
		return STATUS_INFO[k][0]
	return k


func status_color(k: String) -> Color:
	if STATUS_INFO.has(k):
		return Color.html(STATUS_INFO[k][1])
	return Color.WHITE
