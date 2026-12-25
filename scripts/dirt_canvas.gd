class_name DirtCanvas
extends Control
## Interactive cleaning surface. The player paints soft brushes into mask
## textures (grime, stains, foam, polish) while a coarse cell grid keeps track of
## progress so scoring does not depend on reading pixels back from the GPU.

signal progress_changed(value: float)

const MASK_W := 256
const MASK_H := 282
const GRID_W := 44
const GRID_H := 48

var art: Texture2D
var body_mask: Image             # alpha coverage of the artwork (null = full rect)
var dirt_image: Image            # grime layout
var rust_image: Image            # corrosion / stain layout

var masks := {}
var mask_textures := {}
var dirt_material: ShaderMaterial

var tool_id := ""
var tool_data: Dictionary = {}
var active := false

var cells := {}                  # layer -> PackedFloat32Array
var cell_target := {}            # layer -> PackedFloat32Array (cells that need work)
var progress_value := 0.0
var wasted_time := 0.0
var strokes := 0

var _last_uv := Vector2(-1, -1)
var _pointer_down := false

func cancel_input() -> void:
	_pointer_down = false
	end_stroke()
	mouse_filter = MOUSE_FILTER_IGNORE

var _idle := 0.0
var _dirty := {}
var touch_position := Vector2.ZERO
var _target_layer := "mud"
var _total_work := 1


func setup(art_path: String, dirt_path: String, rust_path: String,
		body_mask_path: String, grime: float, rust: float, tint: Color = Color.WHITE) -> void:
	art = load(art_path)
	dirt_image = _load_image(dirt_path)
	rust_image = _load_image(rust_path)
	body_mask = null
	if body_mask_path != "" and ResourceLoader.exists(body_mask_path):
		body_mask = _load_image(body_mask_path)
	_build_masks()
	_build_grid()
	_build_material(grime, rust, tint)
	set_process(true)
	queue_redraw()


func _load_image(path: String) -> Image:
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	return img


func _blank_mask() -> Image:
	var img := Image.create(MASK_W, MASK_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 1))
	return img


func _build_masks() -> void:
	for layer in ["mud", "rust", "foam", "polish"]:
		var img := _blank_mask()
		masks[layer] = img
		mask_textures[layer] = ImageTexture.create_from_image(img)


func _build_material(grime: float, rust: float, tint: Color) -> void:
	dirt_material = ShaderMaterial.new()
	dirt_material.shader = load("res://assets/shaders/dirt.gdshader")
	dirt_material.set_shader_parameter("mask_mud", mask_textures["mud"])
	dirt_material.set_shader_parameter("mask_rust", mask_textures["rust"])
	dirt_material.set_shader_parameter("mask_foam", mask_textures["foam"])
	dirt_material.set_shader_parameter("mask_polish", mask_textures["polish"])
	dirt_material.set_shader_parameter("dirt_map", _tex(dirt_image, "res://assets/tex/dirt_ext.png"))
	dirt_material.set_shader_parameter("rust_map", _tex(rust_image, "res://assets/tex/rust_ext.png"))
	dirt_material.set_shader_parameter("grime_tex", load("res://assets/tex/grime.png"))
	dirt_material.set_shader_parameter("rust_tex", load("res://assets/tex/rust.png"))
	dirt_material.set_shader_parameter("foam_tex", load("res://assets/tex/foam.png"))
	dirt_material.set_shader_parameter("bubble_tex", load("res://assets/tex/foam_pattern.png"))
	dirt_material.set_shader_parameter("grime_amount", grime)
	dirt_material.set_shader_parameter("rust_amount", rust)
	dirt_material.set_shader_parameter("rust_tint", Vector3(tint.r, tint.g, tint.b))
	dirt_material.set_shader_parameter("shine", 1.0)
	self.material = dirt_material


func _tex(img: Image, fallback: String) -> Texture2D:
	if img == null:
		return load(fallback)
	return ImageTexture.create_from_image(img)


