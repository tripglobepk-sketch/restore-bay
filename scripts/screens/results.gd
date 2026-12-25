extends Control
## Results screen: score, stars, pay and the next step.

var app: Node
var payload: Dictionary = {}


func build(main_app: Node, data: Dictionary) -> void:
	app = main_app
	payload = data
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.texture = load("res://assets/studio/bay.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)

	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.06, 0.08, 0.7)
	tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tint.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(tint)

	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(centre)

	var card := UITheme.panel(26)
	card.custom_minimum_size = Vector2(600, 0)
	centre.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)

	var done := UITheme.label("JOB COMPLETE", 20, UITheme.GOLD, true)
	done.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(done)
	var name_l := UITheme.label(String(payload.get("vehicle", "Vehicle")), 34, UITheme.INK, true)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(name_l)
	var preview := TextureRect.new()
	preview.texture = load(GameData.vehicle_for_level(int(payload["level_index"]))["exterior"])
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.custom_minimum_size.y = 260
	v.add_child(preview)
	var compare := UITheme.button("Hold for arrival condition", "", 19)
	var dirty := DirtCanvas.new()
	var job := GameData.level(int(payload["level_index"]))
	dirty.setup(preview.texture.resource_path, "res://assets/tex/dirt_ext.png", "res://assets/tex/rust_ext.png", "", job["grime"], job["rust"])
	compare.button_down.connect(func(): preview.material = dirty.dirt_material)
	compare.button_up.connect(func(): preview.material = null)
	v.add_child(compare)
	dirty.visible = false
	v.add_child(dirty)

	if bool(payload.get("first_clear", false)):
		var badge := UITheme.label("First restoration complete", 18, UITheme.TEAL)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(badge)

	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 14)
	v.add_child(stars_row)
	var star_nodes: Array[TextureRect] = []
	for i in 3:
		var t := TextureRect.new()
		t.texture = load("res://assets/ui/glyph_star_empty.svg")
		t.custom_minimum_size = Vector2(92, 92)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.pivot_offset = Vector2(46, 46)
		stars_row.add_child(t)
		star_nodes.append(t)

	v.add_child(UITheme.separator(1, Color(1, 1, 1, 0.14)))

	var score := int(payload.get("score", 0))
	var coins := int(payload.get("coins", 0))
	var time := float(payload.get("time", 0.0))
	var accuracy := float(payload.get("accuracy", 1.0))
	v.add_child(_row("Score", "%d" % score, UITheme.GOLD))
	v.add_child(_row("Paid", "%d coins" % coins, UITheme.INK))
	if payload.get("contract", false):
		v.add_child(_row("Daily contract included", "+250", UITheme.TEAL))
	v.add_child(_row("Time", "%d:%02d" % [int(time) / 60, int(time) % 60], UITheme.INK))
	v.add_child(_row("Technique", "%d%%" % int(round(accuracy * 100.0)),
		UITheme.TEAL if accuracy > 0.75 else UITheme.INK))

	var best := int(payload.get("best_score", 0))
	if score >= best and score > 0:
		var best_l := UITheme.label("New personal best", 17, UITheme.TEAL)
		best_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(best_l)

	v.add_child(UITheme.spacer(4))

	var idx := int(payload.get("level_index", 0))
	var has_next := idx + 1 < GameData.LEVELS.size() and SaveManager.is_level_unlocked(idx + 1)
	if has_next:
		var next := UITheme.primary_button("Next job", "res://assets/ui/glyph_play.svg")
		next.pressed.connect(func():
			AudioFX.play("ui_click")
			app.start_level(idx + 1))
		v.add_child(next)
	else:
		var home := UITheme.primary_button("Back to the bay", "res://assets/ui/glyph_home.svg")
		home.pressed.connect(func():
			AudioFX.play("ui_click")
			app.go_menu())
		v.add_child(home)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var replay := UITheme.button("Replay", "res://assets/ui/glyph_back.svg", 20)
	replay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay.pressed.connect(func():
		AudioFX.play("ui_click")
		app.start_level(idx))
	row.add_child(replay)
	if has_next:
		var menu := UITheme.button("Garage", "res://assets/ui/glyph_garage.svg", 20)
		menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		menu.pressed.connect(func():
			AudioFX.play("ui_click")
			app.go_garage())
		row.add_child(menu)
	else:
		var trophies := UITheme.button("Garage", "res://assets/ui/glyph_garage.svg", 20)
		trophies.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		trophies.pressed.connect(func():
			AudioFX.play("ui_click")
			app.go_garage())
		row.add_child(trophies)
	v.add_child(row)

	FX.pop(card)
	_animate_stars(star_nodes, int(payload.get("stars", 1)))
	_confetti()


func _row(title: String, value: String, color: Color) -> Control:
	var h := HBoxContainer.new()
	var l := UITheme.label(title, 20, UITheme.MUTED)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(UITheme.label(value, 22, color, true))
	return h


func _animate_stars(nodes: Array[TextureRect], stars: int) -> void:
	for i in nodes.size():
		var t := nodes[i]
		t.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(0.25 + i * 0.18)
		tw.tween_callback(func():
			t.modulate.a = 1.0
			if i < stars:
				t.texture = load("res://assets/ui/glyph_star.svg")
				AudioFX.play("star", 1.0 + i * 0.12)
				Haptics.tap()
				FX.burst(self, t.global_position - global_position + t.size * 0.5,
					"res://assets/tex/spark.png", UITheme.GOLD, 14, 220.0, 0.7, 26.0, 160.0))
		tw.tween_property(t, "scale", Vector2(1.15, 1.15), 0.1)
		tw.tween_property(t, "scale", Vector2.ONE, 0.16)


func _confetti() -> void:
	AudioFX.play("level_complete")
	Haptics.success()
	for i in 5:
		var p := CPUParticles2D.new()
		p.texture = load("res://assets/tex/spark.png")
		p.amount = 18
		p.one_shot = true
		p.explosiveness = 0.9
		p.lifetime = 1.6
		p.position = Vector2(size.x * (0.2 + 0.15 * i), -30)
		p.direction = Vector2(0, 1)
		p.spread = 35.0
		p.initial_velocity_min = 160.0
		p.initial_velocity_max = 340.0
		p.gravity = Vector2(0, 380)
		p.scale_amount_min = 0.2
		p.scale_amount_max = 0.5
		p.color = [UITheme.GOLD, UITheme.TEAL, Color(1, 1, 1)][i % 3]
		p.z_index = 30
		add_child(p)
		p.emitting = true
