class_name Hud
extends CanvasLayer
## A makró térkép kezelőfelülete. Csak jelzésekkel és a Colony műveleteivel dolgozik.

const MARGIN: int = 14
const TOP_BAR_SPACE: int = 94

var status_bar := StatusBar.new()
var mission_panel := MissionPanel.new()
var selection_panel := SelectionPanel.new()
var build_bar := BuildBar.new()

var _root := Control.new()
var _ending: PanelContainer


func setup(colony: Colony, objectives: Objectives) -> void:
	_root.theme = UiStyle.create_theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	status_bar.setup(colony)
	mission_panel.setup(colony, objectives)
	selection_panel.setup(colony)
	build_bar.setup(colony)
	_place(status_bar, Control.PRESET_CENTER_TOP)
	_place(mission_panel, Control.PRESET_TOP_LEFT, TOP_BAR_SPACE)
	_place(selection_panel, Control.PRESET_TOP_RIGHT, TOP_BAR_SPACE)
	_place(build_bar, Control.PRESET_CENTER_BOTTOM)
	objectives.completed.connect(_show_ending)


func _place(panel: Control, preset: Control.LayoutPreset, top: int = MARGIN) -> void:
	_root.add_child(panel)
	panel.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, MARGIN)
	if top != MARGIN:
		panel.offset_top = top
		panel.offset_bottom = top
	match preset:
		Control.PRESET_CENTER_TOP:
			panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
		Control.PRESET_TOP_RIGHT:
			panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		Control.PRESET_CENTER_BOTTOM:
			panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
			panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		Control.PRESET_CENTER:
			panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
			panel.grow_vertical = Control.GROW_DIRECTION_BOTH


func _show_ending() -> void:
	_ending = PanelContainer.new()
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	_ending.add_child(column)
	column.add_child(UiStyle.label("Tiszta jel", UiStyle.ACCENT, 26))
	var text: Label = UiStyle.paragraph(460.0, UiStyle.TEXT, 18)
	text.text = "„Itt Négyes. Az ajtó zárva. Tizenkettő még odabent van.”\n\nCsomópont: 442-B. Identitás: hiányos. Új kapcsolat keresése…"
	column.add_child(text)
	column.add_child(UiStyle.button("Építkezés folytatása", _ending.queue_free))
	_place(_ending, Control.PRESET_CENTER)
