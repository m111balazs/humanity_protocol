class_name SettingsPanel
extends VBoxContainer
## Nyelv, kijelző és hangerő. A változás azonnal érvényes, a panel elrejtésekor mentődik.

signal closed

const LABEL_WIDTH: float = 250.0
const CONTROL_WIDTH: float = 250.0

var _language := OptionButton.new()


func _ready() -> void:
	add_theme_constant_override(&"separation", 14)
	add_child(MenuUi.title("MENU_SETTINGS"))
	for locale: String in Settings.LOCALES:
		_language.add_item(Settings.LOCALES[locale])
		_language.set_item_metadata(-1, locale)
	_language.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_language.item_selected.connect(func(index: int) -> void: Settings.locale = _language.get_item_metadata(index))
	_add_row("SETTINGS_LANGUAGE", _language)
	_add_switch("SETTINGS_FULLSCREEN", &"fullscreen")
	_add_switch("SETTINGS_VSYNC", &"vsync")
	_add_slider("SETTINGS_MASTER_VOLUME", &"master_volume")
	_add_slider("SETTINGS_MUSIC_VOLUME", &"music_volume")
	_add_slider("SETTINGS_SFX_VOLUME", &"sfx_volume")
	add_child(MenuUi.item("MENU_BACK", closed.emit, 24))
	visibility_changed.connect(_on_visibility_changed)
	_refresh()


func focus_first() -> void:
	_language.grab_focus()


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_refresh()
	else:
		Settings.save()


## A nyelvet a főmenü sarkában is át lehet állítani.
func _refresh() -> void:
	_language.select(Settings.LOCALES.keys().find(Settings.locale))


func _add_row(text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	var name_label: Label = MenuUi.label(text)
	name_label.custom_minimum_size.x = LABEL_WIDTH
	row.add_child(name_label)
	control.custom_minimum_size.x = CONTROL_WIDTH
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(control)
	add_child(row)


func _add_switch(text: String, setting: StringName) -> void:
	var button := CheckButton.new()
	button.button_pressed = Settings.get(setting)
	button.toggled.connect(func(pressed: bool) -> void: Settings.set(setting, pressed))
	_add_row(text, button)


func _add_slider(text: String, setting: StringName) -> void:
	var slider := HSlider.new()
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = Settings.get(setting)
	slider.value_changed.connect(func(value: float) -> void: Settings.set(setting, value))
	_add_row(text, slider)
