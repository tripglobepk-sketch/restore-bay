extends Control
## The restoration job itself: eight stages across the interior and exterior of
## the vehicle, with interactive cleaning tools, repairs and a scored finish.

const STAGES := [
	{"id": "trash", "title": "Clear the rubbish", "view": "interior", "tool": "hand",
		"hint": "Drag every piece of rubbish into the bin."},
	{"id": "vacuum", "title": "Vacuum the interior", "view": "interior", "tool": "vacuum",
		"hint": "Sweep the vacuum over the seats and carpet."},
	{"id": "wipe", "title": "Wipe away stains", "view": "interior", "tool": "sponge",
		"hint": "Scrub the sticky marks until they are gone."},
	{"id": "foam", "title": "Cover it in foam", "view": "exterior", "tool": "foam",
		"hint": "Paint foam over the whole body."},
	{"id": "wash", "title": "Pressure wash", "view": "exterior", "tool": "washer",
		"hint": "Blast the mud and foam off the panels."},
	{"id": "scrub", "title": "Kill the rust", "view": "exterior", "tool": "rust",
		"hint": "Work the rust scrubber over the corroded spots."},
	{"id": "repair", "title": "Repair the damage", "view": "exterior", "tool": "wrench",
		"hint": "Tap each damaged part to fix it."},
	{"id": "polish", "title": "Polish to a shine", "view": "exterior", "tool": "polish",
		"hint": "Buff the paint until the whole body glows."},
]

var app: Node
var level_index := 0
var level: Dictionary = {}
var vehicle: Dictionary = {}

var exterior: DirtCanvas
var interior: DirtCanvas
var canvas_holder: Control
var canvas_fit: AspectRatioContainer
var damage_overlay: Control
var garbage_layer: Control
var hotspot_layer: Control
var bin: TextureRect

var stage_index := 0
var stage_active := false
var progress := 0.0
var elapsed := 0.0
var running := false
var trash_items: Array[Control] = []
var trash_left := 0
var _pointer_idle := 0.0
var repaired: Array[String] = []
var pending_repairs: Array[String] = []

var strokes := 0
var wasted := 0.0
var particle_clock := 0.0
var drag_item: Control = null

var title_label: Label
var stage_label: Label
var hint_label: Label
var stage_counter: Label
var time_label: Label
var progress_bar: ProgressBar
var stage_chips: Array[Control] = []
var tool_buttons := {}
var tool_row: BoxContainer
var overlay: Control
var canvas_dim: ColorRect
var center_layer: CenterContainer
var compact := false
var layout_margin: MarginContainer
var layout_root: BoxContainer
var left_col: VBoxContainer
var topbar: HBoxContainer
var stage_row_box: HBoxContainer
var chips_row: HBoxContainer
var progress_box: VBoxContainer
var tools_panel: PanelContainer
var percent_label: Label
var caption_label: Label
var current_tool := "hand"
var intro_open := false
var pause_open := false
var _pause_canvas: DirtCanvas = null
var _pause_old_filter := 0
var _pause_dim: ColorRect = null
var _pause_card: Control = null


func build(main_app: Node, index: int) -> void:
	app = main_app
	level_index = index
	level = GameData.LEVELS[index]
	vehicle = GameData.VEHICLES[level["vehicle"]]
	_build_ui()
	_build_canvases()
	_start_stage(0)
	_show_brief_banner()
	set_process(true)


