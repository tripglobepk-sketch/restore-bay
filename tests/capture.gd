extends Node
## Renders real screens from the running game in portrait and compact layouts.

var tag := "tall"


func snap(id: String) -> void:
	await get_tree().create_timer(0.55).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://build/shots/%s_%s.png" % [id, tag])


func _ready() -> void:
	var wide := OS.get_environment("RB_CAPTURE") == "wide"
	get_window().size = Vector2i(800, 450) if wide else Vector2i(405, 900)
	await get_tree().process_frame
	await get_tree().process_frame
	tag = "wide" if UITheme.is_compact() else "tall"
	SaveManager.reset_progress()
	var app: Node = load("res://scenes/main.tscn").instantiate()
	add_child(app)
	await snap("home")
	app.go_garage()
	await snap("garage")
	app.start_level(0)
	await get_tree().create_timer(0.2).timeout
	await snap("intro")
	app.screen.debug_jump(0)
	await snap("cabin")
	app.start_level(6)
	app.screen.debug_jump(4, ["foam"])
	await get_tree().create_timer(0.4).timeout
	var car: DirtCanvas = app.screen.exterior
	car.begin_stroke(car.size * Vector2(0.25, 0.45))
	for i in 30:
		car.move_stroke(car.size * Vector2(0.25 + i * 0.016, 0.45 + sin(i * 0.6) * 0.20))
	car.end_stroke()
	await snap("wash")
	app.start_level(7)
	app.screen.debug_jump(6, ["wash", "rust"])
	await snap("repair")
	app.show_results({
		"level_index": 6, "stars": 3, "score": 940, "coins": 870, "time": 128.0,
		"accuracy": 0.93, "trash": 13, "first_clear": true, "best_score": 940,
		"vehicle": "Summit 4X", "vehicle_id": "suv", "contract": true,
	})
	await snap("results")
	print("capture complete: ", tag)
	get_tree().quit()
