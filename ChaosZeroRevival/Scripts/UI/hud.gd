class_name Hud
extends PanelContainer
## Bar atas untuk layar run (peta, toko, rest, event, reward).

var host: Control
var _hp: Label
var _gold: Label
var _floor: Label
var _name: Label


func _init(h: Control) -> void:
	host = h
	add_theme_stylebox_override("panel", UIKit.box(Color(0.04, 0.07, 0.14, 0.92), Color("#2c4272"), 0, 0, 14))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	add_child(row)
	_name = UIKit.label("", 30, UIKit.COL_ACCENT)
	row.add_child(_name)
	_hp = UIKit.label("", 30, UIKit.COL_RED)
	row.add_child(_hp)
	_gold = UIKit.label("", 30, UIKit.COL_GOLD)
	row.add_child(_gold)
	_floor = UIKit.label("", 30, UIKit.COL_TEXT)
	row.add_child(_floor)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	var relic_b: Button = UIKit.button("Relik", Vector2(150, 58), 26)
	relic_b.pressed.connect(func() -> void: UIKit.relic_list(host))
	row.add_child(relic_b)
	var deck_b: Button = UIKit.button("Deck", Vector2(150, 58), 26)
	deck_b.pressed.connect(func() -> void: UIKit.card_grid(host, "Deck kamu", Game.run["deck"], Callable(), "Tutup", true))
	row.add_child(deck_b)
	var menu_b: Button = UIKit.button("Menu", Vector2(150, 58), 26)
	menu_b.pressed.connect(func() -> void: UIKit.pause_menu(host, false))
	row.add_child(menu_b)


func _ready() -> void:
	refresh()


func refresh() -> void:
	var run: Dictionary = Game.run
	var ch: Dictionary = Data.CHARACTERS[run["char"]]
	_name.text = "%s  [Ch.%d]" % [ch["name"], int(run["chapter"])]
	_hp.text = "HP %d/%d" % [int(run["hp"]), int(run["max_hp"])]
	_gold.text = "Gold %d" % int(run["gold"])
	_floor.text = "Lantai %d/%d" % [mini(int(run["floor"]) + 1, Game.TOTAL_FLOORS), Game.TOTAL_FLOORS]
