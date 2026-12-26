class_name Modals
extends RefCounted
## Overlay dialogs: tools, trophies, statistics, daily bonus and settings.


static func _overlay(parent: Control) -> Control:
	var o := Control.new()
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.04, 0.06, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	o.add_child(dim)
	parent.add_child(o)
	return o


static func _frame(o: Control, title: String, close: Callable) -> VBoxContainer:
	var compact := UITheme.is_compact()
	var view := UITheme.view_size()
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.add_child(centre)
	var card := UITheme.panel(14 if compact else 24)
	card.custom_minimum_size = Vector2(minf(640.0, view.x - 28.0), 0)
	centre.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6 if compact else 10)
	card.add_child(v)
	var head := HBoxContainer.new()
	var t := UITheme.label(title, 22 if compact else 28, UITheme.INK, true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var x := UITheme.icon_button("res://assets/ui/glyph_close.svg", 42 if compact else 54)
	x.pressed.connect(func():
		AudioFX.play("ui_back")
		close.call())
	head.add_child(x)
	v.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var max_h := view.y - (150.0 if compact else 220.0)
	scroll.custom_minimum_size = Vector2(0, clampf(max_h, 130.0, 620.0))
	v.add_child(scroll)
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 6 if compact else 10)
	scroll.add_child(inner)
	card.set_meta("frame", inner)
	FX.pop(card)
	return inner


# ------------------------------------------------------------------ tools
static func show_shop(app: Node, parent: Control, on_close: Callable = Callable()) -> void:
	AudioFX.play("whoosh")
	var o := _overlay(parent)
	var v := _frame(o, "Tool upgrades", func(): o.queue_free(); if on_close.is_valid(): on_close.call())
	var coins_label := UITheme.label("", 20, UITheme.GOLD, true)
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(coins_label)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	v.add_child(list)
	var rebuild := _refresh_shop.bind(list, coins_label)
	rebuild.call()
	var done := UITheme.primary_button("Back", "", 22)
	done.custom_minimum_size.y = 54
	done.pressed.connect(func():
		AudioFX.play("ui_back")
		o.queue_free()
		if on_close.is_valid():
			on_close.call())
	v.add_child(done)


