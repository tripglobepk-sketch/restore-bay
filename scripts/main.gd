extends Control
## Application root: loads the profile, owns the theme and swaps screens.

var screen: Control
var toast_layer: Control


func _ready() -> void:
	get_tree().root.theme = UITheme.theme
	SaveManager.achievement_unlocked.connect(_on_achievement)
	toast_layer = Control.new()
	toast_layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	toast_layer.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(toast_layer)
	go_menu()
	_apply_debug_link()


## Lets QA and the store screenshots open a job straight away, e.g.
## index.html?level=0&stage=3  or  ?results=1
func _apply_debug_link() -> void:
	var params: Dictionary = _debug_params()
	if params.is_empty():
		return
	if params.has("results"):
		show_results({
			"level_index": 0, "stars": 3, "score": 960, "coins": 165, "time": 96.0,
			"accuracy": 0.94, "trash": 5, "first_clear": true, "best_score": 960,
			"vehicle": "Muddy Hatch", "vehicle_id": "hatch",
		})
		return
	if params.get("screen", "") == "garage":
		go_garage()
		return
	if params.get("screen", "") == "shop":
		await get_tree().process_frame
		Modals.show_shop(self, self)
		return
	if params.get("screen", "") == "settings":
		await get_tree().process_frame
		Modals.show_settings(self, self)
		return
	if params.has("level"):
		start_level(int(params["level"]))
		if params.has("stage") and screen != null and screen.has_method("debug_jump"):
			var prefill: Array = []
			if params.has("prefill"):
				prefill = String(params["prefill"]).split(",")
			screen.debug_jump(int(params["stage"]), prefill)


func _debug_params() -> Dictionary:
	var query := ""
	if OS.has_feature("web"):
		var js: Variant = JavaScriptBridge.eval("window.location.search", true)
		if js != null:
			query = String(js)
	else:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--link="):
				query = a.substr(7)
	if query == "":
		return {}
	query = query.trim_prefix("?")
	var out: Dictionary = {}
	for part in query.split("&"):
		if part == "":
			continue
		var kv := part.split("=")
		out[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return out


func _swap(node: Control) -> void:
	if screen != null and is_instance_valid(screen):
		screen.queue_free()
	screen = node
	node.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(node)
	move_child(toast_layer, get_child_count() - 1)
	node.modulate.a = 0.0
	node.create_tween().tween_property(node, "modulate:a", 1.0, 0.22)
	if node.has_method("build"):
		pass


func go_menu() -> void:
	var s: Control = load("res://scripts/screens/menu.gd").new()
	s.build(self)
	_swap(s)
	AudioFX.play_music("menu")


func go_garage() -> void:
	var s: Control = load("res://scripts/screens/garage.gd").new()
	s.build(self)
	_swap(s)
	AudioFX.play_music("garage")


func start_level(index: int) -> void:
	var s: Control = load("res://scripts/screens/gameplay.gd").new()
	s.build(self, clampi(index, 0, GameData.LEVELS.size() - 1))
	_swap(s)
	AudioFX.play_music("garage")


func show_results(payload: Dictionary) -> void:
	var s: Control = load("res://scripts/screens/results.gd").new()
	s.build(self, payload)
	_swap(s)
	AudioFX.play_music("menu")


func toast(text: String, icon: String = "res://assets/ui/ic_trophy.svg") -> void:
	var card := UITheme.card(Color(0.07, 0.2, 0.24, 0.96), 22)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	card.add_child(h)
	var t := TextureRect.new()
	t.texture = load(icon) if ResourceLoader.exists(icon) else null
	t.custom_minimum_size = Vector2(52, 52)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(t)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	v.add_child(UITheme.label("Trophy unlocked", 15, UITheme.GOLD, true))
	v.add_child(UITheme.label(text, 19, UITheme.INK, true))
	toast_layer.add_child(card)
	card.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	card.position = Vector2(size.x * 0.5 - 220, -120)
	card.custom_minimum_size = Vector2(440, 0)
	var tw := card.create_tween()
	tw.tween_property(card, "position:y", 24.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.2)
	tw.tween_property(card, "position:y", -140.0, 0.3)
	tw.tween_callback(card.queue_free)
	AudioFX.play("reward")


func _on_achievement(id: String) -> void:
	for a in GameData.ACHIEVEMENTS:
		if String(a["id"]) == id:
			toast(String(a["name"]), "res://assets/ui/%s.svg" % a["icon"])
			return
