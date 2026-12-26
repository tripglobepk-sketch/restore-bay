extends Node
## Shared look and feel for every screen: palette, theme and small widget
## factories. Building the UI in code keeps the layout responsive on any phone.

const BG := Color("#08131a")
const BG2 := Color("#0f2530")
const PANEL := Color("#18212d")
const PANEL_LIGHT := Color("#1b4150")
const INK := Color("#f2fbff")
const MUTED := Color("#9ec4d2")
const TEAL := Color("#38cdb8")
const TEAL_DARK := Color("#1a8a80")
const GOLD := Color("#ffc44d")
const GOLD_DARK := Color("#d68a1c")
const DANGER := Color("#ef5b4c")
const GLASS := Color(0.045, 0.065, 0.095, 0.95)

var theme: Theme
var font_regular: FontFile
var font_medium: FontFile
var font_semibold: FontFile
var font_bold: FontFile


func _ready() -> void:
	_build()


## True for landscape, square and other short viewports. Screens switch to a
## compact layout that fits without clipping.
func is_compact() -> bool:
	return _window_ratio() >= 0.78


## Logical canvas size produced by the project's expand stretch mode after the
## compact (720x405) or portrait (720x1280) content scale has been applied.
func view_size() -> Vector2:
	var ratio := _window_ratio()
	var base := Vector2(720.0, 405.0) if ratio >= 0.78 else Vector2(720.0, 1280.0)
	var base_ratio := base.x / base.y
	if ratio >= base_ratio:
		return Vector2(base.y * ratio, base.y)
	return Vector2(base.x, base.x / maxf(ratio, 0.05))


func _window_ratio() -> float:
	var win := DisplayServer.window_get_size()
	if win.x > 0 and win.y > 0:
		return float(win.x) / float(win.y)
	var vp := get_viewport().get_visible_rect().size
	if vp.x > 0.0 and vp.y > 0.0:
		return vp.x / vp.y
	return 720.0 / 1280.0


func mute_button(px: int = 56) -> Button:
	var path := "res://assets/ui/glyph_sound_off.svg" if AudioFX.is_muted() else "res://assets/ui/glyph_sound_on.svg"
	var b := icon_button(path, px)
	b.tooltip_text = "Unmute" if AudioFX.is_muted() else "Mute"
	b.pressed.connect(func():
		AudioFX.play("ui_click")
		var now_muted := AudioFX.toggle_mute()
		b.icon = load("res://assets/ui/glyph_sound_off.svg" if now_muted else "res://assets/ui/glyph_sound_on.svg")
		b.tooltip_text = "Unmute" if now_muted else "Mute")
	return b


func _build() -> void:
	font_regular = _load_font("res://assets/fonts/Poppins-Regular.ttf")
	font_medium = _load_font("res://assets/fonts/Poppins-Medium.ttf")
	font_semibold = _load_font("res://assets/fonts/Poppins-SemiBold.ttf")
	font_bold = _load_font("res://assets/fonts/Poppins-Bold.ttf")

	theme = Theme.new()
	theme.default_font = font_medium
	theme.default_font_size = 22

	theme.set_color("font_color", "Label", INK)
	theme.set_color("font_color", "Button", INK)
	theme.set_color("font_hover_color", "Button", INK)
	theme.set_color("icon_normal_color", "Button", Color(1, 1, 1, 1))
	theme.set_color("font_pressed_color", "Button", INK)
	theme.set_color("font_focus_color", "Button", INK)
	theme.set_color("font_disabled_color", "Button", MUTED)
	theme.set_font("font", "Button", font_semibold)
	theme.set_stylebox("normal", "Button", style(PANEL, 26, TEAL_DARK, 3))
	theme.set_stylebox("hover", "Button", style(PANEL_LIGHT, 26, TEAL, 3))
	theme.set_stylebox("pressed", "Button", style(TEAL_DARK, 26, TEAL, 3))
	theme.set_stylebox("disabled", "Button", style(Color(0.13, 0.2, 0.24), 26, Color(0.24, 0.3, 0.33), 2))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_stylebox("panel", "PanelContainer", style(GLASS, 34, Color(0.3, 0.6, 0.66, 0.5), 2))
	theme.set_stylebox("panel", "Panel", style(GLASS, 30, Color(0.3, 0.6, 0.66, 0.4), 2))
	theme.set_stylebox("background", "ProgressBar", style(Color(0.05, 0.13, 0.17), 14, Color(0, 0, 0, 0), 0))
	theme.set_stylebox("fill", "ProgressBar", style(TEAL, 14, Color(0, 0, 0, 0), 0))
	theme.set_color("font_color", "ProgressBar", INK)
	theme.set_constant("separation", "VBoxContainer", 14)
	theme.set_constant("separation", "HBoxContainer", 12)
	theme.set_stylebox("grabber_area", "VSlider", style(TEAL_DARK, 8))
	theme.set_stylebox("slider", "HSlider", style(Color(0.06, 0.15, 0.19), 8))
	theme.set_stylebox("grabber_area", "HSlider", style(TEAL, 8))
	theme.set_icon("grabber", "HSlider", null)


