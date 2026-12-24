class_name BuildBar
extends HudPanel
## Alsó sáv: az építhető épületek ikonnal és az árukkal.

signal build_requested(id: BuildingType.Id)
signal building_hovered(type: BuildingType, anchor: Rect2)
signal building_unhovered(type: BuildingType)

## Ennyi ideig kell az egérnek a gombon állnia, hogy a magyarázat ne villogjon átsuhanáskor.
const HOVER_DELAY: float = 0.12

var _colony: Colony
var _buttons: Dictionary[int, Button] = {}
var _names: Dictionary[int, Label] = {}
var _costs: Dictionary[int, HBoxContainer] = {}
var _hint: Label
var _hint_key: String = ""
var _hover_timer := Timer.new()
var _hovered: BuildingType


func setup(colony: Colony) -> void:
	_colony = colony
	_hover_timer.one_shot = true
	_hover_timer.ignore_time_scale = true
	_hover_timer.timeout.connect(_on_hover_timeout)
	add_child(_hover_timer)
	var column := VBoxContainer.new()
	add_child(column)
	_hint = UiStyle.label("", UiStyle.MUTED, 14)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_hint)
	var row := HBoxContainer.new()
	column.add_child(row)
	for i: int in BuildingCatalog.BUILD_MENU.size():
		row.add_child(_create_button(BuildingCatalog.get_type(BuildingCatalog.BUILD_MENU[i]), i + 1))
	_colony.stock_changed.connect(_refresh)
	_colony.network_changed.connect(_refresh)
	_refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	var index: int = key.physical_keycode - KEY_1
	if key.pressed and not key.echo and index >= 0 and index < BuildingCatalog.BUILD_MENU.size():
		var id: BuildingType.Id = BuildingCatalog.BUILD_MENU[index]
		if not _buttons[id].disabled:
			build_requested.emit(id)
		get_viewport().set_input_as_handled()


## Fordítási kulcs, vagy üres az alapszöveghez.
func set_hint(key: String) -> void:
	_hint_key = key
	_hint.text = key if key != "" else "HUD_CONTROLS"
	_hint.add_theme_color_override(&"font_color", UiStyle.WARNING if key.begins_with("HUD_ERROR_") else UiStyle.MUTED)


func _create_button(type: BuildingType, number: int) -> Button:
	var button: Button = UiStyle.button("", build_requested.emit.bind(type.id))
	button.custom_minimum_size = Vector2(134, 96)
	button.mouse_entered.connect(_on_mouse_entered.bind(type))
	button.mouse_exited.connect(_on_mouse_exited.bind(type))
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 3)
	button.add_child(column)
	var icon: TextureRect = UiStyle.icon(type.get_icon(), 34)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(icon)
	var title: Label = UiStyle.label("", UiStyle.TEXT, 14)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var cost := HBoxContainer.new()
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(cost)
	var key_label: Label = UiStyle.heading(str(number), UiStyle.AMBER, 14)
	key_label.position = Vector2(10, 5)
	button.add_child(key_label)
	_buttons[type.id] = button
	_names[type.id] = title
	_costs[type.id] = cost
	return button


func _on_mouse_entered(type: BuildingType) -> void:
	_hovered = type
	_hover_timer.start(HOVER_DELAY)


func _on_mouse_exited(type: BuildingType) -> void:
	if _hovered == type:
		_hovered = null
	building_unhovered.emit(type)


func _on_hover_timeout() -> void:
	if _hovered != null:
		# A magyarázat a sáv fölé kerül, a gomb közepéhez igazítva.
		var anchor: Rect2 = _buttons[_hovered.id].get_global_rect()
		anchor.position.y = global_position.y
		building_hovered.emit(_hovered, anchor)


func _refresh() -> void:
	set_hint(_hint_key)
	for id: BuildingType.Id in _buttons:
		var type: BuildingType = BuildingCatalog.get_type(id)
		var affordable: bool = _colony.can_afford(type)
		_buttons[id].disabled = not affordable
		_buttons[id].get_child(0).modulate.a = 1.0 if affordable else 0.55
		_names[id].text = type.get_display_name()
		UiStyle.fill_cost_row(_costs[id], _colony.get_cost(type), _colony)