static func _shop_row(tool_id: String, item: Dictionary, rebuild: Callable) -> Control:
	var def: Dictionary = GameData.tool(tool_id)
	var lvl := SaveManager.tool_level(tool_id)
	var max_lvl := GameData.UPGRADES.size()
	var card := UITheme.card(UITheme.PANEL, 22)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	card.add_child(h)

	var icon := TextureRect.new()
	icon.texture = load(def["icon"])
	icon.custom_minimum_size = Vector2(84, 84)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(icon)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	h.add_child(v)
	v.add_child(UITheme.label(String(item["name"]), 22, UITheme.INK, true))
	var description := UITheme.label(String(item["desc"]), 15, UITheme.MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(description)
	var pips := HBoxContainer.new()
	for i in max_lvl:
		var pip := PanelContainer.new()
		pip.custom_minimum_size = Vector2(46, 10)
		var sb := UITheme.style(UITheme.TEAL if i < lvl else Color(0.1, 0.2, 0.24), 5,
			Color(1, 1, 1, 0.1), 1, false)
		sb.content_margin_left = 0
		sb.content_margin_right = 0
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
		pip.add_theme_stylebox_override("panel", sb)
		pips.add_child(pip)
	v.add_child(pips)

	if lvl >= max_lvl:
		var lbl := UITheme.label("MAX", 20, UITheme.GOLD, true)
		h.add_child(lbl)
	else:
		var cost := GameData.upgrade_cost(tool_id, lvl)
		var b := UITheme.button("%d" % cost, "res://assets/ui/glyph_coin.svg", 18)
		b.custom_minimum_size = Vector2(120, 56)
		b.disabled = SaveManager.coins() < cost
		b.pressed.connect(func():
			AudioFX.play("ui_click")
			if SaveManager.upgrade_tool(tool_id):
				AudioFX.play("unlock")
				Haptics.success()
				rebuild.call()
			else:
				AudioFX.play("ui_error"))
		h.add_child(b)
	return card


# ------------------------------------------------------------------ trophies
static func show_achievements(app: Node, parent: Control) -> void:
	var o := _overlay(parent)
	var v := _frame(o, "Trophies", func(): o.queue_free())
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	v.add_child(list)
	var unlocked := 0
	for a in GameData.ACHIEVEMENTS:
		var has := SaveManager.has_achievement(String(a["id"]))
		if has:
			unlocked += 1
		var card := UITheme.card(UITheme.PANEL if has else Color(0.09, 0.14, 0.17), 20)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		card.add_child(h)
		var icon := TextureRect.new()
		icon.texture = load("res://assets/ui/%s.svg" % a["icon"])
		icon.custom_minimum_size = Vector2(64, 64)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.modulate = Color(1, 1, 1, 1) if has else Color(0.4, 0.45, 0.5, 1)
		h.add_child(icon)
		var vt := VBoxContainer.new()
		vt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vt.add_theme_constant_override("separation", 0)
		h.add_child(vt)
		vt.add_child(UITheme.label(String(a["name"]), 20, UITheme.INK if has else UITheme.MUTED, true))
		var d := UITheme.label(String(a["desc"]), 15, UITheme.MUTED)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vt.add_child(d)
		list.add_child(card)
	v.add_child(UITheme.label("%d of %d unlocked" % [unlocked, GameData.ACHIEVEMENTS.size()],
		18, UITheme.MUTED))
	var done := UITheme.primary_button("Back", "")
	done.pressed.connect(func():
		AudioFX.play("ui_back")
		o.queue_free())
	v.add_child(done)


# ------------------------------------------------------------------ stats
static func show_stats(app: Node, parent: Control) -> void:
	var o := _overlay(parent)
	var v := _frame(o, "Statistics", func(): o.queue_free())
	var st: Dictionary = SaveManager.data["stats"]
	var rows := [
		["Vehicles restored", str(st["restored"])],
		["Stars earned", "%d / %d" % [SaveManager.total_stars(), GameData.LEVELS.size() * 3]],
		["Rubbish collected", str(st["trash"])],
		["Coins earned", str(st["coins_earned"])],
		["Cleaning strokes", str(st["strokes"])],
		["Wasted effort", str(st["wasted"])],
		["Best score", str(SaveManager.best_overall_score())],
		["Time in the bay", "%d min" % int(float(st["play_seconds"]) / 60.0)],
		["Jobs done", str(st["sessions"])],
	]
	for r in rows:
		var h := HBoxContainer.new()
		var l := UITheme.label(String(r[0]), 19, UITheme.MUTED)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UITheme.label(String(r[1]), 21, UITheme.INK, true))
		v.add_child(h)
	var done := UITheme.primary_button("Back", "")
	done.pressed.connect(func():
		AudioFX.play("ui_back")
		o.queue_free())
	v.add_child(done)


# ------------------------------------------------------------------ daily
static func show_daily(app: Node, parent: Control, on_close: Callable = Callable()) -> void:
	var o := _overlay(parent)
	var v := _frame(o, "Daily bonus", func(): o.queue_free(); if on_close.is_valid(): on_close.call())
	var icon := TextureRect.new()
	icon.texture = load("res://assets/ui/ic_calendar.svg")
	icon.custom_minimum_size = Vector2(140, 140)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(icon)
	var amount := GameData.DAILY_COINS + mini(SaveManager.daily_streak() + 1, 7) * 20
	var body := UITheme.label("Come back every day for a bigger bonus.", 18, UITheme.MUTED)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(body)
	var streak := UITheme.label("Streak: %d day(s)" % SaveManager.daily_streak(), 20, UITheme.TEAL, true)
	streak.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(streak)
	var claimed := UITheme.label("Claimed today. See you tomorrow!", 18, UITheme.MUTED)
	claimed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	claimed.visible = false
	v.add_child(claimed)
	var claim := UITheme.primary_button("Claim %d coins" % amount, "res://assets/ui/glyph_coin.svg")
	if not SaveManager.daily_available():
		claim.disabled = true
		claimed.visible = true
	claim.pressed.connect(func():
		var got := SaveManager.claim_daily()
		if got > 0:
			AudioFX.play("reward")
			Haptics.success()
			FX.sparkle(parent, Vector2(parent.size.x * 0.5, parent.size.y * 0.4))
			claim.disabled = true
			claimed.visible = true
			streak.text = "Streak: %d day(s)" % SaveManager.daily_streak()
			o.queue_free()
			if on_close.is_valid():
				on_close.call()
		else:
			AudioFX.play("ui_error"))
	v.add_child(claim)


