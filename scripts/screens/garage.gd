extends Control
## The garage: the vehicle collection, star records and the way back into a job.

var app: Node


func build(main_app: Node) -> void:
	app = main_app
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
	tint.color = Color(0.02, 0.07, 0.09, 0.66)
	tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tint.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(tint)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 12 if compact else 22)
	margin.add_theme_constant_override("margin_top", 8 if compact else 18)
	margin.add_theme_constant_override("margin_bottom", 8 if compact else 18)
	add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6 if compact else 10)
	margin.add_child(col)

	if compact:
		var top := HBoxContainer.new()
		var back := UITheme.icon_button("res://assets/ui/ic_back.svg", 46)
		back.pressed.connect(func():
			AudioFX.play("ui_back")
			app.go_menu())
		top.add_child(back)
		var title := UITheme.label("The Bay", 24, UITheme.INK, true)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		top.add_child(title)
		top.add_child(UITheme.mute_button(42))
		top.add_child(UITheme.coin_pill(SaveManager.coins(), true))
		col.add_child(top)
	else:
		col.add_child(UITheme.top_bar("The Bay", SaveManager.coins(), func():
			AudioFX.play("ui_back")
			app.go_menu()))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)

	if compact:
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.add_child(row)
		for i in GameData.LEVELS.size():
			var card := _vehicle_card(i, true)
			card.custom_minimum_size.x = 300
			card.size_flags_vertical = Control.SIZE_FILL
			row.add_child(card)
		row.add_child(UITheme.spacer(12))
	else:
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 14)
		scroll.add_child(list)
		for i in GameData.LEVELS.size():
			list.add_child(_vehicle_card(i, false))
		list.add_child(UITheme.spacer(12))


func _vehicle_card(index: int, compact := false) -> Control:
	var level: Dictionary = GameData.LEVELS[index]
	var vehicle: Dictionary = GameData.VEHICLES[level["vehicle"]]
	var rec: Dictionary = SaveManager.level_record(level["id"])
	var unlocked := SaveManager.is_level_unlocked(index)
	var stars := int(rec.get("stars", 0))

	var card := UITheme.card(Color(0.06, 0.15, 0.19, 0.94), 24)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	if compact:
		var vcard := VBoxContainer.new()
		vcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vcard.add_theme_constant_override("separation", 3)
		card.add_child(vcard)
		var art := TextureRect.new()
		art.texture = load(vehicle["exterior"])
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(0, 122)
		art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		art.modulate = Color(1, 1, 1, 1) if unlocked else Color(0.45, 0.5, 0.55, 1)
		vcard.add_child(art)
		vcard.add_child(UITheme.label(vehicle["name"], 20, UITheme.INK, true))
		vcard.add_child(UITheme.label("%s  ·  Job %d" % [level["name"], index + 1], 13, UITheme.MUTED))
		var stars_row := HBoxContainer.new()
		for s in 3:
			var t := TextureRect.new()
			t.texture = load("res://assets/ui/glyph_star.svg" if s < stars else "res://assets/ui/glyph_star_empty.svg")
			t.custom_minimum_size = Vector2(24, 24)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			stars_row.add_child(t)
		vcard.add_child(stars_row)
		if unlocked:
			var best := int(rec.get("best_score", 0))
			var bt := float(rec.get("best_time", 0.0))
			var info := "Best score %d" % best if best > 0 else "Not restored yet"
			if bt > 0.0:
				info += "  ·  %d:%02d" % [int(bt) / 60, int(bt) % 60]
			vcard.add_child(UITheme.label(info, 13, UITheme.MUTED))
			_add_card_buttons(vcard, index, vehicle, stars, compact)
		else:
			vcard.add_child(UITheme.label("Finish job %d first" % index, 14, UITheme.MUTED))
		return card

	card.add_child(h)
	var art := TextureRect.new()
	art.texture = load(vehicle["exterior"])
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(150, 170)
	art.modulate = Color(1, 1, 1, 1) if unlocked else Color(0.45, 0.5, 0.55, 1)
	h.add_child(art)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	h.add_child(v)

	v.add_child(UITheme.label(vehicle["name"], 24, UITheme.INK, true))
	v.add_child(UITheme.label("%s  ·  Job %d" % [level["name"], index + 1], 16, UITheme.MUTED))

	var stars_row := HBoxContainer.new()
	for s in 3:
		var t := TextureRect.new()
		t.texture = load("res://assets/ui/glyph_star.svg" if s < stars else "res://assets/ui/glyph_star_empty.svg")
		t.custom_minimum_size = Vector2(30, 30)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		stars_row.add_child(t)
	v.add_child(stars_row)

	if unlocked:
		var best := int(rec.get("best_score", 0))
		var bt := float(rec.get("best_time", 0.0))
		var info := "Best score %d" % best if best > 0 else "Not restored yet"
		if bt > 0.0:
			info += "  ·  %d:%02d" % [int(bt) / 60, int(bt) % 60]
		v.add_child(UITheme.label(info, 15, UITheme.MUTED))
		_add_card_buttons(v, index, vehicle, stars, false)
	else:
		var locked := HBoxContainer.new()
		var lock := TextureRect.new()
		lock.texture = load("res://assets/ui/glyph_lock.svg")
		lock.custom_minimum_size = Vector2(34, 34)
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		locked.add_child(lock)
		locked.add_child(UITheme.label("Finish job %d first" % index, 16, UITheme.MUTED))
		v.add_child(locked)
	return card


func _add_card_buttons(v: VBoxContainer, index: int, vehicle: Dictionary, stars: int, compact: bool) -> void:
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	v.add_child(buttons)
	var go := UITheme.button("Work on it" if stars == 0 else "Detail again",
		"res://assets/ui/glyph_arrow_right.svg", 15 if compact else 18)
	go.custom_minimum_size = Vector2(0, 42 if compact else 56)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.pressed.connect(func():
		AudioFX.play("ui_click")
		app.start_level(index))
	buttons.add_child(go)
	if stars > 0:
		var inspect := UITheme.button("Inspect", "", 15 if compact else 18)
		inspect.custom_minimum_size = Vector2(0, 42 if compact else 56)
		inspect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inspect.pressed.connect(func(): _inspect(vehicle))
		buttons.add_child(inspect)


func _inspect(vehicle: Dictionary) -> void:
	var overlay := Modals._overlay(self)
	var frame := Modals._frame(overlay, vehicle["name"], overlay.queue_free)
	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size.y = 200 if UITheme.is_compact() else 510
	frame.add_child(image)
	var car: Texture2D = load(vehicle["exterior"])
	image.texture = car
	var closeup := AtlasTexture.new()
	closeup.atlas = car
	closeup.region = Rect2(50, 136, 410, 306)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	frame.add_child(row)
	for view in ["Body", "Front detail", "Interior"]:
		var button := UITheme.button(view, "", 18)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 48
		button.pressed.connect(func():
			if view == "Interior":
				image.texture = load(vehicle["interior"])
			else:
				image.texture = car if view == "Body" else closeup)
		row.add_child(button)
