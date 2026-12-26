extends Control
## Main menu: shows the next job, the player's money and the way into the garage.
## Portrait uses a tall hero; landscape, square and short windows use a compact
## two-column layout that fits without scrolling.

var app: Node


func build(main_app: Node) -> void:
	app = main_app
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var compact := UITheme.is_compact()

	var bg := TextureRect.new()
	bg.texture = load("res://assets/studio/showroom.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)

	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.07, 0.09, 0.48)
	tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tint.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(tint)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var side := 14 if compact else 26
	margin.add_theme_constant_override("margin_left", side)
	margin.add_theme_constant_override("margin_right", side)
	margin.add_theme_constant_override("margin_top", 10 if compact else 26)
	margin.add_theme_constant_override("margin_bottom", 10 if compact else 22)
	add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6 if compact else 14)
	margin.add_child(col)

	# --- header ----------------------------------------------------------
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 2 if compact else 8)
	var logo_box := HBoxContainer.new()
	logo_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	logo_box.add_theme_constant_override("separation", 8)
	var emblem := TextureRect.new()
	emblem.texture = load(_emblem_path())
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.custom_minimum_size = Vector2(38, 38) if compact else Vector2(58, 58)
	logo_box.add_child(emblem)
	var wordmark := VBoxContainer.new()
	wordmark.add_theme_constant_override("separation", -10 if not compact else -8)
	wordmark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wordmark.add_child(UITheme.label("RESTORE", 21 if compact else 27, UITheme.INK, true))
	wordmark.add_child(UITheme.label("BAY", 17 if compact else 21, UITheme.GOLD, true))
	logo_box.add_child(wordmark)
	head.add_child(logo_box)
	head.add_child(UITheme.mute_button(42 if compact else 56))
	var settings_btn := UITheme.icon_button("res://assets/ui/ic_settings.svg", 42 if compact else 60)
	settings_btn.pressed.connect(func():
		AudioFX.play("ui_click")
		Modals.show_settings(app, self))
	head.add_child(settings_btn)
	head.add_child(UITheme.coin_pill(SaveManager.coins(), compact))
	col.add_child(head)

	var lvl_index := SaveManager.next_level_to_play()
	var level: Dictionary = GameData.LEVELS[lvl_index]
	var vehicle: Dictionary = GameData.VEHICLES[level["vehicle"]]
	var rec: Dictionary = SaveManager.level_record(level["id"])
	if compact:
		_build_compact(col, lvl_index, level, vehicle)
	else:
		_build_tall(col, lvl_index, level, vehicle, rec)


func _emblem_path() -> String:
	if ResourceLoader.exists("res://assets/brand/emblem.png"):
		return "res://assets/brand/emblem.png"
	return "res://assets/ui/logo_emblem.png"


func _daily_text() -> String:
	if not SaveManager.contract_available():
		return "Daily contract complete  ·  come back tomorrow"
	return "Daily contract  ·  score %d+ for +250 coins" % SaveManager.contract_goal()


func _start_shift(lvl_index: int) -> void:
	AudioFX.play("ui_click")
	Haptics.tap()
	HostBridge.request_start_ad()
	app.start_level(lvl_index)


func _add_car(parent: Control, vehicle: Dictionary) -> void:
	var art := TextureRect.new()
	art.texture = load(vehicle["exterior"])
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.custom_minimum_size = Vector2(0, 100)
	parent.add_child(art)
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


func _build_tall(col: VBoxContainer, lvl_index: int, level: Dictionary, vehicle: Dictionary, rec: Dictionary) -> void:
	col.add_child(UITheme.spacer(4))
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
	art.custom_minimum_size = Vector2(0, 260)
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
	hv.add_child(UITheme.label(vehicle["model"] + "  ·  " + level["name"], 18, UITheme.MUTED))
	var strip := UITheme.card(Color("#101924ee"), 12)
	var daily_l := UITheme.label(_daily_text(), 18, UITheme.TEAL, true)
	daily_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	strip.add_child(daily_l)
	hv.add_child(strip)

	var start := UITheme.primary_button("Start shift", "res://assets/ui/glyph_play.svg")
	start.pressed.connect(func(): _start_shift(lvl_index))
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
		Modals.show_shop(app, self))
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


