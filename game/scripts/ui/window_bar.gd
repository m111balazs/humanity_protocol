class_name WindowBar
extends VBoxContainer
## Az ablakokat nyitó gombok a gyorsbillentyűjükkel.

signal window_requested(window: GameWindow)


func setup(windows: Array[GameWindow]) -> void:
	for window: GameWindow in windows:
		var button: Button = UiStyle.button("", window_requested.emit.bind(window))
		button.custom_minimum_size = Vector2(168, 36)
		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override(&"separation", 12)
		var key: Label = UiStyle.heading(_get_key_text(window.action), UiStyle.AMBER, 16)
		key.custom_minimum_size.x = 16
		row.add_child(key)
		row.add_child(UiStyle.label(window.title_key))
		button.add_child(row)
		add_child(button)


func _get_key_text(action: StringName) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string((event as InputEventKey).physical_keycode)
	return ""
