class_name SelectionPanel
extends HudPanel
## Jobb oldali panel a kijelölt épülethez vagy lelőhelyhez.

const WIDTH: float = 290.0
const REFRESH_TIME: float = 0.2

var _colony: Colony
var _building: Building
var _deposit: Deposit
var _title: Label
var _body: Label
var _drone_row: HBoxContainer
var _drone_label: Label
var _add_button: Button
var _remove_button: Button
var _toggle_button: Button
var _demolish_button: Button


func setup(colony: Colony) -> void:
	_colony = colony
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 10)
	add_child(column)
	_title = UiStyle.heading()
	column.add_child(_title)
	_body = UiStyle.paragraph(WIDTH)
	column.add_child(_body)
	_drone_row = HBoxContainer.new()
	column.add_child(_drone_row)
	_remove_button = UiStyle.button(" - ", func() -> void: _colony.assign_drones(_deposit, -1))
	_drone_row.add_child(_remove_button)
	_drone_label = UiStyle.label()
	_drone_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_drone_row.add_child(_drone_label)
	_add_button = UiStyle.button(" + ", func() -> void: _colony.assign_drones(_deposit, 1))
	_drone_row.add_child(_add_button)
	_toggle_button = UiStyle.button("", func() -> void: _colony.set_enabled(_building, not _building.enabled))
	column.add_child(_toggle_button)
	_demolish_button = UiStyle.button("HUD_DEMOLISH", func() -> void: _colony.demolish(_building))
	column.add_child(_demolish_button)
	_colony.network_changed.connect(_refresh)
	_colony.building_added.connect(_on_building_added)
	_colony.building_removed.connect(_on_building_removed)
	var timer := Timer.new()
	timer.wait_time = REFRESH_TIME
	timer.autostart = true
	timer.timeout.connect(_refresh)
	add_child(timer)
	_refresh()


func has_selection() -> bool:
	return visible


func show_selection(building: Building, deposit: Deposit) -> void:
	_building = building
	_deposit = deposit
	_refresh()
	if visible:
		UiStyle.animate_in(self)


func _on_building_added(building: Building) -> void:
	if building.deposit != null and building.deposit == _deposit:
		_building = building
		_refresh()


func _on_building_removed(building: Building) -> void:
	if building == _building:
		_building = null
		_refresh()


func _refresh() -> void:
	visible = _building != null or _deposit != null
	if not visible:
		return
	var lines: PackedStringArray = []
	if _deposit != null:
		_title.text = tr(_deposit.name_key)
		lines.append(tr("HUD_REMAINING") % [ResourceKind.get_display_name(_deposit.resource), _deposit.amount])
		lines.append(tr("HUD_DISTANCE") % roundi(_deposit.position.length()))
		lines.append(tr("HUD_MINE_STATUS") % _get_status() if _building != null else tr("HUD_MANUAL_GATHER"))
	else:
		_title.text = _building.type.get_display_name()
		lines.append(_building.type.get_description())
		lines.append(tr("HUD_STATUS") % _get_status())
	_body.text = "\n".join(lines)
	_drone_row.visible = _deposit != null
	if _deposit != null:
		_drone_label.text = tr("HUD_DRONE_COUNT") % _deposit.assigned_drones
		_add_button.disabled = _colony.get_free_drones() <= 0
		_remove_button.disabled = _deposit.assigned_drones == 0
	_toggle_button.visible = _building != null and _building.can_toggle()
	_demolish_button.visible = _building != null and _building != _colony.core
	if _building != null:
		_toggle_button.text = "HUD_TURN_OFF" if _building.enabled else "HUD_TURN_ON"
	reset_size()


func _get_status() -> String:
	if not _building.is_finished():
		return tr("HUD_BUILDING_LEFT") % ceili(_building.get_remaining_time())
	return tr(_building.status)