## Small non-blocking job brief so the player lands directly in gameplay.
func _show_brief_banner() -> void:
	if overlay == null:
		return
	var strip := UITheme.card(Color(0.04, 0.1, 0.14, 0.94), 14)
	strip.mouse_filter = MOUSE_FILTER_IGNORE
	var text := "Job %d/%d · %s\n%s" % [level_index + 1, GameData.LEVELS.size(), level["intro"], STAGES[0]["hint"]]
	var l := UITheme.label(text, 14 if compact else 17, UITheme.INK, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	strip.add_child(l)
	overlay.add_child(strip)
	strip.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	var w := minf(600.0, UITheme.view_size().x - 36.0)
	strip.custom_minimum_size = Vector2(w, 0)
	strip.position = Vector2(UITheme.view_size().x * 0.5 - w * 0.5, 58.0 if compact else 174.0)
	strip.modulate.a = 0.0
	var tw := strip.create_tween()
	tw.tween_property(strip, "modulate:a", 1.0, 0.2)
	tw.tween_interval(3.4)
	tw.tween_property(strip, "modulate:a", 0.0, 0.4)
	tw.tween_callback(strip.queue_free)


func _build_ui() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_PASS
	compact = UITheme.is_compact()

	var bg := TextureRect.new()
	var bg_path := "res://assets/studio/bay.jpg"
	bg.texture = load(bg_path)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	bg.modulate = Color(0.92, 0.95, 0.97)
	add_child(bg)

	var tint := ColorRect.new()
	tint.color = Color(0.015, 0.035, 0.05, 0.58)
	tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tint.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(tint)

	var vign := TextureRect.new()
	vign.texture = load("res://assets/tex/vignette.png")
	vign.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vign.stretch_mode = TextureRect.STRETCH_SCALE
	vign.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vign.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(vign)

	layout_margin = MarginContainer.new()
	layout_margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(layout_margin)

	layout_root = BoxContainer.new()
	layout_root.add_theme_constant_override("separation", 8)
	layout_margin.add_child(layout_root)

	left_col = VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 4)

	# --- top bar ---------------------------------------------------------
	topbar = HBoxContainer.new()
	topbar.add_theme_constant_override("separation", 6)
	var back := UITheme.icon_button("res://assets/ui/ic_back.svg", 54)
	back.pressed.connect(_ask_pause)
	topbar.add_child(back)
	title_label = UITheme.label(level["name"], 21, UITheme.INK, true)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.clip_text = true
	topbar.add_child(title_label)
	time_label = UITheme.label("0:00", 20, UITheme.TEAL, true)
	time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	topbar.add_child(time_label)
	topbar.add_child(UITheme.coin_pill(SaveManager.coins(), compact))
	topbar.add_child(UITheme.mute_button(46 if compact else 50))

	# --- stage title + chips ---------------------------------------------
	stage_row_box = HBoxContainer.new()
	stage_label = UITheme.label(STAGES[0]["title"], 17, UITheme.MUTED)
	stage_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_row_box.add_child(stage_label)
	stage_counter = UITheme.label("1 / %d" % STAGES.size(), 15, UITheme.MUTED)
	stage_row_box.add_child(stage_counter)
	stage_row_box.custom_minimum_size = Vector2(0, 22)

	chips_row = HBoxContainer.new()
	chips_row.alignment = BoxContainer.ALIGNMENT_CENTER
	chips_row.add_theme_constant_override("separation", 6)
	for i in STAGES.size():
		var chip := PanelContainer.new()
		var sb := UITheme.style(Color(0.05, 0.12, 0.15, 0.6), 8, Color(1, 1, 1, 0.12), 1, false)
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
		sb.content_margin_left = 0
		sb.content_margin_right = 0
		chip.add_theme_stylebox_override("panel", sb)
		chip.custom_minimum_size = Vector2(0, 8)
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chips_row.add_child(chip)
		stage_chips.append(chip)

	# --- canvases --------------------------------------------------------
	canvas_holder = Control.new()
	canvas_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_holder.mouse_filter = MOUSE_FILTER_IGNORE

	progress_box = VBoxContainer.new()
	progress_box.add_theme_constant_override("separation", 3)
	progress_bar = UITheme.progress_bar(UITheme.TEAL, 20)
	progress_box.add_child(progress_bar)
	hint_label = UITheme.label(STAGES[0]["hint"], 18, UITheme.MUTED)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	progress_box.add_child(hint_label)

	# --- tools -----------------------------------------------------------
	tools_panel = UITheme.panel(8)
	tool_row = BoxContainer.new()
	tool_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tool_row.add_theme_constant_override("separation", 8)
	tools_panel.add_child(tool_row)

	_arrange_layout(compact)

	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(overlay)

	canvas_dim = ColorRect.new()
	canvas_dim.color = Color(0.02, 0.05, 0.07, 0.62)
	canvas_dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	canvas_dim.mouse_filter = MOUSE_FILTER_IGNORE
	canvas_dim.visible = false
	overlay.add_child(canvas_dim)

	center_layer = CenterContainer.new()
	center_layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center_layer.mouse_filter = MOUSE_FILTER_IGNORE
	overlay.add_child(center_layer)


func _arrange_layout(use_compact: bool) -> void:
	compact = use_compact
	var sections: Array[Control] = [topbar, stage_row_box, chips_row, canvas_holder, progress_box, tools_panel]
	for s in sections:
		if s == null:
			continue
		var parent := s.get_parent()
		if parent != null:
			parent.remove_child(s)
	if compact:
		layout_root.vertical = false
		left_col.add_child(topbar)
		left_col.add_child(stage_row_box)
		left_col.add_child(chips_row)
		left_col.add_child(canvas_holder)
		left_col.add_child(progress_box)
		layout_root.add_child(left_col)
		layout_root.add_child(tools_panel)
		tools_panel.custom_minimum_size = Vector2(174, 0)
		tools_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
		tools_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		layout_margin.add_theme_constant_override("margin_left", 8)
		layout_margin.add_theme_constant_override("margin_right", 8)
		layout_margin.add_theme_constant_override("margin_top", 6)
		layout_margin.add_theme_constant_override("margin_bottom", 6)
		title_label.add_theme_font_size_override("font_size", 19)
		time_label.add_theme_font_size_override("font_size", 18)
		stage_label.add_theme_font_size_override("font_size", 15)
		stage_counter.add_theme_font_size_override("font_size", 13)
		hint_label.add_theme_font_size_override("font_size", 15)
		progress_bar.custom_minimum_size.y = 12
	else:
		if left_col.get_parent() != null:
			left_col.get_parent().remove_child(left_col)
		layout_root.vertical = true
		for s in sections:
			if s != null:
				layout_root.add_child(s)
		tools_panel.custom_minimum_size = Vector2(0, 0)
		tools_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tools_panel.size_flags_vertical = Control.SIZE_SHRINK_END
		layout_margin.add_theme_constant_override("margin_left", 20)
		layout_margin.add_theme_constant_override("margin_right", 20)
		layout_margin.add_theme_constant_override("margin_top", 14)
		layout_margin.add_theme_constant_override("margin_bottom", 16)
		title_label.add_theme_font_size_override("font_size", 23)
		time_label.add_theme_font_size_override("font_size", 22)
		stage_label.add_theme_font_size_override("font_size", 17)
		stage_counter.add_theme_font_size_override("font_size", 15)
		hint_label.add_theme_font_size_override("font_size", 18)
		progress_bar.custom_minimum_size.y = 20
	if tool_row != null:
		tool_row.vertical = compact
		if tool_row.get_child_count() > 0 and current_tool != "" and STAGES.size() > stage_index and stage_index >= 0:
			_build_tool_row(current_tool)