func _build_compact(col: VBoxContainer, lvl_index: int, level: Dictionary, vehicle: Dictionary) -> void:
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	col.add_child(body)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 2)
	body.add_child(left)
	_add_car(left, vehicle)
	left.add_child(UITheme.label(vehicle["name"], 24, UITheme.INK, true))
	var sub := UITheme.label(vehicle["model"] + "  ·  " + level["name"], 14, UITheme.MUTED)
	sub.clip_text = true
	left.add_child(sub)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(278, 0)
	right.add_theme_constant_override("separation", 5)
	body.add_child(right)
	right.add_child(UITheme.label("NEXT JOB  ·  %d / %d" % [lvl_index + 1, GameData.LEVELS.size()],
		14, UITheme.GOLD, true))
	var daily_l := UITheme.label(_daily_text(), 13, UITheme.TEAL, true)
	daily_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	daily_l.custom_minimum_size.x = 250
	right.add_child(daily_l)

	var start := UITheme.primary_button("Start shift", "res://assets/ui/glyph_play.svg", 22)
	start.custom_minimum_size.y = 56
	start.pressed.connect(func(): _start_shift(lvl_index))
	right.add_child(start)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var garage := UITheme.button("Garage", "res://assets/ui/glyph_garage.svg", 17)
	garage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage.custom_minimum_size.y = 48
	garage.pressed.connect(func():
		AudioFX.play("ui_click")
		app.go_garage())
	row.add_child(garage)
	var tools := UITheme.button("Tools", "res://assets/ui/glyph_shop.svg", 17)
	tools.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools.custom_minimum_size.y = 48
	tools.pressed.connect(func():
		AudioFX.play("ui_click")
		Modals.show_shop(app, self))
	row.add_child(tools)
	right.add_child(row)

	var quick := HBoxContainer.new()
	quick.add_theme_constant_override("separation", 6)
	quick.add_child(_compact_action("Trophies", "res://assets/ui/ic_trophy.svg", func():
		AudioFX.play("ui_click")
		Modals.show_achievements(app, self)))
	quick.add_child(_compact_action("Stats", "res://assets/ui/ic_chart.svg", func():
		AudioFX.play("ui_click")
		Modals.show_stats(app, self)))
	quick.add_child(_compact_action("Daily", "res://assets/ui/ic_calendar.svg", func():
		AudioFX.play("ui_click")
		Modals.show_daily(app, self, func(): app.go_menu())))
	right.add_child(quick)

	var foot := UITheme.card(Color(0.05, 0.12, 0.15, 0.82), 16)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 3)
	foot.add_child(fv)
	var frow := HBoxContainer.new()
	var restored := SaveManager.restored_count()
	var flabel := UITheme.label("Collection  %d / %d" % [restored, GameData.LEVELS.size()], 14, UITheme.INK, true)
	flabel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frow.add_child(flabel)
	var star_icon := TextureRect.new()
	star_icon.texture = load("res://assets/ui/glyph_star.svg")
	star_icon.custom_minimum_size = Vector2(22, 22)
	star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frow.add_child(star_icon)
	frow.add_child(UITheme.label(str(SaveManager.total_stars()), 15, UITheme.GOLD, true))
	fv.add_child(frow)
	var bar := UITheme.progress_bar(UITheme.GOLD, 8)
	bar.max_value = GameData.LEVELS.size()
	bar.value = restored
	fv.add_child(bar)
	right.add_child(foot)


func _compact_action(caption: String, icon: String, action: Callable) -> Button:
	var b := UITheme.button(caption, icon, 12)
	b.custom_minimum_size = Vector2(0, 40)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_constant_override("icon_max_width", 18)
	b.add_theme_stylebox_override("normal", UITheme.style(Color("#121d28e6"), 14, Color(1, 1, 1, 0.14), 1, false))
	b.add_theme_stylebox_override("hover", UITheme.style(UITheme.PANEL_LIGHT, 14, UITheme.TEAL, 1, false))
	b.add_theme_stylebox_override("pressed", UITheme.style(UITheme.TEAL_DARK, 14, UITheme.TEAL, 1, false))
	b.pressed.connect(action)
	return b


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
