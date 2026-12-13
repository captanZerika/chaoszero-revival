class_name AvatarView
extends Control
## Avatar placeholder buatan sendiri, digambar dengan kode (tanpa aset gambar).

var color: Color = Color.WHITE
var kind: int = 0
var big: bool = false


func _init(c: Color = Color.WHITE, k: int = 0, s: float = 160.0, is_big: bool = false) -> void:
	color = c
	kind = k
	big = is_big
	custom_minimum_size = Vector2(s, s)
	size = Vector2(s, s)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _poly(center: Vector2, r: float, sides: int, rot: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(sides):
		var a: float = rot + TAU * float(i) / float(sides)
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	return pts


func _draw() -> void:
	var c: Vector2 = size / 2.0
	var r: float = minf(size.x, size.y) * 0.42
	var dark: Color = color.darkened(0.5)
	var pts: PackedVector2Array
	match kind % 4:
		0:
			pts = _poly(c, r, 28, 0.0)
		1:
			pts = _poly(c, r * 1.05, 6, 0.0)
		2:
			pts = _poly(c + Vector2(0, r * 0.1), r * 1.15, 3, -PI / 2.0)
		_:
			pts = _poly(c, r * 1.12, 4, PI / 4.0)
	if big:
		draw_colored_polygon(_poly(c, r * 1.25, 28, 0.0), Color(color.r, color.g, color.b, 0.15))
	draw_colored_polygon(pts, color)
	var line := pts.duplicate()
	line.append(pts[0])
	draw_polyline(line, dark, 4.0, true)
	# mata
	var ex: float = r * 0.36
	var ey: float = -r * 0.08
	for sx in [-1.0, 1.0]:
		var p: Vector2 = c + Vector2(ex * sx, ey)
		draw_circle(p, r * 0.2, Color(1, 1, 1))
		draw_circle(p + Vector2(0, r * 0.03), r * 0.1, Color(0.05, 0.05, 0.1))
	# mulut
	draw_line(c + Vector2(-r * 0.25, r * 0.38), c + Vector2(r * 0.25, r * 0.38), dark, 4.0, true)
