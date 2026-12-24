class_name GameWindow
extends HudPanel
## Középre nyíló ablak címmel és bezárógombbal. Egyszerre egy van nyitva, a Hud kezeli.

signal close_requested

const WIDTH: float = 640.0

var title_key: String
var action: StringName
var icon_texture: Texture2D

var _content := VBoxContainer.new()


func _init(p_title_key: String, p_action: StringName, p_icon: Texture2D = null) -> void:
	title_key = p_title_key
	action = p_action
	icon_texture = p_icon
	visible = false
	custom_minimum_size.x = WIDTH
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 12)
	add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title: Label = UiStyle.heading(title_key, UiStyle.ACCENT, 24)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(UiStyle.button(" X ", close_requested.emit))
	column.add_child(HSeparator.new())
	_content.add_theme_constant_override(&"separation", 10)
	column.add_child(_content)


func open() -> void:
	_refresh()
	visible = true
	reset_size()
	UiStyle.animate_in(self)


func close() -> void:
	visible = false


func refresh_if_open() -> void:
	if visible:
		_refresh()
