class_name BuildBar
extends PanelContainer
## Alsó sáv: az építhető épületek az árukkal.

signal build_requested(id: BuildingType.Id)

var _colony: Colony
var _buttons: Dictionary[int, Button] = {}
var _hint: Label


func setup(colony: Colony) -> void:
	_colony = colony
	var column := VBoxContainer.new()
	add_child(column)
	_hint = UiStyle.label("", UiStyle.MUTED, 14)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_hint)
	var row := HBoxContainer.new()
	column.add_child(row)
	for i: int in BuildingCatalog.BUILD_MENU.size():
		var id: BuildingType.Id = BuildingCatalog.BUILD_MENU[i]
		var button: Button = UiStyle.button("", build_requested.emit.bind(id))
		button.shortcut = UiStyle.shortcut((KEY_1 + i) as Key)
		button.shortcut_in_tooltip = false
		button.custom_minimum_size.x = 148
		button.add_theme_font_size_override(&"font_size", 14)
		_buttons[id] = button
		row.add_child(button)
	_colony.stock_changed.connect(_refresh)
	_colony.network_changed.connect(_refresh)
	set_hint("")
	_refresh()


func set_hint(text: String) -> void:
	_hint.text = text if text != "" else "WASD: mozgás · Q/E: forgatás · Görgő: zoom · M: makró térkép · 1–7: építés · Szóköz: szünet"


func _refresh() -> void:
	for i: int in BuildingCatalog.BUILD_MENU.size():
		var type: BuildingType = BuildingCatalog.get_type(BuildingCatalog.BUILD_MENU[i])
		var button: Button = _buttons[type.id]
		var cost: Dictionary[int, int] = _colony.get_cost(type)
		button.disabled = not _colony.can_afford(type)
		button.text = "%d  %s\n%s" % [i + 1, type.display_name, _short_cost(cost)]
		button.tooltip_text = _describe(type, cost)


func _short_cost(cost: Dictionary[int, int]) -> String:
	var parts: PackedStringArray = []
	for kind: int in cost:
		parts.append("%d %s" % [cost[kind], ResourceKind.NAMES[kind].left(1)])
	return " + ".join(parts)


func _describe(type: BuildingType, cost: Dictionary[int, int]) -> String:
	var lines: PackedStringArray = [type.description, "Ár: " + UiStyle.cost_text(cost)]
	if type.power_output > 0:
		lines.append("Energia: +%d" % type.power_output)
	if type.power_use > 0:
		lines.append("Energiaigény: %d" % type.power_use)
	if type.drones_provided > 0:
		lines.append("Drónok: +%d" % type.drones_provided)
	if type.storage_bonus > 0:
		lines.append("Tárhely: +%d" % type.storage_bonus)
	if type.noise > 0.0:
		lines.append("Zaj: +%d%%" % roundi(type.noise * 100.0))
	elif type.noise < 0.0:
		lines.append("Gépzaj: %d%%" % roundi(type.noise * 100.0))
	return "\n".join(lines)
