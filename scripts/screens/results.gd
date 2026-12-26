extends Control
## Results screen: score, stars, pay, optional rewarded offer and the next step.

var app: Node
var payload: Dictionary = {}
var _reward_note: Label = null
var _paid_label: Label = null
var _reward_btn: Button = null
var _base_coins := 0


func build(main_app: Node, data: Dictionary) -> void:
	app = main_app
	payload = data
	_base_coins = int(payload.get("coins", 0))
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var compact := UITheme.is_compact()

	var bg := TextureRect.new()
	bg.texture = load("res://assets/studio/bay.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)

	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.06, 0.08, 0.74)
	tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tint.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(tint)

	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(centre)

	var card := UITheme.panel(14 if compact else 26)
	card.custom_minimum_size = Vector2(minf(660.0, UITheme.view_size().x - 22.0), 0)
	centre.add_child(card)

	var star_nodes: Array[TextureRect] = []
	var idx := int(payload.get("level_index", 0))
	var has_next := idx + 1 < GameData.LEVELS.size() and SaveManager.is_level_unlocked(idx + 1)
	if compact:
		_build_compact(card, star_nodes, idx, has_next)
	else:
		_build_tall(card, star_nodes, idx, has_next)

	FX.pop(card)
	_animate_stars(star_nodes, int(payload.get("stars", 1)))
	_confetti()
	call_deferred("_after_open")


func _after_open() -> void:
	HostBridge.request_interstitial()


func _add_preview(parent: Control, compact: bool) -> void:
	var preview := TextureRect.new()
	preview.texture = load(GameData.vehicle_for_level(int(payload["level_index"]))["exterior"])
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.custom_minimum_size.y = 126 if compact else 250
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(preview)
	var compare := UITheme.button("Hold for arrival condition", "", 15 if compact else 19)
	if compact:
		compare.custom_minimum_size.y = 38
	compare.button_down.connect(func(): preview.material = _arrival_material())
	compare.button_up.connect(func(): preview.material = null)
	parent.add_child(compare)


var _dirty_cache: DirtCanvas = null

func _arrival_material() -> Material:
	if _dirty_cache == null:
		_dirty_cache = DirtCanvas.new()
		var job := GameData.level(int(payload["level_index"]))
		_dirty_cache.setup(String(GameData.vehicle_for_level(int(payload["level_index"]))["exterior"]), "res://assets/tex/dirt_ext.png",
			"res://assets/tex/rust_ext.png", "", job["grime"], job["rust"])
		_dirty_cache.visible = false
		add_child(_dirty_cache)
	return _dirty_cache.dirt_material


func _star_nodes_to(row: HBoxContainer, star_nodes: Array[TextureRect], px: int) -> void:
	for i in 3:
		var t := TextureRect.new()
		t.texture = load("res://assets/ui/glyph_star_empty.svg")
		t.custom_minimum_size = Vector2(px, px)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.pivot_offset = Vector2(px, px) * 0.5
		row.add_child(t)
		star_nodes.append(t)


func _add_score_rows(parent: Control, compact: bool) -> void:
	var score := int(payload.get("score", 0))
	var time := float(payload.get("time", 0.0))
	var accuracy := float(payload.get("accuracy", 1.0))
	parent.add_child(_row("Score", "%d" % score, UITheme.GOLD, compact))
	_paid_label = _row_value("Paid", "%d coins" % _base_coins, UITheme.INK, compact)
	parent.add_child(_paid_label.get_parent())
	if payload.get("contract", false):
		parent.add_child(_row("Daily contract included", "+250", UITheme.TEAL, compact))
	parent.add_child(_row("Time", "%d:%02d" % [int(time) / 60, int(time) % 60], UITheme.INK, compact))
	parent.add_child(_row("Technique", "%d%%" % int(round(accuracy * 100.0)),
		UITheme.TEAL if accuracy > 0.75 else UITheme.INK, compact))


func _add_footer_rows(parent: Control, compact: bool) -> void:
	var score := int(payload.get("score", 0))
	var best := int(payload.get("best_score", 0))
	if score >= best and score > 0:
		var best_l := UITheme.label("New personal best", 14 if compact else 17, UITheme.TEAL)
		best_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		parent.add_child(best_l)
	_reward_note = UITheme.label("", 14 if compact else 16, UITheme.TEAL, true)
	_reward_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_note.visible = false
	parent.add_child(_reward_note)


func _reward_offer_available() -> bool:
	return Monetization.can_offer()


func _make_reward_button(compact: bool) -> Button:
	var font_size := 14 if compact else 23
	var b := UITheme.primary_button("Watch ad  +%d coins" % Monetization.REWARD_COINS, "res://assets/ui/glyph_play.svg", font_size)
	b.custom_minimum_size.y = 50 if compact else 70
	b.pressed.connect(func(): _on_reward_pressed(b))
	return b


func _on_reward_pressed(b: Button) -> void:
	if not Monetization.is_available():
		return
	AudioFX.play("ui_click")
	b.disabled = true
	var old_text := b.text
	b.text = "Loading ad…"
	Monetization.show_rewarded(func(ok: bool):
		if ok:
			AudioFX.play("reward")
			Haptics.success()
			b.text = "Reward added  ·  +%d" % Monetization.REWARD_COINS
			if _paid_label != null and is_instance_valid(_paid_label):
				_paid_label.text = "%d coins" % (_base_coins + Monetization.REWARD_COINS)
			if _reward_note != null and is_instance_valid(_reward_note):
				_reward_note.text = "Ad bonus added: +%d coins" % Monetization.REWARD_COINS
				_reward_note.visible = true
			if app != null and app.has_method("toast"):
				app.toast("Ad reward: +%d coins" % Monetization.REWARD_COINS, "res://assets/ui/ic_coin.svg")
		else:
			AudioFX.play("ui_error")
			b.disabled = false
			b.text = old_text
			if app != null and app.has_method("toast"):
				app.toast("No ad available right now. Try again later.", "res://assets/ui/ic_close.svg"))


