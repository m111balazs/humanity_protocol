class_name Hud
extends CanvasLayer
## A makró térkép kezelőfelülete. Csak jelzésekkel és a Colony műveleteivel dolgozik.

const MARGIN: int = 14
const TOP_BAR_SPACE: int = 104

var status_bar := StatusBar.new()
var mission_panel := MissionPanel.new()
var selection_panel := SelectionPanel.new()
var build_bar := BuildBar.new()
var dialogue := DialogueBox.new()
var toasts := ToastStack.new()

var _root := Control.new()
var _build_tooltip := BuildTooltip.new()
var _window_bar := WindowBar.new()
var _windows: Array[GameWindow] = []
var _open_window: GameWindow


func setup(colony: Colony, quest_log: QuestLog, speed: GameSpeed) -> void:
	_root.theme = UiStyle.create_theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var city_window := CityWindow.new(colony.city)
	_windows = [QuestWindow.new(quest_log), InventoryWindow.new(colony), SkillWindow.new(colony.skills), city_window, TipsWindow.new()]
	status_bar.setup(colony, speed)
	mission_panel.setup(colony, quest_log)
	selection_panel.setup(colony)
	build_bar.setup(colony)
	_build_tooltip.setup(colony)
	_window_bar.setup(_windows)
	_place(status_bar, Control.PRESET_CENTER_TOP)
	_place(mission_panel, Control.PRESET_TOP_LEFT, TOP_BAR_SPACE)
	_place(selection_panel, Control.PRESET_TOP_RIGHT, TOP_BAR_SPACE)
	_place(build_bar, Control.PRESET_CENTER_BOTTOM)
	_place(_window_bar, Control.PRESET_BOTTOM_RIGHT)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(toasts, Control.PRESET_BOTTOM_LEFT)
	for window: GameWindow in _windows:
		_place(window, Control.PRESET_CENTER)
		window.close_requested.connect(close_window)
	_root.add_child(_build_tooltip)
	_place(dialogue, Control.PRESET_CENTER_BOTTOM)
	status_bar.city_requested.connect(toggle_window.bind(city_window))
	_window_bar.window_requested.connect(toggle_window)
	build_bar.building_hovered.connect(_build_tooltip.show_for)
	build_bar.building_unhovered.connect(_build_tooltip.hide_for)
	dialogue.opened.connect(_on_dialogue_opened)
	dialogue.finished.connect(_set_controls_visible.bind(true))


func _unhandled_input(event: InputEvent) -> void:
	if dialogue.is_open():
		return
	for window: GameWindow in _windows:
		if event.is_action_pressed(window.action, false, true):
			toggle_window(window)
			get_viewport().set_input_as_handled()
			return
	if _open_window != null and event.is_action_pressed(&"cancel"):
		close_window()
		get_viewport().set_input_as_handled()


func toggle_window(window: GameWindow) -> void:
	var was_open: bool = window == _open_window
	close_window()
	if not was_open:
		_open_window = window
		window.open()


func close_window() -> void:
	if _open_window != null:
		_open_window.close()
		_open_window = null


func _on_dialogue_opened() -> void:
	close_window()
	_set_controls_visible(false)


## Dialógus közben csak a beszélgetés és a felső sáv látszik.
func _set_controls_visible(controls_visible: bool) -> void:
	build_bar.visible = controls_visible
	_window_bar.visible = controls_visible


func _place(panel: Control, preset: Control.LayoutPreset, top: int = MARGIN) -> void:
	_root.add_child(panel)
	panel.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, MARGIN)
	if top != MARGIN:
		panel.offset_top = top
		panel.offset_bottom = top
	if preset in [Control.PRESET_CENTER_TOP, Control.PRESET_CENTER_BOTTOM, Control.PRESET_CENTER]:
		panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	elif preset in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT]:
		panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	if preset in [Control.PRESET_CENTER_BOTTOM, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_BOTTOM_LEFT]:
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	elif preset == Control.PRESET_CENTER:
		panel.grow_vertical = Control.GROW_DIRECTION_BOTH
