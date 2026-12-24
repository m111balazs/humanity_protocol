class_name MissionPanel
extends HudPanel
## Bal oldali panel: a követett küldetés és a 4-es adása, az SNR szerint olvashatóan.

const WIDTH: float = 310.0

var _colony: Colony
var _quest_log: QuestLog
var _act: Label = UiStyle.label("", UiStyle.MUTED, 14)
var _goal: Label = UiStyle.paragraph(WIDTH, UiStyle.TEXT, 18)
var _hint: Label = UiStyle.paragraph(WIDTH, UiStyle.MUTED, 14)
var _progress := HBoxContainer.new()
var _progress_bar := ProgressBar.new()
var _progress_label: Label = UiStyle.label("", UiStyle.ACCENT, 14)
var _radio: Label = UiStyle.paragraph(WIDTH, UiStyle.AMBER)
var _machines_button: Button


func setup(colony: Colony, quest_log: QuestLog) -> void:
	_colony = colony
	_quest_log = quest_log
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size.y = 8
	_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress.add_child(_progress_bar)
	_progress.add_child(_progress_label)
	_machines_button = UiStyle.button("", func() -> void:
		_colony.set_machines_enabled(not _colony.has_running_machines()))
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 8)
	add_child(column)
	for child: Control in [_act, _goal, _progress, _hint, HSeparator.new(),
			UiStyle.label("HUD_TRANSMISSION", UiStyle.MUTED, 14), _radio, _machines_button]:
		column.add_child(child)
	_quest_log.tracked_changed.connect(_refresh)
	_colony.network_changed.connect(_refresh)
	SNRManager.snr_changed.connect(func(_value: float) -> void: _refresh())
	_refresh()


func _process(_delta: float) -> void:
	var quest: Quest = _quest_log.tracked
	if quest == null:
		return
	var progress: int = _quest_log.get_progress(quest)
	_progress_bar.max_value = quest.target
	_progress_bar.value = progress
	_progress_label.text = "%d / %d" % [progress, quest.target]


func _refresh() -> void:
	var quest: Quest = _quest_log.tracked
	_act.text = "HUD_ACT_%d" % GameState.active_act
	for control: Control in [_goal, _hint, _progress]:
		control.visible = quest != null
	if quest != null:
		_goal.text = quest.get_title()
		_hint.text = quest.get_hint()
	_radio.text = Transmission.get_text_key(_colony.count_buildings(BuildingType.Id.RELAY, true), SNRManager.snr)
	_machines_button.visible = _colony.buildings.any(func(building: Building) -> bool:
		return building.type.noise > 0.0 and building.is_finished())
	_machines_button.text = "HUD_STOP_MACHINES" if _colony.has_running_machines() else "HUD_START_MACHINES"
	reset_size()