func _add_primary_buttons(parent: Control, compact: bool, idx: int, has_next: bool) -> void:
	# The rewarded offer and the normal continue button share size, font and colour.
	if _reward_offer_available():
		Monetization.mark_offered()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		parent.add_child(row)
		var primary: Button
		if has_next:
			primary = UITheme.primary_button("Next job", "res://assets/ui/glyph_play.svg", 22)
			primary.pressed.connect(func():
				AudioFX.play("ui_click")
				app.start_level(idx + 1))
		else:
			primary = UITheme.primary_button("Back to the bay", "res://assets/ui/glyph_home.svg", 22)
			primary.pressed.connect(func():
				AudioFX.play("ui_click")
				app.go_menu())
		primary.custom_minimum_size.y = 50 if compact else 70
		primary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if compact:
			row.add_child(primary)
			var ad_btn := _make_reward_button(true)
			ad_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(ad_btn)
			_reward_btn = ad_btn
		else:
			parent.add_child(primary)
			var ad_btn := _make_reward_button(false)
			parent.add_child(ad_btn)
			_reward_btn = ad_btn
	else:
		if has_next:
			var next := UITheme.primary_button("Next job", "res://assets/ui/glyph_play.svg", 22 if compact else 28)
			next.custom_minimum_size.y = 50 if compact else 88
			next.pressed.connect(func():
				AudioFX.play("ui_click")
				app.start_level(idx + 1))
			parent.add_child(next)
		else:
			var home := UITheme.primary_button("Back to the bay", "res://assets/ui/glyph_home.svg", 22 if compact else 28)
			home.custom_minimum_size.y = 50 if compact else 88
			home.pressed.connect(func():
				AudioFX.play("ui_click")
				app.go_menu())
			parent.add_child(home)


func _add_secondary_buttons(parent: Control, compact: bool, idx: int, has_next: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var replay := UITheme.button("Replay", "res://assets/ui/glyph_back.svg", 16 if compact else 20)
	replay.custom_minimum_size.y = 40 if compact else 68
	replay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay.pressed.connect(func():
		AudioFX.play("ui_click")
		app.start_level(idx))
	row.add_child(replay)
	var garage := UITheme.button("Garage", "res://assets/ui/glyph_garage.svg", 16 if compact else 20)
	garage.custom_minimum_size.y = 40 if compact else 68
	garage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage.pressed.connect(func():
		AudioFX.play("ui_click")
		app.go_garage())
	row.add_child(garage)
	parent.add_child(row)
	if compact:
		# Keep the compact layout compact: no unused variable warning for has_next.
		if not has_next:
			garage.icon = load("res://assets/ui/glyph_home.svg")


func _build_tall(card: PanelContainer, star_nodes: Array[TextureRect], idx: int, has_next: bool) -> void:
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
	_add_preview(v, false)
	if bool(payload.get("first_clear", false)):
		var badge := UITheme.label("First restoration complete", 18, UITheme.TEAL)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(badge)
	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 14)
	v.add_child(stars_row)
	_star_nodes_to(stars_row, star_nodes, 92)
	v.add_child(UITheme.separator(1, Color(1, 1, 1, 0.14)))
	_add_score_rows(v, false)
	_add_footer_rows(v, false)
	v.add_child(UITheme.spacer(4))
	_add_primary_buttons(v, false, idx, has_next)
	_add_secondary_buttons(v, false, idx, has_next)


func _build_compact(card: PanelContainer, star_nodes: Array[TextureRect], idx: int, has_next: bool) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	card.add_child(h)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 248
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 5)
	h.add_child(left)
	var done := UITheme.label("JOB COMPLETE", 15, UITheme.GOLD, true)
	done.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(done)
	var name_l := UITheme.label(String(payload.get("vehicle", "Vehicle")), 23, UITheme.INK, true)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(name_l)
	_add_preview(left, true)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 4)
	h.add_child(right)
	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 8)
	right.add_child(stars_row)
	_star_nodes_to(stars_row, star_nodes, 54)
	if bool(payload.get("first_clear", false)):
		var badge := UITheme.label("First restoration complete", 13, UITheme.TEAL)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		right.add_child(badge)
	right.add_child(UITheme.separator(1, Color(1, 1, 1, 0.14)))
	_add_score_rows(right, true)
	_add_footer_rows(right, true)
	_add_primary_buttons(right, true, idx, has_next)
	_add_secondary_buttons(right, true, idx, has_next)


func _row(title: String, value: String, color: Color, compact: bool = false) -> Control:
	return _row_value(title, value, color, compact).get_parent()


func _row_value(title: String, value: String, color: Color, compact: bool = false) -> Label:
	var h := HBoxContainer.new()
	var l := UITheme.label(title, 15 if compact else 20, UITheme.MUTED)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var val := UITheme.label(value, 16 if compact else 22, color, true)
	h.add_child(val)
	return val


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