func on_orientation_changed(new_compact: bool) -> void:
	if new_compact == compact:
		return
	_arrange_layout(new_compact)
	if intro_open:
		for c in center_layer.get_children():
			c.queue_free()
		intro_open = false
		_show_intro()
	elif pause_open:
		for c in center_layer.get_children():
			c.queue_free()
		pause_open = false
		_build_pause_card()
	if bin != null and is_instance_valid(bin):
		_place_bin()
	if percent_label != null and is_instance_valid(percent_label):
		percent_label.text = "%d%%" % int(round(progress * 100.0))


func _build_canvases() -> void:
	var ratio := AspectRatioContainer.new()
	ratio.ratio = 1.5
	ratio.stretch_mode = AspectRatioContainer.STRETCH_FIT
	ratio.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	ratio.mouse_filter = MOUSE_FILTER_IGNORE
	canvas_holder.add_child(ratio)
	canvas_fit = ratio

	var inner := Control.new()
	inner.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	inner.mouse_filter = MOUSE_FILTER_IGNORE
	ratio.add_child(inner)

	exterior = DirtCanvas.new()
	exterior.mouse_filter = MOUSE_FILTER_STOP
	exterior.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shadow := TextureRect.new()
	shadow.texture = load("res://assets/tex/shadow.png")
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.mouse_filter = MOUSE_FILTER_IGNORE
	inner.add_child(shadow)
	shadow.anchor_right = 1.0
	shadow.anchor_top = 0.52
	shadow.anchor_bottom = 1.04
	exterior.visibility_changed.connect(func(): shadow.visible = exterior.visible)
	exterior.setup(vehicle["exterior"], "res://assets/tex/dirt_ext.png",
		"res://assets/tex/rust_ext.png", vehicle["exterior"],
		float(level["grime"]), float(level["rust"]))
	inner.add_child(exterior)

	interior = DirtCanvas.new()
	interior.mouse_filter = MOUSE_FILTER_STOP
	interior.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	interior.setup(vehicle["interior"], "res://assets/tex/dirt_int.png",
		"res://assets/tex/rust_ext.png", "",
		minf(1.15, float(level["grime"]) * 1.15), float(level["rust"]) * 0.75,
		Color(0.62, 0.48, 0.34))
	interior.visible = false
	interior.set_rounded(true)
	interior.modulate = Color(1.2, 1.2, 1.16, 1.0)
	inner.add_child(interior)

	damage_overlay = preload("res://scripts/damage_overlay.gd").new()
	damage_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	damage_overlay.mouse_filter = MOUSE_FILTER_IGNORE
	inner.add_child(damage_overlay)

	garbage_layer = Control.new()
	garbage_layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	garbage_layer.mouse_filter = MOUSE_FILTER_IGNORE
	inner.add_child(garbage_layer)

	hotspot_layer = Control.new()
	hotspot_layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hotspot_layer.mouse_filter = MOUSE_FILTER_IGNORE
	inner.add_child(hotspot_layer)

	bin = TextureRect.new()
	bin.texture = load("res://assets/ui/bin.svg")
	bin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bin.custom_minimum_size = Vector2(132, 132)
	bin.size = Vector2(132, 132)
	bin.mouse_filter = MOUSE_FILTER_IGNORE
	bin.visible = false
	add_child(bin)
	bin.resized.connect(_place_bin)


func _place_bin() -> void:
	if canvas_holder == null:
		return
	var rect: Rect2 = canvas_fit.get_global_rect()
	var bottom := rect.end.y - global_position.y
	var centre_x := rect.position.x + rect.size.x * 0.5 - global_position.x
	bin.position = Vector2(centre_x - 66.0, bottom - (126.0 if compact else 135.0))
	if bin.size.x > 1.0 and canvas_fit != null and canvas_fit.size.x > 0.0:
		bin.visible = stage_index == 0 and stage_active