func _load_font(path: String) -> FontFile:
	## Use the imported resource: exported builds replace the source .ttf with an
	## imported font, so reading the raw file would fail on Android and on web.
	var res: Variant = load(path)
	if res is FontFile:
		return res
	var f := FontFile.new()
	if f.load_dynamic_font(path) != OK:
		push_warning("font missing: " + path)
	return f


func style(color: Color, radius: int = 24, border: Color = Color(0, 0, 0, 0),
		border_width: int = 0, shadow: bool = true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(mini(radius, 15))
	if border_width > 0:
		sb.set_border_width_all(border_width)
		sb.border_color = border
	if shadow:
		sb.shadow_color = Color(0, 0, 0, 0.28)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, 6)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb


func label(text: String, size: int = 24, color: Color = INK, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_font_override("font", font_bold)
	return l


func button(text: String, icon_path: String = "", size: int = 26) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 76)
	b.add_theme_font_size_override("font_size", size)
	if icon_path != "" and ResourceLoader.exists(icon_path):
		b.icon = load(icon_path)
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", int(size * 1.6))
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	return b


func primary_button(text: String, icon_path: String = "", size: int = 28) -> Button:
	var b := button(text, icon_path, size)
	b.add_theme_stylebox_override("normal", style(GOLD, 30, Color("#fff0c0"), 3))
	b.add_theme_stylebox_override("hover", style(GOLD.lightened(0.12), 30, Color("#fff8dd"), 3))
	b.add_theme_stylebox_override("pressed", style(GOLD_DARK, 30, GOLD, 3))
	b.add_theme_color_override("font_color", Color("#2a1b06"))
	b.add_theme_color_override("font_hover_color", Color("#2a1b06"))
	b.add_theme_color_override("font_pressed_color", Color("#2a1b06"))
	b.custom_minimum_size = Vector2(0, 88)
	return b


func icon_button(icon_path: String, px: int = 72) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(px, px)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	if ResourceLoader.exists(icon_path):
		b.icon = load(icon_path)
		b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", px)
	return b


func panel(padding: int = 20) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := style(GLASS, 30, Color(0.34, 0.66, 0.72, 0.45), 2)
	sb.content_margin_left = padding
	sb.content_margin_right = padding
	sb.content_margin_top = padding
	sb.content_margin_bottom = padding
	p.add_theme_stylebox_override("panel", sb)
	return p


func card(color: Color = PANEL, radius: int = 26) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := style(color, radius, Color(1, 1, 1, 0.14), 2)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", sb)
	return p


func progress_bar(color: Color = TEAL, height: int = 22) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(0, height)
	pb.show_percentage = false
	pb.add_theme_stylebox_override("fill", style(color, height / 2, Color(0, 0, 0, 0), 0, false))
	pb.add_theme_stylebox_override("background", style(Color(0.03, 0.09, 0.12, 0.9), height / 2,
		Color(1, 1, 1, 0.12), 1, false))
	return pb


func separator(height: int = 1, color: Color = Color(1, 1, 1, 0.12)) -> Control:
	var c := ColorRect.new()
	c.color = color
	c.custom_minimum_size = Vector2(0, height)
	return c


func spacer(px: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, px)
	return c


func hcenter() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	return h


func coin_chip(amount: int, compact: bool = false) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4 if compact else 8)
	h.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var icon := TextureRect.new()
	icon.texture = load("res://assets/ui/glyph_coin.svg")
	icon.custom_minimum_size = Vector2(26, 26) if compact else Vector2(44, 44)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(icon)
	h.add_child(label(str(amount), 18 if compact else 28, INK, true))
	return h


func coin_pill(amount: int, compact: bool = false) -> Control:
	if not compact:
		var p := card(PANEL, 24)
		p.add_child(coin_chip(amount))
		return p
	var pill := PanelContainer.new()
	var sb := style(PANEL, 14, Color(1, 1, 1, 0.14), 1, false)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	pill.add_theme_stylebox_override("panel", sb)
	pill.add_child(coin_chip(amount, true))
	return pill


## Full width top bar with an optional back button, a title and the coin count.
func top_bar(title: String, coins: int, on_back: Callable = Callable()) -> Control:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	bar.custom_minimum_size = Vector2(0, 82)
	if on_back.is_valid():
		var back := icon_button("res://assets/ui/ic_back.svg", 68)
		back.pressed.connect(on_back)
		bar.add_child(back)
	else:
		var logo := TextureRect.new()
		logo.texture = load("res://assets/ui/ic_home.svg")
		logo.custom_minimum_size = Vector2(68, 68)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bar.add_child(logo)
	var t := label(title, 30, INK, true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar.add_child(t)
	var chip := card(PANEL, 24)
	chip.add_child(coin_chip(coins))
	bar.add_child(chip)
	return bar
