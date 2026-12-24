extends SceneTree
## Rasterises the exterior art to small alpha maps used by the dirt grid.
## usage: godot --headless --path . --script tools/render_masks.gd

const VEHICLES := ["hatch", "van", "pickup", "sedan", "coupe", "classic"]
const W := 256
const H := 282


func _init() -> void:
	for v in VEHICLES:
		var svg_path := "res://assets/vehicles/%s_exterior.svg" % v
		var f := FileAccess.open(svg_path, FileAccess.READ)
		if f == null:
			print("missing ", svg_path)
			continue
		var img := Image.new()
		var err := img.load_svg_from_string(f.get_as_text(), float(W) / 1000.0)
		if err != OK:
			print("cannot rasterise ", v, " ", err)
			continue
		var out := Image.create(W, H, false, Image.FORMAT_RGBA8)
		out.fill(Color(0, 0, 0, 0))
		out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
		# keep only the coverage information
		for y in H:
			for x in W:
				var a := out.get_pixel(x, y).a
				out.set_pixel(x, y, Color(1, 1, 1, a))
		var path := "res://assets/tex/body_%s_ext.png" % v
		out.save_png(ProjectSettings.globalize_path(path))
		print("wrote ", path)
	quit()