func _intro_checklist(parent: Control, font_size: int, dot_size: int) -> void:
	for s in ["Clear the rubbish", "Vacuum the interior", "Wipe the stains",
			"Foam, wash and scrub", "Repair, polish and collect your pay"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var dot := TextureRect.new()
		dot.texture = load("res://assets/ui/ic_check.svg")
		dot.custom_minimum_size = Vector2(dot_size, dot_size)
		dot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(dot)
		row.add_child(UITheme.label(s, font_size, UITheme.INK))
		parent.add_child(row)


func _show_intro() -> void:
	intro_open = true
	overlay.mouse_filter = MOUSE_FILTER_STOP
	canvas_dim.visible = true
	center_layer.mouse_filter = MOUSE_FILTER_IGNORE
	var card := UITheme.panel(16 if compact else 24)
	if compact:
		card.custom_minimum_size = Vector2(minf(670.0, UITheme.view_size().x - 24.0), 0)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		card.add_child(h)
		var lv := VBoxContainer.new()
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.add_theme_constant_override("separation", 4)
		h.add_child(lv)
		var tag := UITheme.label("JOB %d OF %d" % [level_index + 1, GameData.LEVELS.size()], 14, UITheme.GOLD, true)
		lv.add_child(tag)
		lv.add_child(UITheme.label(vehicle["name"], 25, UITheme.INK, true))
		var intro := UITheme.label(level["intro"], 14, UITheme.MUTED)
		intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lv.add_child(intro)
		var art := TextureRect.new()
		art.texture = load(vehicle["exterior"])
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(0, 118)
		art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		lv.add_child(art)
		var rv := VBoxContainer.new()
		rv.custom_minimum_size = Vector2(238, 0)
		rv.add_theme_constant_override("separation", 2)
		h.add_child(rv)
		_intro_checklist(rv, 14, 20)
		rv.add_child(UITheme.spacer(4))
		var start := UITheme.primary_button("Clock in", "res://assets/ui/glyph_play.svg", 22)
		start.custom_minimum_size.y = 56
		start.pressed.connect(_intro_start)
		rv.add_child(start)
	else:
		card.custom_minimum_size = Vector2(560, 0)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		card.add_child(v)
		var tag := UITheme.label("JOB %d OF %d" % [level_index + 1, GameData.LEVELS.size()], 18, UITheme.GOLD, true)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(tag)
		v.add_child(UITheme.label(vehicle["name"], 34, UITheme.INK, true))
		v.add_child(UITheme.label(level["intro"], 19, UITheme.MUTED))
		var art := TextureRect.new()
		art.texture = load(vehicle["exterior"])
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(0, 250)
		v.add_child(art)
		_intro_checklist(v, 19, 28)
		var start := UITheme.primary_button("Clock in", "res://assets/ui/glyph_play.svg")
		start.pressed.connect(_intro_start)
		v.add_child(start)
	center_layer.add_child(card)
	FX.pop(card)


func _intro_start() -> void:
	AudioFX.play("ui_click")
	Haptics.tap()
	intro_open = false
	for c in center_layer.get_children():
		c.queue_free()
	_start_stage(0)


func _center_card(card: Control) -> void:
	center_layer.add_child(card)
	FX.pop(card)


func _start_stage(index: int) -> void:
	stage_index = index
	var st: Dictionary = STAGES[index]
	stage_label.text = String(st["title"])
	stage_counter.text = "%d / %d" % [index + 1, STAGES.size()]
	hint_label.text = st["hint"]
	drag_item = null
	_update_chips()
	progress_bar.value = 0.0
	progress = 0.0
	stage_active = false

	var is_interior: bool = st["view"] == "interior"
	exterior.visible = not is_interior
	interior.visible = is_interior
	exterior.mouse_filter = MOUSE_FILTER_IGNORE if is_interior else MOUSE_FILTER_STOP
	interior.mouse_filter = MOUSE_FILTER_STOP if is_interior else MOUSE_FILTER_IGNORE

	var canvas: DirtCanvas = interior if is_interior else exterior
	canvas.set_tool(st["tool"])
	canvas_fit.ratio = 1.0 if is_interior else 1.5
	canvas_dim.visible = false
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	damage_overlay.model = level["vehicle"]
	if not canvas.progress_changed.is_connected(_on_canvas_progress):
		canvas.progress_changed.connect(_on_canvas_progress)
	if st["id"] in ["trash", "repair"]:
		canvas.mouse_filter = MOUSE_FILTER_IGNORE
	exterior.set_wetness(0.85 if index >= 4 else 0.0)
	canvas.progress_value = 0.0
	canvas.reset_progress_cache()
	current_tool = String(st["tool"])
	_build_tool_row(current_tool)
	bin.visible = st["id"] == "trash"
	damage_overlay.clear_parts()
	if st["id"] != "trash":
		drag_item = null
		trash_items.clear()
		for c in garbage_layer.get_children():
			c.queue_free()

	match String(st["id"]):
		"trash":
			_spawn_trash()
			_set_progress(0.0)
		"repair":
			_setup_repairs()
		"foam":
			pass
		"wash":
			pass
		"polish":
			pass
		_:
			_set_progress(canvas.coverage(String(st["tool"])))

	if pending_repairs.is_empty() and st["id"] == "repair":
		return
	stage_active = true

	FX.pop(tool_row)
	if index == 0:
		if not running:
			HostBridge.send_message("level_started", {"level": level["id"]})
		running = true
		AudioFX.play_music("garage")
		AudioFX.play("whoosh")


func _update_chips() -> void:
	for i in stage_chips.size():
		var sb := UITheme.style(
			UITheme.GOLD if i == stage_index else (
				UITheme.TEAL_DARK if i < stage_index else Color(0.05, 0.12, 0.15, 0.7)),
			8, Color(1, 1, 1, 0.16), 1, false)
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
		(stage_chips[i] as PanelContainer).add_theme_stylebox_override("panel", sb)


func _build_tool_row(tool_id: String) -> void:
	tool_buttons.clear()
	percent_label = null
	caption_label = null
	for c in tool_row.get_children():
		c.queue_free()
	var b := _tool_button(tool_id, true)
	b.pressed.connect(func():
		AudioFX.play("ui_click")
		var canvas := interior if STAGES[stage_index]["view"] == "interior" else exterior
		canvas.set_tool(tool_id))
	tool_row.add_child(b)
	# Keep progress tied to the required stage, never a different layer.
	var name_l := UITheme.label(GameData.tool(tool_id)["name"], 17 if compact else 23, UITheme.INK, true)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if compact:
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tool_row.add_child(name_l)
	if compact:
		percent_label = UITheme.label("0%", 32, UITheme.GOLD, true)
		percent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tool_row.add_child(percent_label)
		caption_label = UITheme.label("Drag on the " + ("cabin" if STAGES[stage_index]["view"] == "interior" else "car"), 14, UITheme.MUTED)
		caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tool_row.add_child(caption_label)


func _tool_button(tool_id: String, active: bool) -> Button:
	var def: Dictionary = GameData.tool(tool_id)
	var b := Button.new()
	var px := 68 if compact else 92
	b.custom_minimum_size = Vector2(px, px)
	b.icon = load(def["icon"])
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 54 if compact else 74)
	b.tooltip_text = def["name"]
	var col: Color = UITheme.GOLD if active else UITheme.PANEL
	b.add_theme_stylebox_override("normal", UITheme.style(col, 26,
		UITheme.GOLD if active else Color(0.4, 0.7, 0.75, 0.5), 3))
	b.add_theme_stylebox_override("hover", UITheme.style(col, 26, UITheme.GOLD, 3))
	b.add_theme_stylebox_override("pressed", UITheme.style(UITheme.GOLD_DARK, 26, UITheme.GOLD, 3))
	return b


