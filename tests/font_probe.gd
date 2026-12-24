extends Node
func _ready() -> void:
	var f := FontFile.new()
	var err := f.load_dynamic_font("res://assets/fonts/Poppins-Bold.ttf")
	print("err=", err, " name=", f.get_font_name(), " glyphs=", f.get_supported_chars().length(),
		" size=", f.get_data().size() if f.get_data() != null else -1,
		" asc=", f.get_ascent(32), " txt=", f.get_string_size("RESTORE", 0, -1, 32))
	print("theme font: ", UITheme.font_bold.get_font_name(), " glyphs ", UITheme.font_bold.get_supported_chars().length())
	get_tree().quit()
