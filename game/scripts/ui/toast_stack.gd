class_name ToastStack
extends VBoxContainer
## Rövid, maguktól eltűnő értesítések a bal alsó sarokban.

const WIDTH: float = 250.0
const VISIBLE_TIME: float = 3.5


func show_toast(text: String, color: Color = UiStyle.TEXT) -> void:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override(&"panel", UiStyle.box(UiStyle.PANEL, 10, UiStyle.LINE if color == UiStyle.TEXT else color))
	var message: Label = UiStyle.paragraph(WIDTH, color, 15)
	message.text = text
	panel.add_child(message)
	panel.modulate.a = 0.0
	add_child(panel)
	var tween: Tween = panel.create_tween().set_ignore_time_scale(true)
	tween.tween_property(panel, ^"modulate:a", 1.0, 0.2)
	tween.tween_interval(VISIBLE_TIME)
	tween.tween_property(panel, ^"modulate:a", 0.0, 0.5)
	tween.tween_callback(panel.queue_free)