# ------------------------------------------------------------------ stages
func _on_canvas_progress(value: float) -> void:
	if not stage_active:
		return
	var st: Dictionary = STAGES[stage_index]
	if String(st["id"]) == "trash" or String(st["id"]) == "repair":
		return
	_set_progress(value)
	if value >= 0.995:
		_complete_stage()


func _set_progress(v: float) -> void:
	progress = clampf(v, 0.0, 1.0)
	progress_bar.value = progress * 100.0
	if percent_label != null and is_instance_valid(percent_label):
		percent_label.text = "%d%%" % int(round(progress * 100.0))


func _spawn_trash() -> void:
	for c in garbage_layer.get_children():
		c.queue_free()
	trash_items.clear()
	repaired.clear()
	var count := int(level["trash"])
	trash_left = count
	var anchors := [
		Vector2(0.34, 0.52), Vector2(0.66, 0.5), Vector2(0.5, 0.78),
		Vector2(0.25, 0.66), Vector2(0.74, 0.7), Vector2(0.44, 0.66),
		Vector2(0.2, 0.42), Vector2(0.8, 0.44), Vector2(0.58, 0.84),
		Vector2(0.3, 0.76), Vector2(0.7, 0.62), Vector2(0.5, 0.4),
		Vector2(0.15, 0.55), Vector2(0.85, 0.58),
	]
	for i in count:
		var kind: String = GameData.TRASH_KINDS[i % GameData.TRASH_KINDS.size()]
		var tex_path := "res://assets/ui/objects/trash_%s.svg" % kind
		var item := Button.new()
		item.icon = load(tex_path)
		item.expand_icon = true
		item.flat = true
		item.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		item.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		item.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		var s := 104.0 + float((i * 37) % 30)
		item.size = Vector2(s, s)
		item.custom_minimum_size = Vector2(s, s)
		item.mouse_filter = MOUSE_FILTER_IGNORE
		var a: Vector2 = anchors[i % anchors.size()]
		a += Vector2(float((i * 13) % 7) * 0.006 - 0.02, float((i * 29) % 9) * 0.008 - 0.03)
		item.set_meta("anchor", a)
		item.set_meta("home", a)
		item.rotation_degrees = float((i * 47) % 40) - 20.0
		garbage_layer.add_child(item)
		trash_items.append(item)
	_place_trash()
	if not garbage_layer.resized.is_connected(_place_trash):
		garbage_layer.resized.connect(_place_trash)
	bin.modulate = Color(1, 1, 1, 1)