# ------------------------------------------------------------------ settings
static func show_settings(app: Node, parent: Control) -> void:
	var o := _overlay(parent)
	var v := _frame(o, "Settings", func(): o.queue_free())
	var s: Dictionary = SaveManager.settings()

	v.add_child(UITheme.label("Music", 19, UITheme.MUTED))
	var music := HSlider.new()
	music.min_value = 0
	music.max_value = 1
	music.step = 0.05
	music.value = float(s.get("music", 0.7))
	music.custom_minimum_size = Vector2(0, 40)
	music.value_changed.connect(func(val):
		SaveManager.set_setting("music", val)
		AudioFX.apply_settings())
	v.add_child(music)

	v.add_child(UITheme.label("Sound effects", 19, UITheme.MUTED))
	var sfx := HSlider.new()
	sfx.min_value = 0
	sfx.max_value = 1
	sfx.step = 0.05
	sfx.value = float(s.get("sfx", 0.9))
	sfx.custom_minimum_size = Vector2(0, 40)
	sfx.value_changed.connect(func(val):
		SaveManager.set_setting("sfx", val)
		AudioFX.apply_settings()
		AudioFX.play("ui_click"))
	v.add_child(sfx)

	var haptics := CheckButton.new()
	haptics.text = "Vibration"
	haptics.button_pressed = bool(s.get("haptics", true))
	haptics.add_theme_font_size_override("font_size", 20)
	haptics.toggled.connect(func(on):
		SaveManager.set_setting("haptics", on)
		if on:
			Haptics.tap())
	v.add_child(haptics)

	v.add_child(UITheme.separator(1, Color(1, 1, 1, 0.12)))
	var about := UITheme.label(
		"Restore Bay %s\nOriginal code, artwork and audio made for this game.\n" % GameData.VERSION +
		"Music and sounds are synthesised. Vehicle imagery created with Gemini.", 15, UITheme.MUTED)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(about)

	var reset := UITheme.button("Reset progress", "res://assets/ui/ic_close.svg", 18)
	reset.add_theme_stylebox_override("normal", UITheme.style(Color(0.28, 0.12, 0.1, 0.9), 26,
		Color(0.6, 0.2, 0.15), 2))
	reset.pressed.connect(func():
		SaveManager.reset_progress()
		AudioFX.play("ui_error")
		o.queue_free()
		app.go_menu())
	v.add_child(reset)

	var done := UITheme.primary_button("Done", "")
	done.pressed.connect(func():
		AudioFX.play("ui_back")
		o.queue_free())
	v.add_child(done)



static func _refresh_shop(list: VBoxContainer, coins_label: Label) -> void:
	for child in list.get_children():
		child.queue_free()
	coins_label.text = "You have %d coins" % SaveManager.coins()
	var refresh := _refresh_shop.bind(list, coins_label)
	var tier := int(SaveManager.data["bay_level"])
	var upgrade := UITheme.button("Bay %d  ·  +%d%% fees  /  %d coins" % [tier + 2, (tier + 1) * 10, 500 * (tier + 1)], "", 19)
	if tier >= 3:
		upgrade.text = "Master bay  ·  +30% fees"
	upgrade.disabled = tier >= 3 or SaveManager.coins() < 500 * (tier + 1)
	upgrade.pressed.connect(func():
		if SaveManager.upgrade_bay():
			AudioFX.play("unlock")
			refresh.call())
	list.add_child(upgrade)
	for item in GameData.SHOP_ITEMS:
		list.add_child(_shop_row(String(item["id"]), item, refresh))
