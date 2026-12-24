class_name UiStyle
extends RefCounted
## A kezelőfelület közös színei és témája.

const TEXT: Color = Color("ece6df")
const MUTED: Color = Color("a79fa6")
const ACCENT: Color = Color("7ff0ff")
const WARNING: Color = Color("ff9a62")
const PANEL: Color = Color(0.09, 0.075, 0.11, 0.88)


static func create_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 16
	theme.set_stylebox(&"panel", &"PanelContainer", _box(PANEL, 14))
	theme.set_stylebox(&"panel", &"TooltipPanel", _box(Color(0.06, 0.05, 0.08, 0.96), 10))
	theme.set_stylebox(&"normal", &"Button", _box(Color("332c3d"), 8))
	theme.set_stylebox(&"hover", &"Button", _box(Color("4a4058"), 8))
	theme.set_stylebox(&"pressed", &"Button", _box(Color("28606c"), 8))
	theme.set_stylebox(&"disabled", &"Button", _box(Color(0.14, 0.12, 0.17, 0.7), 8))
	theme.set_color(&"font_color", &"Button", TEXT)
	theme.set_color(&"font_disabled_color", &"Button", Color("766f7b"))
	theme.set_color(&"font_color", &"Label", TEXT)
	theme.set_stylebox(&"background", &"ProgressBar", _box(Color("2a2432"), 0))
	theme.set_stylebox(&"fill", &"ProgressBar", _box(ACCENT.darkened(0.25), 0))
	return theme


static func label(text: String = "", color: Color = TEXT, font_size: int = 16) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_color_override(&"font_color", color)
	result.add_theme_font_size_override(&"font_size", font_size)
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


static func shortcut(key: Key) -> Shortcut:
	var event := InputEventKey.new()
	event.physical_keycode = key
	var result := Shortcut.new()
	result.events = [event]
	return result


static func cost_text(cost: Dictionary[int, int]) -> String:
	var parts: PackedStringArray = []
	for kind: int in cost:
		parts.append("%d %s" % [cost[kind], ResourceKind.NAMES[kind].to_lower()])
	return ", ".join(parts)


static func _box(color: Color, margin: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(6)
	box.set_content_margin_all(margin)
	return box
