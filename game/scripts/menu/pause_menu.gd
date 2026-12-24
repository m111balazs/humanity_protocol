class_name PauseMenu
extends CanvasLayer
## Szünetmenü a városban. Az Esc nyitja, ha a térkép vagy egy panel nem használta el.

var _root := Control.new()
var _items := VBoxContainer.new()
var _resume_button: Button
var _settings_panel := SettingsPanel.new()
var _save_panel := SavePanel.new(SavePanel.Mode.SAVE)
var _load_panel := SavePanel.new(SavePanel.Mode.LOAD)


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.theme = MenuUi.create_theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.05, 0.72)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var margin := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 22)
	frame.add_child(margin)
	margin.add_child(_items)
	_items.custom_minimum_size.x = 380.0
	_items.add_child(MenuUi.title("PAUSE_TITLE"))
	_resume_button = MenuUi.item("PAUSE_RESUME", close)
	_items.add_child(_resume_button)
	_items.add_child(MenuUi.item("PAUSE_SAVE", _show_panel.bind(_save_panel)))
	_items.add_child(MenuUi.item("MENU_LOAD", _show_panel.bind(_load_panel)))
	_items.add_child(MenuUi.item("MENU_SETTINGS", _show_panel.bind(_settings_panel)))
	_items.add_child(MenuUi.item("PAUSE_TO_MENU", GameFlow.to_menu))
	for panel: Control in [_settings_panel, _save_panel, _load_panel]:
		panel.visible = false
		panel.connect(&"closed", _show_panel.bind(null))
		margin.add_child(panel)
	_root.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"cancel") or GameFlow.is_busy():
		return
	get_viewport().set_input_as_handled()
	if not _root.visible:
		open()
	elif _items.visible:
		close()
	else:
		_show_panel(null)


func open() -> void:
	get_tree().paused = true
	_root.visible = true
	_show_panel(null)


func close() -> void:
	_root.visible = false
	get_tree().paused = false


## Üres panelnél a fő lista látszik.
func _show_panel(panel: Control) -> void:
	_items.visible = panel == null
	for other: Control in [_settings_panel, _save_panel, _load_panel]:
		other.visible = other == panel
	if panel == null:
		_resume_button.grab_focus()
	else:
		panel.call(&"focus_first")
