extends Node

func snap(id: String) -> void:
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://build/shots/%s.png" % id)

func _ready() -> void:
	SaveManager.reset_progress()
	var app: Node = load("res://scenes/main.tscn").instantiate()
	add_child(app)
	await snap("home")
	app.start_level(0)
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
	get_tree().quit()
