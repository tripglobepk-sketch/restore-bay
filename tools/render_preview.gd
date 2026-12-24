extends SceneTree
## Dev helper: rasterise an SVG to PNG so the art can be reviewed without a GPU.
## usage: godot --headless --path . --script tools/render_preview.gd -- <svg> <png> [scale]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("usage: <svg> <png> [scale]")
		quit(1)
		return
	var svg_path: String = args[0]
	var png_path: String = args[1]
	var scale := 1.0
	if args.size() > 2:
		scale = float(args[2])
	var f := FileAccess.open(svg_path, FileAccess.READ)
	if f == null:
		print("cannot read ", svg_path)
		quit(1)
		return
	var text := f.get_as_text()
	var img := Image.new()
	var err := img.load_svg_from_string(text, scale)
	if err != OK:
		print("svg parse error ", err)
		quit(1)
		return
	var bg := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	bg.fill(Color(0.82, 0.85, 0.86))
	bg.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	bg.save_png(png_path)
	print("wrote ", png_path, " ", img.get_size())
	quit()
