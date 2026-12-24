class_name MissionPanel
extends PanelContainer
## Bal oldali panel: az aktuális cél és a 4-es adása, az SNR szerint olvashatóan.

const WIDTH: float = 330.0

var _colony: Colony
var _objectives: Objectives
var _act: Label
var _goal: Label
var _hint: Label
var _progress: Label
var _radio: Label
var _machines_button: Button


func setup(colony: Colony, objectives: Objectives) -> void:
	_colony = colony
	_objectives = objectives
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 8)
	add_child(column)
	_act = UiStyle.label("", UiStyle.MUTED, 14)
	column.add_child(_act)
	_goal = UiStyle.paragraph(WIDTH, UiStyle.TEXT, 18)
	column.add_child(_goal)
	_progress = UiStyle.label("", UiStyle.ACCENT)
	column.add_child(_progress)
	_hint = UiStyle.paragraph(WIDTH, UiStyle.MUTED, 14)
	column.add_child(_hint)
	column.add_child(HSeparator.new())
	column.add_child(UiStyle.label("Vett adás", UiStyle.MUTED, 14))
	_radio = UiStyle.paragraph(WIDTH, UiStyle.ACCENT)
	column.add_child(_radio)
	_machines_button = UiStyle.button("", func() -> void:
		_colony.set_machines_enabled(not _colony.has_running_machines()))
	column.add_child(_machines_button)
	_objectives.objective_changed.connect(_refresh)
	_colony.network_changed.connect(_refresh)
	SNRManager.snr_changed.connect(func(_value: float) -> void: _refresh())
	_refresh()


func _process(_delta: float) -> void:
	_progress.text = _objectives.get_progress_text()
	_progress.visible = _progress.text != ""


func _refresh() -> void:
	_act.text = "I. felvonás · Vörös lapály" if GameState.active_act == 1 else "II. felvonás · Vörös lapály"
	_goal.text = Objectives.TITLES[_objectives.step]
	_hint.text = Objectives.HINTS[_objectives.step]
	_hint.visible = _hint.text != ""
	_radio.text = Transmission.get_text(_colony.count_buildings(BuildingType.Id.RELAY, true), SNRManager.snr)
	_machines_button.visible = _colony.buildings.any(func(building: Building) -> bool:
		return building.type.noise > 0.0 and building.is_finished())
	_machines_button.text = "Zajos gépek leállítása" if _colony.has_running_machines() else "Gépek újraindítása"
