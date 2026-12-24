class_name UiStyle
extends RefCounted
## A kezelőfelület közös témája: sötét, levágott sarkú Aegis-konzol ciánkék jelfénnyel.

const TEXT: Color = Color("f1e9e2")
const MUTED: Color = Color("b3a2a0")
const ACCENT: Color = Color("5fe3f7")
const AMBER: Color = Color("ffb04a")
const WARNING: Color = Color("ff8a5c")
const PANEL: Color = Color(0.075, 0.045, 0.06, 0.92)
const RAISED: Color = Color(0.19, 0.1, 0.115, 0.95)
const LINE: Color = Color(0.42, 0.24, 0.23)

static var _theme: Theme


static func create_theme() -> Theme:
	if _theme != null:
		return _theme
	_theme = Theme.new()
	_theme.default_font = _font(400)
	_theme.default_font_size = 16
	_theme.set_stylebox(&"panel", &"PanelContainer", box(PANEL, 16, LINE))
	_theme.set_stylebox(&"panel", &"TooltipPanel", box(Color(0.05, 0.03, 0.045, 0.97), 10, ACCENT.darkened(0.4)))
	_theme.set_font(&"font", &"Button", _font(600))
	_theme.set_stylebox(&"normal", &"Button", box(RAISED, 9, LINE))
	_theme.set_stylebox(&"hover", &"Button", box(Color(0.12, 0.2, 0.23, 0.97), 9, ACCENT))
	_theme.set_stylebox(&"pressed", &"Button", box(Color(0.09, 0.33, 0.38, 0.97), 9, ACCENT))
	_theme.set_stylebox(&"hover_pressed", &"Button", box(Color(0.11, 0.38, 0.44, 0.97), 9, ACCENT))
	_theme.set_stylebox(&"disabled", &"Button", box(Color(0.1, 0.065, 0.08, 0.8), 9, LINE.darkened(0.45)))
	_theme.set_stylebox(&"focus", &"Button", StyleBoxEmpty.new())
	_theme.set_color(&"font_color", &"Button", TEXT)
	_theme.set_color(&"font_hover_color", &"Button", Color.WHITE)
	_theme.set_color(&"font_pressed_color", &"Button", Color.WHITE)
	_theme.set_color(&"font_disabled_color", &"Button", Color("86726f"))
	_theme.set_color(&"font_color", &"Label", TEXT)
	_theme.set_stylebox(&"background", &"ProgressBar", box(Color(0.16, 0.09, 0.1), 0, LINE, 3))
	_theme.set_stylebox(&"fill", &"ProgressBar", box(ACCENT.darkened(0.15), 0, Color.TRANSPARENT, 3))
	var line := StyleBoxLine.new()
	line.color = LINE
	_theme.set_stylebox(&"separator", &"HSeparator", line)
	return _theme


static func label(text: String = "", color: Color = TEXT, font_size: int = 16) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_color_override(&"font_color", color)
	result.add_theme_font_size_override(&"font_size", font_size)
	return result


static func heading(text: String = "", color: Color = ACCENT, font_size: int = 20) -> Label:
	var result: Label = label(text, color, font_size)
	result.add_theme_font_override(&"font", _font(600))
	return result


## Többsoros szöveg rögzített szélességgel.
static func paragraph(width: float, color: Color = TEXT, font_size: int = 16) -> Label:
	var result: Label = label("", color, font_size)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.custom_minimum_size.x = width
	return result


## Fókusz nélküli gomb, hogy a szóköz ne nyomja meg az utoljára használtat.
static func button(text: String, action: Callable) -> Button:
	var result := Button.new()
	result.text = text
	result.focus_mode = Control.FOCUS_NONE
	result.pressed.connect(action)
	return result


static func icon(texture: Texture2D, size: float = 24.0) -> TextureRect:
	var result := TextureRect.new()
	result.texture = texture
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.custom_minimum_size = Vector2(size, size)
	result.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


## Nyersanyagár ikonokkal. A hiányzó tételek figyelmeztető színűek.
static func fill_cost_row(row: HBoxContainer, cost: Dictionary[int, int], colony: Colony, icon_size: float = 16.0) -> void:
	clear(row)
	for kind: ResourceKind.Id in cost:
		row.add_child(icon(ResourceKind.get_icon(kind), icon_size))
		var missing: bool = colony.get_stock(kind) < cost[kind]
		var amount: Label = label(str(cost[kind]), WARNING if missing else TEXT, 14)
		amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(amount)


static func clear(container: Node) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()


## Rövid megjelenés: áttűnés és enyhe nagyítás. Szünetben is lejátszódik.
static func animate_in(control: Control, duration: float = 0.16) -> void:
	control.pivot_offset = control.size * 0.5
	control.modulate.a = 0.0
	control.scale = Vector2(0.96, 0.92)
	var tween: Tween = control.create_tween().set_parallel().set_ignore_time_scale(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, ^"modulate:a", 1.0, duration)
	tween.tween_property(control, ^"scale", Vector2.ONE, duration)


## A corner_detail = 1 miatt a sarkok levágottak, nem kerekítettek.
static func box(color: Color, margin: int, border: Color = Color.TRANSPARENT, corner: int = 9) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = color
	result.border_color = border
	result.set_border_width_all(1 if border.a > 0.0 else 0)
	result.set_corner_radius_all(corner)
	result.corner_detail = 1
	result.set_content_margin_all(margin)
	return result


## A betűkészlet két fájlban van: az alap latin és a kiterjesztett (ő, ű) készlet.
static func _font(weight: int) -> FontVariation:
	var result := FontVariation.new()
	result.base_font = load("res://ui/fonts/chakra-petch-latin-%d-normal.woff2" % weight)
	result.fallbacks = [load("res://ui/fonts/chakra-petch-latin-ext-%d-normal.woff2" % weight)]
	return result
