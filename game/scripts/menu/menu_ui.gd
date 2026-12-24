class_name MenuUi
extends RefCounted
## A főmenü és a szünetmenü közös elemei. A szövegek fordítási kulcsok.

const HOVER_SOUND: AudioStream = preload("res://audio/sfx/ui_hover.ogg")
const ACCEPT_SOUND: AudioStream = preload("res://audio/sfx/ui_accept.ogg")
const HOVER_COLOR: Color = Color(0.5, 0.94, 1.0, 0.1)


static func create_theme() -> Theme:
	# Másolat, mert a játékbeli felület ugyanezt a témát használja.
	var theme: Theme = UiStyle.create_theme().duplicate()
	theme.default_font_size = 20
	for control: StringName in [&"OptionButton", &"CheckButton"]:
		theme.set_stylebox(&"focus", control, UiStyle.box(Color.TRANSPARENT, 9, UiStyle.ACCENT))
	return theme


static func get_bold_font() -> Font:
	return UiStyle.create_theme().get_font(&"font", &"Button")


static func label(text: String, font_size: int = 20, color: Color = UiStyle.TEXT) -> Label:
	return UiStyle.label(text, color, font_size)


static func title(text: String) -> Label:
	return UiStyle.heading(text, UiStyle.ACCENT, 32)


## Balra zárt menüpont, amelyet kijelöléskor ciánkék vonal jelöl. Billentyűzettel is bejárható.
static func item(text: String, action: Callable, font_size: int = 25) -> Button:
	var result := Button.new()
	result.text = text
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	result.add_theme_font_override(&"font", get_bold_font())
	result.add_theme_font_size_override(&"font_size", font_size)
	result.add_theme_color_override(&"font_color", UiStyle.TEXT)
	for state: StringName in [&"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		result.add_theme_color_override(state, UiStyle.ACCENT)
	result.add_theme_stylebox_override(&"normal", _item_box(Color.TRANSPARENT, Color.TRANSPARENT))
	result.add_theme_stylebox_override(&"disabled", _item_box(Color.TRANSPARENT, Color.TRANSPARENT))
	for state: StringName in [&"hover", &"pressed", &"hover_pressed"]:
		result.add_theme_stylebox_override(state, _item_box(HOVER_COLOR, UiStyle.ACCENT))
	result.add_theme_stylebox_override(&"focus", _item_box(HOVER_COLOR, UiStyle.ACCENT))
	add_sounds(result)
	result.pressed.connect(action)
	return result


## Az egér és a billentyűzet ugyanazt a kijelölést mozgatja.
static func add_sounds(button: BaseButton) -> void:
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(play_sound.bind(HOVER_SOUND))
	button.pressed.connect(play_sound.bind(ACCEPT_SOUND))


static func play_sound(stream: AudioStream) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = &"SFX"
	player.finished.connect(player.queue_free)
	GameFlow.add_child(player)
	player.play()


static func _item_box(fill: Color, line: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = line
	box.border_width_left = 3
	box.set_content_margin_all(7)
	box.content_margin_left = 18
	box.content_margin_right = 18
	return box