func _build_grid() -> void:
	cells = {"mud": PackedFloat32Array(), "rust": PackedFloat32Array(),
		"foam": PackedFloat32Array(), "polish": PackedFloat32Array()}
	cell_target = {"mud": PackedFloat32Array(), "rust": PackedFloat32Array()}
	for layer in ["mud", "rust"]:
		var c := PackedFloat32Array()
		var t := PackedFloat32Array()
		c.resize(GRID_W * GRID_H)
		t.resize(GRID_W * GRID_H)
		c.fill(0.0)
		t.fill(0.0)
		cells[layer] = c
		cell_target[layer] = t
	for layer in ["foam", "polish"]:
		var c2 := PackedFloat32Array()
		c2.resize(GRID_W * GRID_H)
		c2.fill(0.0)
		cells[layer] = c2

	var works := 0
	for gy in GRID_H:
		for gx in GRID_W:
			var i := gy * GRID_W + gx
			var uv := Vector2((gx + 0.5) / GRID_W, (gy + 0.5) / GRID_H)
			var inside := _body_alpha(uv) > 0.35
			var dm := _map_alpha(dirt_image, uv)
			var rm := _map_alpha(rust_image, uv)
			if inside and dm > 0.14:
				var v := clampf(dm * 1.35, 0.0, 1.0)
				cell_target["mud"][i] = v
				works += 1
			if inside and rm > 0.16:
				var r := clampf(rm * 1.35, 0.0, 1.0)
				cell_target["rust"][i] = r
				works += 1
			# foam/polish are counted on all body cells
	_total_work = maxi(1, works)


func _body_alpha(uv: Vector2) -> float:
	if body_mask == null:
		return 1.0
	var x := clampi(int(uv.x * (body_mask.get_width() - 1)), 0, body_mask.get_width() - 1)
	var y := clampi(int(uv.y * (body_mask.get_height() - 1)), 0, body_mask.get_height() - 1)
	return body_mask.get_pixel(x, y).a


func _map_alpha(img: Image, uv: Vector2) -> float:
	if img == null:
		return 0.0
	var x := clampi(int(uv.x * (img.get_width() - 1)), 0, img.get_width() - 1)
	var y := clampi(int(uv.y * (img.get_height() - 1)), 0, img.get_height() - 1)
	return img.get_pixel(x, y).a


func _body_cells() -> int:
	var n := 0
	for gy in GRID_H:
		for gx in GRID_W:
			if _body_alpha(Vector2((gx + 0.5) / GRID_W, (gy + 0.5) / GRID_H)) > 0.35:
				n += 1
	return maxi(1, n)


func set_tool(id: String) -> void:
	tool_id = id
	tool_data = SaveManager.tool_stats(id) if id != "" else GameData.tool("hand")
	_target_layer = String(tool_data.get("layer", "mud"))
	if _target_layer == "":
		_target_layer = "mud"


func set_layer(layer: String) -> void:
	_target_layer = layer


func _draw() -> void:
	if art != null:
		draw_texture_rect(art, Rect2(Vector2.ZERO, size), false)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if not _pointer_down:
				_pointer_down = true
				begin_stroke(event.position)
		else:
			_pointer_down = false
			end_stroke()
		accept_event()
	elif event is InputEventMouseMotion and active and _pointer_down:
		move_stroke(event.position)
		accept_event()


## Raw touch events. A phone does not always report the emulated mouse button as
## held, so the stroke follows the finger directly instead of polling input.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or mouse_filter == MOUSE_FILTER_IGNORE:
		return
	if event is InputEventScreenTouch:
		var local := _to_local(event.position)
		if event.pressed:
			if _pointer_down or not Rect2(Vector2.ZERO, size).has_point(local):
				return
			_pointer_down = true
			begin_stroke(local)
		else:
			_pointer_down = false
			end_stroke()
	elif event is InputEventScreenDrag:
		var local := _to_local(event.position)
		if not _pointer_down or not Rect2(Vector2.ZERO, size).has_point(local):
			return
		move_stroke(local)