func _place_trash() -> void:
	var r := garbage_layer.size
	for it in trash_items:
		if not is_instance_valid(it) or it == drag_item:
			continue
		var a: Vector2 = it.get_meta("home")
		it.position = Vector2(a.x * r.x, a.y * r.y) - it.size * 0.5


## Rubbish is picked up on press, not on release, so the item follows the
## finger. Touch events are used directly because a phone does not always
## report the emulated mouse button as held during a drag.
func _input(event: InputEvent) -> void:
	if stage_index != 0 or not stage_active:
		return
	if event is InputEventScreenTouch:
		_pointer((event as InputEventScreenTouch).position, (event as InputEventScreenTouch).pressed)
	elif event is InputEventScreenDrag:
		if drag_item != null:
			_move_drag_to((event as InputEventScreenDrag).position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_pointer(mb.position, mb.pressed)
	elif event is InputEventMouseMotion and drag_item != null:
		_move_drag_to((event as InputEventMouseMotion).position)


func _pointer(pos: Vector2, pressed: bool) -> void:
	_pointer_idle = 0.0
	if pressed:
		if drag_item == null:
			_try_pick_at(pos)
	elif drag_item != null:
		_drop_trash()


func _try_pick_at(pos: Vector2) -> void:
	var best: Control = null
	for it in trash_items:
		if is_instance_valid(it) and it.get_global_rect().grow(12).has_point(pos):
			best = it
	if best != null:
		_pick_trash(best)
		_move_drag_to(pos)


func _pick_trash(item: Control) -> void:
	if drag_item != null or stage_index != 0 or not stage_active:
		return
	AudioFX.play("ui_pop", randf_range(1.0, 1.15))
	Haptics.tap()
	item.move_to_front()
	item.scale = Vector2.ONE
	var tw := item.create_tween()
	tw.tween_property(item, "scale", Vector2(1.15, 1.15), 0.12)
	drag_item = item
	_pointer_idle = 0.0


func _process(delta: float) -> void:
	if running and stage_active:
		elapsed += delta
		time_label.text = "%d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	_pointer_idle += delta
	# if a release event is lost the item must not stay stuck to the finger
	if drag_item != null and _pointer_idle > 5.0:
		_drop_trash()
	_spawn_tool_particles(delta)
	_place_bin()


func _move_drag_to(pos: Vector2) -> void:
	if drag_item == null or not is_instance_valid(drag_item):
		return
	drag_item.position = pos - garbage_layer.global_position - drag_item.size * 0.5
	_pointer_idle = 0.0


func _drop_trash() -> void:
	if drag_item == null:
		drag_item = null
		return
	if not is_instance_valid(drag_item):
		drag_item = null
		return
	var centre := drag_item.position + drag_item.size * 0.5 + garbage_layer.global_position
	if bin.get_global_rect().grow(52).has_point(centre):
		_collect_trash(drag_item)
	else:
		var home: Vector2 = drag_item.get_meta("home")
		var r := garbage_layer.size
		var tw := drag_item.create_tween()
		tw.tween_property(drag_item, "position",
			Vector2(home.x * r.x, home.y * r.y) - drag_item.size * 0.5, 0.22) \
			.set_trans(Tween.TRANS_BACK)
	drag_item = null


func _collect_trash(item: Control) -> void:
	var centre: Vector2 = item.global_position + item.size * 0.5
	FX.burst(self, centre - global_position, "res://assets/tex/spark.png",
		Color(0.8, 1, 0.9), 8, 150.0, 0.5, 24.0, -60.0)
	FX.dust_puff(self, centre - global_position)
	AudioFX.play("ui_pop", randf_range(1.2, 1.4))
	Haptics.tap()
	trash_items.erase(item)
	item.queue_free()
	trash_left -= 1
	_set_progress(1.0 - float(trash_left) / float(maxi(1, int(level["trash"]))))
	if trash_left <= 0:
		_complete_stage()


func _setup_repairs() -> void:
	for c in hotspot_layer.get_children():
		c.queue_free()
	pending_repairs.clear()
	repaired.clear()
	pending_repairs.assign(level["repairs"])
	if pending_repairs.is_empty():
		stage_active = true
		_complete_stage()
		return
	damage_overlay.set_parts(pending_repairs)
	_set_progress(0.0)
	if not hotspot_layer.resized.is_connected(_place_hotspots):
		hotspot_layer.resized.connect(_place_hotspots)
	_place_hotspots()


func _place_hotspots() -> void:
	for c in hotspot_layer.get_children():
		c.queue_free()
	var r := hotspot_layer.size
	for part in pending_repairs:
		var info: Dictionary = GameData.REPAIR_PARTS.get(part, GameData.REPAIR_PARTS["headlight"])
		var b := Button.new()
		b.custom_minimum_size = Vector2(86, 86)
		b.size = Vector2(86, 86)
		b.icon = load("res://assets/ui/tool_wrench.svg")
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 62)
		b.add_theme_stylebox_override("normal", UITheme.style(Color(1, 1, 1, 0.18), 43,
			UITheme.GOLD, 4))
		b.add_theme_stylebox_override("hover", UITheme.style(Color(1, 1, 1, 0.3), 43,
			UITheme.GOLD, 4))
		b.add_theme_stylebox_override("pressed", UITheme.style(UITheme.GOLD, 43, UITheme.INK, 4))
		var p := GameData.part_position(level["vehicle"], part)
		b.position = Vector2(p.x * r.x, p.y * r.y) - b.size * 0.5
		b.set_meta("part", part)
		b.pressed.connect(_repair_part.bind(part, b))
		hotspot_layer.add_child(b)
		var ring := b.create_tween().set_loops()
		ring.tween_property(b, "scale", Vector2(1.12, 1.12), 0.7).set_trans(Tween.TRANS_SINE)
		ring.tween_property(b, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)


