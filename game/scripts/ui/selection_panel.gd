class_name SelectionPanel
extends PanelContainer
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
var _refresh_timer: float = 0.0


func setup(colony: Colony) -> void:
	_colony = colony
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 10)
	add_child(column)
	_title = UiStyle.label("", UiStyle.ACCENT, 20)
	column.add_child(_title)
	_body = UiStyle.paragraph(WIDTH)
	column.add_child(_body)
	_drone_row = HBoxContainer.new()
	column.add_child(_drone_row)
	_remove_button = UiStyle.button(" − ", func() -> void: _colony.assign_drones(_deposit, -1))
	_drone_row.add_child(_remove_button)
	_drone_label = UiStyle.label()
	_drone_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_drone_row.add_child(_drone_label)
	_add_button = UiStyle.button(" + ", func() -> void: _colony.assign_drones(_deposit, 1))
	_drone_row.add_child(_add_button)
	_toggle_button = UiStyle.button("", func() -> void: _colony.set_enabled(_building, not _building.enabled))
	column.add_child(_toggle_button)
	_demolish_button = UiStyle.button("", func() -> void: _colony.demolish(_building))
	column.add_child(_demolish_button)
	_colony.network_changed.connect(_refresh)
	_colony.building_added.connect(_on_building_added)
	_colony.building_removed.connect(_on_building_removed)
	_refresh()


func show_selection(building: Building, deposit: Deposit) -> void:
	_building = building
	_deposit = deposit
	_refresh()


func _process(delta: float) -> void:
	_refresh_timer += delta
	if visible and _refresh_timer >= REFRESH_TIME:
		_refresh_timer = 0.0
		_refresh()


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
		_title.text = _deposit.display_name
		lines.append("%s: %d maradt" % [ResourceKind.NAMES[_deposit.resource], _deposit.amount])
		lines.append("Távolság: %d m" % roundi(_deposit.position.length()))
		if _building != null:
			lines.append("Bányafej: " + _get_status())
		else:
			lines.append("Kézi gyűjtés: lassú, de csendes. A bányafej gyorsabb és zajos.")
	else:
		_title.text = _building.type.display_name
		lines.append(_building.type.description)
		lines.append("Állapot: " + _get_status())
	_body.text = "\n".join(lines)
	_drone_row.visible = _deposit != null
	if _deposit != null:
		_drone_label.text = "Drónok: %d" % _deposit.assigned_drones
		_add_button.disabled = _colony.get_free_drones() <= 0
		_remove_button.disabled = _deposit.assigned_drones == 0
	_toggle_button.visible = _building != null and _building.can_toggle()
	_demolish_button.visible = _building != null and _building != _colony.core
	if _building != null:
		_toggle_button.text = "Kikapcsolás" if _building.enabled else "Bekapcsolás"
		_demolish_button.text = "Bontás (az ár fele visszajár)"


func _get_status() -> String:
	if not _building.is_finished():
		return "Épül, %d%%" % floori(_building.progress * 100.0)
	return _building.status
