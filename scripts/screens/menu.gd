extends Control
## Main menu: shows the next job, the player's money and the way into the garage.

var app: Node


func build(main_app: Node) -> void:
	app = main_app
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.texture = load("res://assets/studio/showroom.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)

	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.07, 0.09, 0.42)
	tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tint.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(tint)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 26)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	margin.add_child(col)

	# --- header ----------------------------------------------------------
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var logo_box := HBoxContainer.new()
	logo_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	logo_box.add_theme_constant_override("separation", 8)
	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/ui/logo_emblem.svg")
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.custom_minimum_size = Vector2(58, 58)
	logo_box.add_child(emblem)
	var wordmark := VBoxContainer.new()
	wordmark.add_theme_constant_override("separation", -10)
	wordmark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var l1 := UITheme.label("RESTORE", 27, UITheme.INK, true)
	var l2 := UITheme.label("BAY", 21, UITheme.GOLD, true)
	wordmark.add_child(l1)
	wordmark.add_child(l2)
	logo_box.add_child(wordmark)
	head.add_child(logo_box)
	var settings_btn := UITheme.icon_button("res://assets/ui/ic_settings.svg", 60)
	settings_btn.pressed.connect(func():
		AudioFX.play("ui_click")
		Modals.show_settings(app, self))
	head.add_child(settings_btn)
	var coins := UITheme.card(UITheme.PANEL, 24)
	coins.add_child(UITheme.coin_chip(SaveManager.coins()))
	head.add_child(coins)
	col.add_child(head)

	col.add_child(UITheme.spacer(4))

	# --- hero card --------------------------------------------------------
	var lvl_index := SaveManager.next_level_to_play()
	var level: Dictionary = GameData.LEVELS[lvl_index]
	var vehicle: Dictionary = GameData.VEHICLES[level["vehicle"]]
	var rec: Dictionary = SaveManager.level_record(level["id"])

	var hero := PanelContainer.new()
	hero.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	hero.size_flags_vertical = SIZE_EXPAND_FILL
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 6)
	hero.add_child(hv)

	var tagrow := HBoxContainer.new()
	tagrow.add_theme_constant_override("separation", 10)
	var tag := UITheme.label("NEXT JOB", 17, UITheme.GOLD, true)
	tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tagrow.add_child(tag)
	tagrow.add_child(UITheme.label("Job %d of %d" % [lvl_index + 1, GameData.LEVELS.size()],
		17, UITheme.MUTED))
	hv.add_child(tagrow)

	var art := TextureRect.new()
	art.texture = load(vehicle["exterior"])
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(0, 320)
	art.size_flags_vertical = SIZE_EXPAND_FILL
	hv.add_child(art)
	var contact := TextureRect.new()
	contact.texture = load("res://assets/tex/shadow.png")
	contact.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	contact.mouse_filter = MOUSE_FILTER_IGNORE
	contact.show_behind_parent = true
	art.add_child(contact)
	art.resized.connect(func():
		var width := minf(art.size.x, art.size.y * 1.5)
		contact.size = Vector2(width, width * 0.32)
		contact.position = (art.size - contact.size) * 0.5 + Vector2(0, width * 0.19))

	hv.add_child(UITheme.label(vehicle["name"], 34, UITheme.INK, true))
	var sub := UITheme.label(vehicle["model"] + "  ·  " + level["name"], 18, UITheme.MUTED)
	hv.add_child(sub)
	var contract := "Daily contract complete" if not SaveManager.contract_available() else "Daily  /  Score %d+ for 250 extra coins" % SaveManager.contract_goal()
	var strip := UITheme.card(Color("#101924ee"), 12)
	strip.add_child(UITheme.label(contract, 19, UITheme.TEAL, true))
	hv.add_child(strip)

	var start := UITheme.primary_button("Start shift", "res://assets/ui/glyph_play.svg")
	start.pressed.connect(func():
		AudioFX.play("ui_click")
		Haptics.tap()
		app.start_level(lvl_index))
	hv.add_child(start)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var garage := UITheme.button("Garage", "res://assets/ui/glyph_garage.svg", 22)
	garage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage.pressed.connect(func():
		AudioFX.play("ui_click")
		app.go_garage())
	row.add_child(garage)
	var tools := UITheme.button("Tools", "res://assets/ui/glyph_shop.svg", 22)
	tools.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools.pressed.connect(func():
		AudioFX.play("ui_click")
		Modals.show_shop(app, self, func(): app.go_menu()))
	row.add_child(tools)
	hv.add_child(row)
	col.add_child(hero)

	col.add_child(UITheme.spacer(4))

	# --- quick actions ----------------------------------------------------
	var quick := HBoxContainer.new()
	quick.add_theme_constant_override("separation", 10)
	col.add_child(quick)
	quick.add_child(_quick("Trophies", "res://assets/ui/ic_trophy.svg", func():
		AudioFX.play("ui_click")
		Modals.show_achievements(app, self)))
	quick.add_child(_quick("Stats", "res://assets/ui/ic_chart.svg", func():
		AudioFX.play("ui_click")
		Modals.show_stats(app, self)))
	var daily := _quick("Daily", "res://assets/ui/ic_calendar.svg", func():
		AudioFX.play("ui_click")
		Modals.show_daily(app, self, func(): app.go_menu()))
	if SaveManager.daily_available():
		var claim_tag := UITheme.label("READY", 13, UITheme.GOLD, true)
		claim_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		(daily as PanelContainer).get_child(0).add_child(claim_tag)
	quick.add_child(daily)



	# --- footer -----------------------------------------------------------
	var foot := UITheme.card(Color(0.05, 0.12, 0.15, 0.8), 24)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 8)
	foot.add_child(fv)
	var frow := HBoxContainer.new()
	var restored := SaveManager.restored_count()
	var flabel := UITheme.label("Collection  %d / %d" % [restored, GameData.LEVELS.size()],
		18, UITheme.INK, true)
	flabel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frow.add_child(flabel)
	var star_icon := TextureRect.new()
	star_icon.texture = load("res://assets/ui/glyph_star.svg")
	star_icon.custom_minimum_size = Vector2(30, 30)
	star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frow.add_child(star_icon)
	frow.add_child(UITheme.label(str(SaveManager.total_stars()), 20, UITheme.GOLD, true))
	fv.add_child(frow)
	var bar := UITheme.progress_bar(UITheme.GOLD, 14)
	bar.max_value = GameData.LEVELS.size()
	bar.value = restored
	fv.add_child(bar)
	col.add_child(foot)


func _star_row(stars: int) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	for i in 3:
		var t := TextureRect.new()
		t.texture = load("res://assets/ui/glyph_star.svg" if i < stars else "res://assets/ui/glyph_star_empty.svg")
		t.custom_minimum_size = Vector2(40, 40)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(t)
	return h


func _quick(caption: String, icon: String, action: Callable) -> Control:
	var card := UITheme.card(UITheme.PANEL, 24)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	var b := UITheme.icon_button(icon, 66)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(action)
	v.add_child(b)
	var l := UITheme.label(caption, 16, UITheme.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	card.add_child(v)
	return card