func _repair_part(part: String, button: Button) -> void:
	if stage_index != 6 or not stage_active:
		return
	AudioFX.play("ui_pop", 1.0)
	Haptics.success()
	FX.sparkle(self, button.global_position - global_position + button.size * 0.5, UITheme.GOLD)
	FX.burst(self, button.global_position - global_position + button.size * 0.5,
		"res://assets/tex/spark.png", Color(0.9, 0.95, 1), 14, 200.0, 0.6, 22.0, 120.0)
	FX.float_text(self, button.global_position - global_position, "FIXED", UITheme.TEAL, 26)
	pending_repairs.erase(part)
	repaired.append(part)
	damage_overlay.remove_part(part)
	button.queue_free()
	_set_progress(1.0 - float(pending_repairs.size()) / float(maxi(1, level["repairs"].size())))
	if pending_repairs.is_empty():
		_complete_stage()


func _spawn_tool_particles(delta: float) -> void:
	if not stage_active or drag_item != null:
		return
	var canvas := interior if STAGES[stage_index]["view"] == "interior" else exterior
	if not canvas.active:
		return
	var st: Dictionary = STAGES[stage_index]
	var tool: Dictionary = GameData.tool(String(st["tool"]))
	particle_clock += delta
	if particle_clock < 0.035:
		return
	particle_clock = 0.0
	var local := canvas.global_position + canvas.touch_position - global_position
	match String(tool["particle"]):
		"water":
			FX.burst(self, local, "res://assets/tex/droplet.png", Color(0.85, 0.96, 1, 0.9),
				3, 240.0, 0.35, 13.0, 500.0)
		"foam":
			FX.burst(self, local, "res://assets/tex/soft.png", Color(0.92, 0.97, 1.0, 0.45),
				1, 70.0, 0.32, 13.0, 80.0)
		"dust":
			FX.dust_puff(self, local)
		"spark":
			FX.burst(self, local, "res://assets/tex/spark.png", Color(1, 0.95, 0.75, 0.9),
				2, 120.0, 0.5, 18.0, -30.0)
		"bubble":
			FX.burst(self, local, "res://assets/tex/soft.png", Color(0.8, 0.95, 1, 0.8),
				2, 100.0, 0.45, 22.0, -20.0)


func _complete_stage() -> void:
	if not stage_active:
		return
	stage_active = false
	exterior.cancel_input()
	interior.cancel_input()
	AudioFX.stop_loop()
	AudioFX.play("success")
	Haptics.success()
	progress_bar.value = 100.0
	if percent_label != null and is_instance_valid(percent_label):
		percent_label.text = "100%"
	var banner := UITheme.panel(14 if compact else 18)
	var banner_w := 400.0 if compact else 480.0
	banner.add_child(UITheme.label("Stage complete  ·  " + String(STAGES[stage_index]["title"]),
		18 if compact else 22, UITheme.INK, true))
	banner.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	banner.position = Vector2(UITheme.view_size().x * 0.5 - banner_w * 0.5, 66.0 if compact else 150.0)
	banner.custom_minimum_size = Vector2(banner_w, 0)
	overlay.add_child(banner)
	FX.pop(banner)
	var tw := create_tween()
	tw.tween_interval(1.0)
	tw.tween_callback(func():
		banner.queue_free()
		if stage_index >= STAGES.size() - 1:
			_finish_level()
		else:
			_start_stage(stage_index + 1))


