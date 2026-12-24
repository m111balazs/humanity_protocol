class_name StatusBar
extends PanelContainer
## Felső sáv: készlet, energia, drónok, jelminőség és a játék sebessége.

const SPEEDS: Dictionary[String, float] = {"Szünet": 0.0, "1×": 1.0, "2×": 2.0, "4×": 4.0}
const SPEED_KEYS: Dictionary[String, Key] = {"Szünet": KEY_SPACE}

var _colony: Colony
var _stock_labels: Dictionary[int, Label] = {}
var _power_label: Label
var _drone_label: Label
var _snr_label: Label
var _snr_bar: ProgressBar
var _speed_buttons: Dictionary[float, Button] = {}
var _last_speed: float = 1.0


func setup(colony: Colony) -> void:
	_colony = colony
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 26)
	add_child(row)
	for kind: ResourceKind.Id in ResourceKind.Id.values():
		var stock: Label = UiStyle.label("", ResourceKind.COLORS[kind])
		stock.custom_minimum_size.x = 150
		stock.mouse_filter = Control.MOUSE_FILTER_PASS
		_stock_labels[kind] = stock
		row.add_child(stock)
	_power_label = UiStyle.label()
	_power_label.custom_minimum_size.x = 120
	row.add_child(_power_label)
	_drone_label = UiStyle.label()
	_drone_label.custom_minimum_size.x = 150
	row.add_child(_drone_label)
	_snr_label = UiStyle.label()
	_snr_label.custom_minimum_size.x = 80
	row.add_child(_snr_label)
	_snr_bar = ProgressBar.new()
	_snr_bar.max_value = 1.0
	_snr_bar.show_percentage = false
	_snr_bar.custom_minimum_size = Vector2(140, 14)
	_snr_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_snr_bar)
	var speeds := HBoxContainer.new()
	row.add_child(speeds)
	for text: String in SPEEDS:
		var speed: float = SPEEDS[text]
		var button: Button = UiStyle.button(text, _on_speed_pressed.bind(speed))
		button.toggle_mode = true
		if SPEED_KEYS.has(text):
			button.shortcut = UiStyle.shortcut(SPEED_KEYS[text])
		_speed_buttons[speed] = button
		speeds.add_child(button)
	_set_speed(1.0)
	_colony.stock_changed.connect(_refresh_stock)
	_colony.network_changed.connect(_refresh_network)
	SNRManager.snr_changed.connect(_on_snr_changed)
	_refresh_network()
	_on_snr_changed(SNRManager.snr)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _refresh_stock() -> void:
	for kind: ResourceKind.Id in _stock_labels:
		var stock: int = _colony.get_stock(kind)
		_stock_labels[kind].text = "%s %d / %d" % [ResourceKind.NAMES[kind], stock, _colony.storage_capacity]
		_stock_labels[kind].tooltip_text = "Bevétel: %d / perc" % roundi(_colony.get_income_per_minute(kind))


func _refresh_network() -> void:
	_refresh_stock()
	_power_label.text = "Energia %d / %d" % [_colony.power_used, _colony.power_supply]
	_drone_label.text = "Szabad drón %d / %d" % [maxi(_colony.get_free_drones(), 0), _colony.drones_total]


func _on_snr_changed(value: float) -> void:
	_snr_label.text = "Jel %d%%" % roundi(value * 100.0)
	_snr_bar.value = value
	_snr_bar.modulate = UiStyle.WARNING.lerp(Color.WHITE, smoothstep(0.3, 0.7, value))


## A szünet gomb kapcsoló: újra megnyomva az előző sebesség tér vissza.
func _on_speed_pressed(speed: float) -> void:
	if speed == 0.0 and Engine.time_scale == 0.0:
		_set_speed(_last_speed)
	else:
		_set_speed(speed)


func _set_speed(speed: float) -> void:
	if speed > 0.0:
		_last_speed = speed
	Engine.time_scale = speed
	for key: float in _speed_buttons:
		_speed_buttons[key].set_pressed_no_signal(key == speed)
