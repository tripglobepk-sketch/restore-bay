extends Node
## Headless self test. Run with:
##   godot --headless --path . res://tests/test_runner.tscn
## It checks that every asset loads, every job can be built and completed, the
## economy works and the profile round-trips through the save file.

var failures: Array[String] = []
var checks := 0
var last_result: Dictionary = {}


func show_results(payload: Dictionary) -> void:
	last_result = payload


func go_menu() -> void:
	pass


func go_garage() -> void:
	pass


func _ready() -> void:
	await get_tree().process_frame
	print("=== RESTORE BAY smoke test ===")
	_check_assets()
	await _check_screens()
	_check_economy()
	_check_save_roundtrip()
	await _check_levels()
	await _touch_test()
	_report()

func _touch_test() -> void:
	var game: Control = load("res://scripts/screens/gameplay.gd").new()
	game.build(self, 0)
	add_child(game)
	game.debug_jump(3)
	await get_tree().process_frame
	await get_tree().process_frame
	var c: DirtCanvas = game.exterior
	var press := InputEventScreenTouch.new()
	press.position = c.get_global_rect().get_center()
	press.pressed = true
	get_viewport().push_input(press, true)
	var drag := InputEventScreenDrag.new()
	drag.position = press.position + Vector2(45, 0)
	get_viewport().push_input(drag, true)
	press.pressed = false
	get_viewport().push_input(press, true)
	_ok(c.coverage("foam") > 0 and not c.active, "foam touch")
	game._start_stage(6)
	await get_tree().create_timer(1.2).timeout
	_ok(game.stage_index == 7, "empty repairs must advance")
	game.queue_free()


func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures.append(msg)
		print("  FAIL  ", msg)


func _check_assets() -> void:
	print("- assets")
	var paths: Array[String] = [
		"res://assets/shaders/dirt.gdshader",
		"res://assets/tex/grime.png", "res://assets/tex/rust.png",
		"res://assets/tex/dirt_ext.png", "res://assets/tex/dirt_int.png",
		"res://assets/tex/rust_ext.png", "res://assets/tex/foam.png",
		"res://assets/tex/spark.png", "res://assets/tex/droplet.png",
		"res://assets/tex/soft.png", "res://assets/ui/logo.svg",
		"res://assets/ui/bin.svg", "res://assets/ui/ic_coin.svg",
		"res://assets/ai/bg_outdoor.png", "res://assets/ai/bg_workshop.png",
		"res://assets/brand/emblem.png", "res://assets/brand/app_icon.png",
		"res://assets/brand/brand_logo.png",
	]
	_ok(AudioFX._audio_path("res://assets/audio/music_menu") != "", "menu music missing")
	_ok(AudioFX._audio_path("res://assets/audio/music_garage") != "", "garage music missing")
	for t in GameData.TOOLS.keys():
		paths.append(String(GameData.TOOLS[t]["icon"]))
	for v in GameData.VEHICLES.keys():
		paths.append(String(GameData.VEHICLES[v]["exterior"]))
		paths.append(String(GameData.VEHICLES[v]["interior"]))
		var image: Image = load(GameData.VEHICLES[v]["exterior"]).get_image()
		_ok(image.get_pixel(0, 0).a == 0 and image.get_pixel(384, 256).a > 0.9, "silhouette " + v)
	for k in GameData.TRASH_KINDS:
		paths.append("res://assets/ui/objects/trash_%s.svg" % k)
	for p in paths:
		_ok(ResourceLoader.exists(p), "missing asset " + p)
	for a in GameData.ACHIEVEMENTS:
		var icon := "res://assets/ui/%s.svg" % a["icon"]
		_ok(ResourceLoader.exists(icon), "missing trophy icon " + icon)


func _check_screens() -> void:
	print("- screens")
	SaveManager.reset_progress()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	_ok(main.screen != null, "menu screen did not open")
	main.start_level(0)
	await get_tree().process_frame
	_ok(main.screen != null and main.screen.has_method("debug_jump"), "gameplay did not open")
	main.go_garage()
	await get_tree().process_frame
	_ok(main.screen != null, "garage screen did not open")
	main.go_menu()
	await get_tree().process_frame


func _check_economy() -> void:
	print("- economy")
	SaveManager.add_coins(2000)
	var before := SaveManager.coins()
	_ok(SaveManager.upgrade_tool("vacuum"), "could not upgrade the vacuum")
	_ok(SaveManager.coins() < before, "upgrade did not cost coins")
	_ok(SaveManager.tool_level("vacuum") == 2, "tool level did not increase")
	_ok(SaveManager.tool_stats("vacuum")["radius"] > GameData.tool("vacuum")["radius"],
		"upgrade did not change the tool radius")
	_ok(SaveManager.upgrade_bay(), "bay upgrade")
	_ok(SaveManager.coins() == before - 760, "upgrade prices")
	var daily := SaveManager.claim_daily()
	_ok(daily > 0, "daily bonus was not paid")
	_ok(SaveManager.claim_daily() == 0, "daily bonus paid twice")
	_ok(SaveManager.coins() > 0, "coins went missing")
	_ok(SaveManager.has_achievement("upgrade"), "upgrade achievement not unlocked")


func _check_save_roundtrip() -> void:
	print("- save file")
	SaveManager.save_profile()
	var coins_before := SaveManager.coins()
	var levels_before := SaveManager.tool_level("vacuum")
	SaveManager.load_profile()
	_ok(int(SaveManager.data["bay_level"]) == 1, "bay did not survive reload")
	_ok(SaveManager.coins() == coins_before, "coins did not survive a reload")
	_ok(SaveManager.tool_level("vacuum") == levels_before, "tool level did not survive a reload")


func _check_levels() -> void:
	print("- jobs")
	for i in GameData.LEVELS.size():
		var game: Control = load("res://scripts/screens/gameplay.gd").new()
		game.build(self, i)
		add_child(game)
		await get_tree().process_frame
		await get_tree().process_frame
		_ok(game.exterior != null and game.interior != null, "job %d has no canvases" % (i + 1))
		_ok(game.exterior.coverage("mud") == 0.0, "job %d starts dirty progress" % (i + 1))
		_ok(SaveManager.is_level_unlocked(i), "unlocked %d" % i)
		if i + 1 < GameData.LEVELS.size():
			_ok(not SaveManager.is_level_unlocked(i + 1), "premature unlock")
		game.debug_finish_all()
		await get_tree().process_frame
		await get_tree().process_frame
		var rec := SaveManager.level_record(GameData.LEVELS[i]["id"])
		_ok(int(rec["stars"]) >= 1, "job %d did not record a result" % (i + 1))
		_ok(bool(last_result.get("contract", false)) == (i == 0), "daily contract must pay exactly once")
		_ok(int(last_result.get("stars", 0)) >= 1, "job %d did not show results" % (i + 1))
		game.queue_free()
		await get_tree().process_frame
	var all_stars := SaveManager.total_stars()
	_ok(all_stars >= GameData.LEVELS.size(), "not every job earned a star")
	_ok(SaveManager.restored_count() == GameData.LEVELS.size(), "collection is incomplete")
	_ok(SaveManager.has_achievement("all_cars"), "collection trophy missing")
	_ok(SaveManager.has_achievement("first_wash"), "first wash trophy missing")


func _report() -> void:
	print("=== %d checks, %d failures ===" % [checks, failures.size()])
	for f in failures:
		print("  ! ", f)
	if failures.is_empty():
		print("RESULT: PASS")
		get_tree().quit(0)
	else:
		print("RESULT: FAIL")
		get_tree().quit(1)
