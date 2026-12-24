class_name FX
extends RefCounted
## Small helpers for particle bursts, floating score text and screen shake.

static func burst(parent: Node, pos: Vector2, texture_path: String, color: Color,
		count: int = 16, speed: float = 220.0, lifetime: float = 0.6,
		size: float = 18.0, gravity: float = 220.0) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var p := CPUParticles2D.new()
	if ResourceLoader.exists(texture_path):
		p.texture = load(texture_path)
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = count
	p.lifetime = lifetime
	p.direction = Vector2(0, -1)
	p.spread = 55.0
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, gravity)
	p.scale_amount_min = size * 0.008
	p.scale_amount_max = size * 0.016
	p.color = color
	p.z_index = 20
	parent.add_child(p)
	p.finished.connect(p.queue_free)


static func drip(parent: Node, pos: Vector2, count: int = 6) -> void:
	burst(parent, pos, "res://assets/tex/droplet.png", Color(0.85, 0.95, 1, 0.95),
		count, 190.0, 0.55, 16.0, 620.0)


static func sparkle(parent: Node, pos: Vector2, color: Color = Color(1, 0.95, 0.7)) -> void:
	burst(parent, pos, "res://assets/tex/spark.png", color, 10, 160.0, 0.7, 26.0, -40.0)


static func dust_puff(parent: Node, pos: Vector2) -> void:
	burst(parent, pos, "res://assets/tex/soft.png", Color(0.78, 0.7, 0.58, 0.35),
		6, 120.0, 0.55, 24.0, -40.0)


static func float_text(parent: Node, pos: Vector2, text: String, color: Color = Color.WHITE,
		size: int = 30) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", UITheme.font_bold)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.65))
	l.add_theme_constant_override("outline_size", 8)
	l.position = pos - Vector2(40, 20)
	l.z_index = 40
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 90.0, 0.9).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.35)
	tw.chain().tween_callback(l.queue_free)


static func shake(node: Node, amount: float = 8.0, time: float = 0.22) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is Control:
		var c := node as Control
		var base := c.position
		var tw := c.create_tween()
		for i in 4:
			var dir := 1.0 if i % 2 == 0 else -1.0
			tw.tween_property(c, "position", base + Vector2(dir * amount, dir * amount * 0.4),
				time / 5.0)
		tw.tween_property(c, "position", base, time / 5.0)


static func pop(node: CanvasItem, from_scale: float = 0.7) -> void:
	if node == null or not is_instance_valid(node):
		return
	node.scale = Vector2(from_scale, from_scale)
	node.pivot_offset = (node as Control).size * 0.5 if node is Control else Vector2.ZERO
	node.create_tween().tween_property(node, "scale", Vector2.ONE, 0.28) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