func _finish_level() -> void:
	running = false
	strokes = exterior.strokes + interior.strokes
	wasted = (exterior.wasted_time + interior.wasted_time) * 0.02
	var accuracy := clampf(1.0 - wasted / maxf(1.0, float(strokes)), 0.35, 1.0)
	if stage_index >= 0:
		accuracy = clampf(accuracy, 0.4, 1.0)
	var par := float(level["par_time"])
	var time_bonus := clampf((par * 1.6 - elapsed) / (par * 1.6), 0.0, 1.0) * 280.0
	var acc_bonus := accuracy * 160.0
	var task_bonus := 560.0
	var score := int(round(task_bonus + time_bonus + acc_bonus))
	score = clampi(score, 300, 1000)
	var stars := GameData.star_for_score(score, level_index)
	var pay := int(level["pay"])
	var bonus := int(round(float(pay) * (0.12 * float(stars - 1))))
	var trash_total := int(level["trash"])
	var earned := pay + bonus + roundi(pay * 0.1 * int(SaveManager.data["bay_level"]))
	var contract := SaveManager.contract_available() and score >= SaveManager.contract_goal()
	if contract:
		SaveManager.data["contract_day"] = SaveManager.contract_day()
		earned += 250
	if level["vehicle"] == "exotic" and stars == 3:
		SaveManager.unlock_achievement("concours")
	var info := SaveManager.record_result(level_index, stars, score, elapsed,
		trash_total, earned, strokes, int(wasted))
	AudioFX.play("star", 1.0)
	HostBridge.send_message("level_completed", {"level": level["id"]})
	app.show_results({
		"level_index": level_index,
		"stars": stars,
		"score": score,
		"contract": contract,
		"coins": earned,
		"time": elapsed,
		"accuracy": accuracy,
		"trash": trash_total,
		"first_clear": info["first_clear"],
		"best_score": info["best_score"],
		"vehicle": vehicle["name"],
		"vehicle_id": level["vehicle"],
	})


func _notification(what: int) -> void:
	# Web portals send their own pause/resume events through HostBridge.
	if OS.has_feature("web"):
		return
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and running and stage_active:
		_ask_pause()


func _ask_pause() -> void:
	if not running or not stage_active or pause_open:
		return
	stage_active = false
	if drag_item != null:
		drag_item = null
		_place_trash()
	_pause_canvas = interior if interior.visible else exterior
	_pause_old_filter = _pause_canvas.mouse_filter
	_pause_canvas.cancel_input()
	AudioFX.stop_loop()
	AudioFX.play("ui_back")
	HostBridge.send_message("level_paused", {"level": level["id"]})
	_pause_dim = ColorRect.new()
	_pause_dim.color = Color(0.01, 0.04, 0.06, 0.72)
	_pause_dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_pause_dim.mouse_filter = MOUSE_FILTER_STOP
	overlay.add_child(_pause_dim)
	center_layer.move_to_front()
	pause_open = true
	_build_pause_card()


func _build_pause_card() -> void:
	if _pause_canvas == null:
		return
	pause_open = true
	overlay.mouse_filter = MOUSE_FILTER_STOP
	var card := UITheme.panel(16 if compact else 24)
	card.custom_minimum_size.x = 430 if compact else 0
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8 if compact else 12)
	card.add_child(v)
	v.add_child(UITheme.label("Shift paused", 25 if compact else 30, UITheme.INK, true))
	var msg := UITheme.label("Your progress on this job is not saved yet.", 15 if compact else 18, UITheme.MUTED)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(msg)
	var resume := UITheme.primary_button("Keep working", "res://assets/ui/ic_play.svg", 22 if compact else 28)
	if compact:
		resume.custom_minimum_size.y = 56
	resume.pressed.connect(func():
		AudioFX.play("ui_click")
		if _pause_canvas != null and is_instance_valid(_pause_canvas):
			_pause_canvas.mouse_filter = _pause_old_filter
		stage_active = true
		pause_open = false
		if _pause_dim != null and is_instance_valid(_pause_dim):
			_pause_dim.queue_free()
		if _pause_card != null and is_instance_valid(_pause_card):
			_pause_card.queue_free()
		_pause_dim = null
		_pause_card = null
		overlay.mouse_filter = MOUSE_FILTER_IGNORE
		HostBridge.send_message("level_resumed", {"level": level["id"]}))
	v.add_child(resume)
	var quit := UITheme.button("Leave the bay", "res://assets/ui/ic_back.svg", 19 if compact else 22)
	if compact:
		quit.custom_minimum_size.y = 50
	quit.pressed.connect(func():
		AudioFX.play("ui_back")
		AudioFX.stop_loop()
		AudioFX.stop_music()
		app.go_menu())
	v.add_child(quit)
	center_layer.add_child(card)
	_pause_card = card
	FX.pop(card)


## Jump straight into a stage (used by the debug link and screenshots).
func debug_jump(stage: int, prefill: Array = []) -> void:
	for c in center_layer.get_children():
		c.queue_free()
	canvas_dim.visible = false
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	exterior.debug_fill("foam") if prefill.has("foam") else null
	if prefill.has("wash"):
		exterior.debug_fill("mud")
	if prefill.has("rust"):
		exterior.debug_fill("rust")
	interior.debug_fill("mud") if prefill.has("vacuum") else null
	running = true
	AudioFX.play_music("garage")
	_start_stage(clampi(stage, 0, STAGES.size() - 1))


## Test hook used by the automated smoke test.
func debug_finish_all() -> void:
	running = false
	for i in STAGES.size():
		stage_index = i
		stage_active = true
		var canvas := interior if STAGES[i]["view"] == "interior" else exterior
		var layer := String(GameData.tool(STAGES[i]["tool"])["layer"])
		if layer != "" and canvas.masks.has(layer):
			canvas.set_layer(layer)
			canvas.debug_fill(layer)
		stage_active = false
	_finish_level()
