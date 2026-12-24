class_name LogoLockup
extends Control
## A teljes logó: a jel és mellette a játék neve. Teljes méretben rajzolódik, a menüben kicsinyítve áll.

const FULL_SIZE: Vector2 = Vector2(780, 220)
const MARK_SIZE: float = 220.0

## 0.0 és 1.0 között rajzolódik fel.
var reveal: float = 1.0:
	set(value):
		reveal = value
		_mark.reveal = clampf(value / 0.7, 0.0, 1.0)
		_top.visible_ratio = clampf(inverse_lerp(0.45, 0.85, value), 0.0, 1.0)
		_bottom.visible_ratio = clampf(inverse_lerp(0.6, 1.0, value), 0.0, 1.0)

var _mark := LogoMark.new()
var _top: Label = _create_word("HUMANITY", UiStyle.TEXT)
var _bottom: Label = _create_word("PROTOCOL", UiStyle.ACCENT)


func _init() -> void:
	size = FULL_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mark.size = Vector2.ONE * MARK_SIZE
	_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_mark)
	_top.position = Vector2(MARK_SIZE + 26, 6)
	_bottom.position = Vector2(MARK_SIZE + 26, 96)


func _create_word(text: String, color: Color) -> Label:
	var font := FontVariation.new()
	font.base_font = MenuUi.get_bold_font()
	font.spacing_glyph = 10
	var word := Label.new()
	word.text = text
	word.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	word.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	word.add_theme_font_override(&"font", font)
	word.add_theme_font_size_override(&"font_size", 84)
	word.add_theme_color_override(&"font_color", color)
	add_child(word)
	return word
