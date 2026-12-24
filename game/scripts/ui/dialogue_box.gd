class_name DialogueBox
extends HudPanel
## Képernyőre írt dialógus, betűnként megjelenő szöveggel és folytatás gombbal.
## A sorok várakoznak, ha közben új beszélgetés indul.

signal opened
signal finished

const WIDTH: float = 820.0
const CHARACTERS_PER_SECOND: float = 48.0
const SPEAKER_COLORS: Dictionary[int, Color] = {
	DialogueLine.Speaker.SYSTEM: UiStyle.ACCENT,
	DialogueLine.Speaker.SELF: UiStyle.TEXT,
	DialogueLine.Speaker.SIGNAL: UiStyle.AMBER,
}

## Amíg igaz, a sorok csak gyűlnek (például a nyitó cinematic alatt).
var waiting: bool = false:
	set(value):
		waiting = value
		_show_next_if_idle()

var _queue: Array[DialogueLine] = []
var _line: DialogueLine
var _speaker: Label = UiStyle.heading("", UiStyle.ACCENT, 18)
var _text: Label = UiStyle.paragraph(WIDTH, UiStyle.TEXT, 20)
var _reveal: Tween


func _init() -> void:
	visible = false
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 10)
	add_child(column)
	column.add_child(_speaker)
	_text.custom_minimum_size.y = 64
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	column.add_child(_text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override(&"separation", 10)
	column.add_child(buttons)
	buttons.add_child(UiStyle.button("HUD_SKIP", skip_all))
	var next: Button = UiStyle.button("HUD_CONTINUE", advance)
	next.custom_minimum_size.x = 150
	buttons.add_child(next)


## A _input megelőzi a többi vezérlést, ezért itt a szóköz nem szünetel.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"ui_accept"):
		advance()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"cancel"):
		skip_all()
		get_viewport().set_input_as_handled()


func play(lines: Array[DialogueLine]) -> void:
	_queue.append_array(lines)
	_show_next_if_idle()


func is_open() -> bool:
	return _line != null


## Előbb kiírja a teljes sort, a következő nyomásra lép tovább.
func advance() -> void:
	if _reveal != null and _reveal.is_running():
		_reveal.kill()
		_text.visible_ratio = 1.0
	else:
		_show_next()


func skip_all() -> void:
	_queue.clear()
	_show_next()


func _show_next_if_idle() -> void:
	if _line == null and not waiting and not _queue.is_empty():
		visible = true
		_show_next()
		UiStyle.animate_in(self)
		opened.emit()


func _show_next() -> void:
	if _reveal != null:
		_reveal.kill()
	_line = _queue.pop_front()
	if _line == null:
		visible = false
		finished.emit()
		return
	_refresh()
	_text.visible_ratio = 0.0
	_reveal = create_tween().set_ignore_time_scale(true)
	_reveal.tween_property(_text, ^"visible_ratio", 1.0, _text.text.length() / CHARACTERS_PER_SECOND)


func _refresh() -> void:
	if _line == null:
		return
	var color: Color = SPEAKER_COLORS[_line.speaker]
	_speaker.text = tr(DialogueLine.SPEAKER_KEYS[_line.speaker])
	_speaker.add_theme_color_override(&"font_color", color)
	_text.text = tr(_line.text_key)
	bracket_color = color
	queue_redraw()