func _to_local(viewport_pos: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * viewport_pos


func _process(delta: float) -> void:
	if active:
		_idle += delta
		# a still finger sends no events, so close the stroke after a pause
		if _idle > 1.2:
			end_stroke()
	for layer in _dirty:
		mask_textures[layer].update(masks[layer])
	_dirty.clear()


func begin_stroke(local_pos: Vector2) -> void:
	if size.x <= 0.0 or tool_id in ["", "hand", "wrench"]:
		return
	active = true
	_idle = 0.0
	_last_uv = _to_uv(local_pos)
	strokes += 1
	var mode := String(tool_data.get("mode", "remove"))
	_apply_point(_last_uv, 1.6 if mode == "remove" else 1.0)
	AudioFX.start_loop(String(tool_data.get("sound", "")))


func move_stroke(local_pos: Vector2) -> void:
	if not active:
		if _pointer_down:
			begin_stroke(local_pos)
		return
	_idle = 0.0
	var uv := _to_uv(local_pos)
	if _last_uv.x < 0.0:
		_last_uv = uv
		return
	var dist := _last_uv.distance_to(uv)
	if dist < 0.0001:
		return
	var radius := float(tool_data.get("radius", 0.08))
	var steps := maxi(1, int(dist / maxf(radius * 0.28, 0.004)))
	var per_step_dt := (radius * 0.28 * 3.2)
	for i in steps:
		var t := float(i + 1) / steps
		var p := _last_uv.lerp(uv, t)
		_apply_point(p, per_step_dt)
		if not active:
			return
	_last_uv = uv


func end_stroke() -> void:
	if not active:
		return
	active = false
	_idle = 0.0
	_last_uv = Vector2(-1, -1)
	AudioFX.stop_loop()
	_update_progress()


func _to_uv(local_pos: Vector2) -> Vector2:
	return Vector2(clampf(local_pos.x / maxf(size.x, 1.0), 0.0, 1.0),
		clampf(local_pos.y / maxf(size.y, 1.0), 0.0, 1.0))


func _apply_point(uv: Vector2, dt: float) -> void:
	if _target_layer == "":
		return
	var radius := float(tool_data.get("radius", 0.08))
	var power := float(tool_data.get("power", 0.6))
	var mode := String(tool_data.get("mode", "remove"))
	# touch has to land on the vehicle for foam / polish style tools
	if _body_alpha(uv) < 0.18 and _target_layer in ["foam", "polish"]:
		wasted_time += dt
		return
	_stamp_mask(_target_layer, uv, radius, mode, power * dt)
	_stamp_cells(_target_layer, uv, radius, mode, power * dt)
	if tool_id == "washer":
		# the jet dissolves the foam layer at the same time
		wash_foam(uv, radius * 1.15, power * dt)
	_dirty[_target_layer] = true
	touch_position = uv * size
	_update_progress()


func _stamp_mask(layer: String, uv: Vector2, radius: float, mode: String, strength: float) -> void:
	var img: Image = masks[layer]
	var cx := int(uv.x * MASK_W)
	var cy := int(uv.y * MASK_H)
	var r := maxi(3, int(radius * MASK_W))
	var target := 1.0 if mode in ["remove", "add"] else 0.0
	if layer == "foam" and mode == "remove":
		target = 0.0
	for y in range(maxi(0, cy - r), mini(MASK_H, cy + r + 1)):
		for x in range(maxi(0, cx - r), mini(MASK_W, cx + r + 1)):
			var dx := float(x - cx)
			var dy := float(y - cy)
			var d := (dx * dx + dy * dy) / float(r * r)
			if d > 1.0:
				continue
			var falloff := (1.0 - d) * clampf(strength * 2.4, 0.0, 1.0)
			var cur := img.get_pixel(x, y).r
			var nv := move_toward(cur, target, falloff)
			if nv != cur:
				img.set_pixel(x, y, Color(nv, nv, nv, 1.0))


func _stamp_cells(layer: String, uv: Vector2, radius: float, mode: String, strength: float) -> void:
	var arr: PackedFloat32Array = cells[layer]
	var gx0 := int((uv.x - radius) * GRID_W)
	var gx1 := int((uv.x + radius) * GRID_W) + 1
	var gy0 := int((uv.y - radius) * GRID_H)
	var gy1 := int((uv.y + radius) * GRID_H) + 1
	var any := false
	var useful := false
	var need_body := layer in ["foam", "polish"]
	var its: PackedFloat32Array = cell_target.get(layer, PackedFloat32Array())
	for gy in range(maxi(0, gy0), mini(GRID_H, gy1)):
		for gx in range(maxi(0, gx0), mini(GRID_W, gx1)):
			var cuv := Vector2((gx + 0.5) / GRID_W, (gy + 0.5) / GRID_H)
			var d := cuv.distance_to(uv) / radius
			if d > 1.0:
				continue
			if need_body and _body_alpha(cuv) < 0.35:
				continue
			if not need_body and its.size() > 0 and its[gy * GRID_W + gx] <= 0.001:
				continue
			any = true
			var i := gy * GRID_W + gx
			var falloff := (1.0 - d * d)
			var cur := arr[i]
			if mode == "remove":
				if cur < 1.0:
					useful = true
				arr[i] = minf(1.0, cur + strength * falloff * 2.2)
			elif mode == "add":
				if cur < 0.999:
					useful = true
				arr[i] = minf(1.0, cur + strength * falloff * 2.2)
	cells[layer] = arr
	if not any:
		wasted_time += strength * 4.0
	elif not useful:
		wasted_time += strength * 2.0


func coverage(layer: String) -> float:
	match layer:
		"mud", "rust":
			var arr: PackedFloat32Array = cells[layer]
			var its: PackedFloat32Array = cell_target[layer]
			var done := 0.0
			var total := 0.0
			for i in arr.size():
				var need := its[i]
				if need <= 0.001:
					continue
				total += need
				done += need * minf(1.0, arr[i])
			return clampf(done / maxf(total, 0.001), 0.0, 1.0)
		"foam", "polish":
			var arr2: PackedFloat32Array = cells[layer]
			var covered := 0.0
			var body := 0.0
			for gy in GRID_H:
				for gx in GRID_W:
					var uv := Vector2((gx + 0.5) / GRID_W, (gy + 0.5) / GRID_H)
					if _body_alpha(uv) < 0.35:
						continue
					body += 1.0
					if arr2[gy * GRID_W + gx] > 0.55:
						covered += 1.0
			return clampf(covered / maxf(body, 1.0), 0.0, 1.0)
	return 0.0


func wash_foam(uv: Vector2, radius: float, strength: float) -> void:
	var arr: PackedFloat32Array = cells["foam"]
	var img: Image = masks["foam"]
	var gx0 := int((uv.x - radius) * GRID_W)
	var gx1 := int((uv.x + radius) * GRID_W) + 1
	var gy0 := int((uv.y - radius) * GRID_H)
	var gy1 := int((uv.y + radius) * GRID_H) + 1
	for gy in range(maxi(0, gy0), mini(GRID_H, gy1)):
		for gx in range(maxi(0, gx0), mini(GRID_W, gx1)):
			var cuv := Vector2((gx + 0.5) / GRID_W, (gy + 0.5) / GRID_H)
			var d := cuv.distance_to(uv) / radius
			if d > 1.0:
				continue
			var i := gy * GRID_W + gx
			arr[i] = maxf(0.0, arr[i] - strength * (1.0 - d * d) * 2.0)
	cells["foam"] = arr
	var cx := int(uv.x * MASK_W)
	var cy := int(uv.y * MASK_H)
	var r := maxi(3, int(radius * MASK_W))
	for y in range(maxi(0, cy - r), mini(MASK_H, cy + r + 1)):
		for x in range(maxi(0, cx - r), mini(MASK_W, cx + r + 1)):
			var dd := Vector2(float(x - cx), float(y - cy)).length() / float(r)
			if dd > 1.0:
				continue
			var cur := img.get_pixel(x, y).r
			var nv := maxf(0.0, cur - strength * (1.0 - dd * dd) * 3.0)
			img.set_pixel(x, y, Color(nv, nv, nv, 1.0))
	_dirty["foam"] = true


func _update_progress() -> void:
	var v := 0.0
	match _target_layer:
		"mud", "rust", "foam", "polish":
			v = coverage(_target_layer)
	if not is_equal_approx(v, progress_value):
		progress_value = v
		progress_changed.emit(v)


func reset_progress_cache() -> void:
	progress_value = coverage(_target_layer)


func set_rounded(enabled: bool) -> void:
	if dirt_material != null:
		dirt_material.set_shader_parameter("round_mask", 0.085 if enabled else 0.0)


func set_wetness(v: float) -> void:
	if dirt_material != null:
		dirt_material.set_shader_parameter("wetness", v)


func debug_fill(layer: String) -> void:
	## Used by the automated smoke test to finish a stage instantly.
	if not cells.has(layer):
		push_warning("unknown layer " + layer)
		return
	var arr: PackedFloat32Array = cells[layer]
	arr.fill(1.0)
	cells[layer] = arr
	var img: Image = masks[layer]
	img.fill(Color(1, 1, 1, 1))
	mask_textures[layer].update(img)
	_update_progress()
