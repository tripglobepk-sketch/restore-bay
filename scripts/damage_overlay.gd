class_name DamageOverlay
extends Control
## Paints the visible damage (cracks, broken lamp, dents, rusted arches) on the
## exterior view. Purely procedural lines and shapes, no extra artwork needed.

var parts: Array[String] = []


func set_parts(list: Array) -> void:
	parts.clear()
	for p in list:
		parts.append(String(p))
	queue_redraw()


func remove_part(id: String) -> void:
	parts.erase(id)
	queue_redraw()


func clear_parts() -> void:
	parts.clear()
	queue_redraw()


func _draw() -> void:
	for p in parts:
		var info: Dictionary = GameData.REPAIR_PARTS.get(p, GameData.REPAIR_PARTS["headlight"])
		var c: Vector2 = info["pos"] * size
		match p:
			"windshield":
				_draw_cracks(c, size.x * 0.16)
			"headlight":
				_draw_broken_lamp(c, size.x * 0.075)
			"dent":
				_draw_dent(c, size.x * 0.1)
			"rusthole":
				_draw_rust_hole(c, size.x * 0.075)


func _draw_cracks(c: Vector2, radius: float) -> void:
	draw_circle(c, radius * 0.22, Color(1, 1, 1, 0.10))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(c.x + c.y)
	for i in 9:
		var ang := TAU * float(i) / 9.0 + rng.randf_range(-0.2, 0.2)
		var length := radius * rng.randf_range(0.7, 1.15)
		var prev := c
		var steps := 3
		for s in steps:
			var t := float(s + 1) / steps
			var pt := c + Vector2(cos(ang), sin(ang)) * length * t
			pt += Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6))
			draw_line(prev, pt, Color(0, 0, 0, 0.35), 3.0, true)
			draw_line(prev, pt, Color(1, 1, 1, 0.75), 1.4, true)
			if s == 1:
				var br := ang + rng.randf_range(-0.9, 0.9)
				draw_line(pt, pt + Vector2(cos(br), sin(br)) * radius * 0.35,
					Color(1, 1, 1, 0.55), 1.1, true)
			prev = pt
	draw_circle(c, radius * 0.10, Color(1, 1, 1, 0.8))


func _draw_broken_lamp(c: Vector2, r: float) -> void:
	draw_circle(c, r * 1.1, Color(0.05, 0.06, 0.07, 0.55))
	draw_circle(c, r * 0.9, Color(0.16, 0.18, 0.2, 0.9))
	for i in 7:
		var ang := TAU * float(i) / 7.0
		draw_line(c, c + Vector2(cos(ang), sin(ang)) * r * 0.85,
			Color(0.72, 0.78, 0.82, 0.5), 1.6, true)
	draw_line(c + Vector2(-r, -r * 0.5), c + Vector2(r * 0.6, r * 0.7),
		Color(0, 0, 0, 0.5), 3.0, true)


func _draw_dent(c: Vector2, r: float) -> void:
	draw_circle(c, r, Color(0, 0, 0, 0.35))
	draw_circle(c + Vector2(-r * 0.18, -r * 0.18), r * 0.72, Color(0, 0, 0, 0.28))
	draw_arc(c, r * 0.95, 0.6, 4.2, 24, Color(1, 1, 1, 0.28), 3.0, true)
	for i in 5:
		var y := c.y - r * 0.5 + i * r * 0.28
		draw_line(Vector2(c.x - r * 0.7, y), Vector2(c.x + r * 0.7, y + r * 0.1),
			Color(1, 1, 1, 0.08), 2.0, true)


func _draw_rust_hole(c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 12:
		var ang := TAU * float(i) / 12.0
		var rr := r * (0.7 + 0.35 * sin(float(i) * 2.3))
		pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
	draw_colored_polygon(pts, Color(0.24, 0.12, 0.05, 0.92))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.55, 0.3, 0.12, 0.9), 4.0, true)
	for i in 4:
		var ang2 := TAU * float(i) / 4.0 + 0.4
		var start := c + Vector2(cos(ang2), sin(ang2)) * r * 0.9
		draw_line(start, start + Vector2(cos(ang2), sin(ang2)) * r * 0.6,
			Color(0.5, 0.26, 0.1, 0.55), 3.0, true)
