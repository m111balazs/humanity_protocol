class_name BuildTooltip
extends HudPanel
## Egy épület magyarázata az építési gomb fölött. Gyorsan, animálva jelenik meg.

const WIDTH: float = 300.0
const GAP: float = 8.0

var _colony: Colony
var _type: BuildingType
var _title: Label = UiStyle.heading()
var _description: Label = UiStyle.paragraph(WIDTH, UiStyle.TEXT, 15)
var _cost := HBoxContainer.new()
var _stats: Label = UiStyle.label("", UiStyle.MUTED, 15)


func setup(colony: Colony) -> void:
	_colony = colony
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 8)
	add_child(column)
	for child: Control in [_title, _description, _cost, _stats]:
		column.add_child(child)


func show_for(type: BuildingType, anchor: Rect2) -> void:
	_type = type
	_refresh()
	visible = true
	# Az autowrap magassága csak elrendezés után ismert.
	modulate.a = 0.0
	await get_tree().process_frame
	if _type != type:
		return
	reset_size()
	position = Vector2(anchor.get_center().x - size.x * 0.5, anchor.position.y - size.y - GAP)
	UiStyle.animate_in(self, 0.14)


func hide_for(type: BuildingType) -> void:
	if _type == type:
		_type = null
		visible = false


func _refresh() -> void:
	if _type == null:
		return
	_title.text = _type.get_display_name()
	_description.text = _type.get_description()
	UiStyle.fill_cost_row(_cost, _colony.get_cost(_type), _colony, 20.0)
	var lines: PackedStringArray = [tr("HUD_BUILD_TIME") % roundi(_type.build_time)]
	if _type.power_output > 0:
		lines.append(tr("HUD_POWER_OUTPUT") % _type.power_output)
	if _type.power_use > 0:
		lines.append(tr("HUD_POWER_USE") % _type.power_use)
	if _type.drones_provided > 0:
		lines.append(tr("HUD_DRONES_PROVIDED") % _type.drones_provided)
	if _type.storage_bonus > 0:
		lines.append(tr("HUD_STORAGE_BONUS") % _type.storage_bonus)
	if _type.noise > 0.0:
		lines.append(tr("HUD_NOISE") % roundi(_type.noise * 100.0))
	elif _type.noise < 0.0:
		lines.append(tr("HUD_NOISE_FILTER") % roundi(_type.noise * 100.0))
	_stats.text = "\n".join(lines)
