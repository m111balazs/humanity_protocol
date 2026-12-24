class_name StatusBar
extends HudPanel
## Felső sáv: városszint, készlet, energia, drónok, jelminőség és a játék sebessége.

signal city_requested

var _colony: Colony
var _speed: GameSpeed
var _city_button: Button
var _city_bar: ProgressBar
var _stock_labels: Dictionary[int, Label] = {}
var _stock_cells: Dictionary[int, Control] = {}
var _power_label: Label
var _power_cell: Control
var _drone_label: Label
var _drone_cell: Control
var _snr_label: Label
var _snr_cell: Control
var _snr_bar: ProgressBar
var _pause_button: Button
var _speed_buttons: Dictionary[float, Button] = {}


func setup(colony: Colony, speed: GameSpeed) -> void:
	_colony = colony
	_speed = speed
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 22)
	add_child(row)
	var city := VBoxContainer.new()
	city.add_theme_constant_override(&"separation", 4)
	row.add_child(city)
	_city_button = UiStyle.button("", city_requested.emit)
	_city_button.flat = true
	_city_button.icon = load("res://ui/icons/city.svg")
	_city_button.expand_icon = true
	_city_button.custom_minimum_size = Vector2(170, 30)
	_city_button.add_theme_color_override(&"font_color", UiStyle.AMBER)
	city.add_child(_city_button)
	_city_bar = _create_bar(170, 6)
	city.add_child(_city_bar)
	for kind: ResourceKind.Id in ResourceKind.Id.values():
		_stock_labels[kind] = UiStyle.label("", ResourceKind.COLORS[kind], 18)
		_stock_cells[kind] = _add_cell(row, ResourceKind.get_icon(kind), _stock_labels[kind], 86)
	_power_label = UiStyle.label("", UiStyle.AMBER, 18)
	_power_cell = _add_cell(row, load("res://ui/icons/power.svg"), _power_label, 62)
	_drone_label = UiStyle.label("", UiStyle.TEXT, 18)
	_drone_cell = _add_cell(row, load("res://ui/icons/drone.svg"), _drone_label, 62)
	_snr_label = UiStyle.label("", UiStyle.ACCENT, 18)
	_snr_cell = _add_cell(row, load("res://ui/icons/signal.svg"), _snr_label, 48)
	_snr_bar = _create_bar(120, 12)
	_snr_bar.max_value = 1.0
	_snr_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_snr_bar)
	var speeds := HBoxContainer.new()
	speeds.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(speeds)
	_pause_button = UiStyle.button("HUD_PAUSE", func() -> void: _speed.set_paused(not _speed.paused))
	_pause_button.toggle_mode = true
	speeds.add_child(_pause_button)
	for value: float in GameSpeed.SPEEDS:
		var button: Button = UiStyle.button("%dx" % int(value), _speed.set_speed.bind(value))
		button.toggle_mode = true
		_speed_buttons[value] = button
		speeds.add_child(button)
	_colony.stock_changed.connect(_refresh)
	_colony.network_changed.connect(_refresh)
	_colony.city.xp_changed.connect(_refresh)
	_speed.changed.connect(_refresh_speed)
	SNRManager.snr_changed.connect(func(_value: float) -> void: _refresh())
	_refresh()
	_refresh_speed()


func _refresh() -> void:
	var city: CityProgress = _colony.city
	_city_button.text = tr("HUD_CITY_LEVEL") % city.level
	_city_bar.max_value = city.get_xp_to_next()
	_city_bar.value = city.xp
	for kind: ResourceKind.Id in _stock_labels:
		var stock: int = _colony.get_stock(kind)
		_stock_labels[kind].text = "%d/%d" % [stock, _colony.storage_capacity]
		_stock_cells[kind].tooltip_text = tr("HUD_STOCK_TOOLTIP") % [ResourceKind.get_display_name(kind),
			stock, _colony.storage_capacity, roundi(_colony.get_income_per_minute(kind))]
	_power_label.text = "%d/%d" % [_colony.power_used, _colony.power_supply]
	_power_cell.tooltip_text = tr("HUD_ENERGY_TOOLTIP")
	_drone_label.text = "%d/%d" % [maxi(_colony.get_free_drones(), 0), _colony.drones_total]
	_drone_cell.tooltip_text = tr("HUD_DRONES_TOOLTIP")
	var snr: float = SNRManager.snr
	_snr_label.text = "%d%%" % roundi(snr * 100.0)
	_snr_cell.tooltip_text = tr("HUD_SIGNAL_TOOLTIP")
	_snr_bar.value = snr
	_snr_bar.modulate = UiStyle.WARNING.lerp(Color.WHITE, smoothstep(0.3, 0.7, snr))


func _refresh_speed() -> void:
	_pause_button.set_pressed_no_signal(_speed.paused)
	for value: float in _speed_buttons:
		_speed_buttons[value].set_pressed_no_signal(not _speed.paused and value == _speed.speed)


func _add_cell(row: HBoxContainer, texture: Texture2D, value: Label, width: float) -> Control:
	var cell := HBoxContainer.new()
	cell.mouse_filter = Control.MOUSE_FILTER_STOP
	cell.add_child(UiStyle.icon(texture, 26))
	value.custom_minimum_size.x = width
	value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cell.add_child(value)
	row.add_child(cell)
	return cell


func _create_bar(width: float, height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, height)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bar
