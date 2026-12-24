extends Node3D
## Indítóképernyő és főmenü. A logó feketén rajzolódik fel, majd a menübe úszik,
## mögötte kivilágosodik az élő háttér.

const MARGIN: float = 90.0
const LOGO_MENU_SCALE: float = 0.62
const LOGO_DRAW_TIME: float = 2.4
const LOGO_HOLD_TIME: float = 1.1
const LOGO_MOVE_TIME: float = 1.6
const PULSE_TIME: float = 7.0
const PULSE_SPEED: float = 26.0
const MUSIC_VOLUME: float = -5.0

var _stage := PlainsStage.new()
var _camera := Camera3D.new()
var _time: float = 0.0
var _root := Control.new()
var _shade := TextureRect.new()
var _menu := Control.new()
var _items := VBoxContainer.new()
var _panel_frame := PanelContainer.new()
var _settings_panel := SettingsPanel.new()
var _load_panel := SavePanel.new(SavePanel.Mode.LOAD)
var _language_buttons: Dictionary[String, Button] = {}
var _black := ColorRect.new()
var _logo := LogoLockup.new()
var _splash: Tween


func _ready() -> void:
	add_child(_stage)
	# A háttérben halkabban fut a jel, hogy ne vonja el a figyelmet a menüről.
	_stage.network.set_shader_parameter(&"line_color", UiStyle.ACCENT.darkened(0.45))
	_create_fog()
	_camera.fov = 48.0
	_camera.far = 900.0
	add_child(_camera)
	_camera.make_current()
	_create_interface()
	_update_background(0.0)
	GameFlow.play_music(GameFlow.MENU_MUSIC, MUSIC_VOLUME)
	_root.resized.connect(_place_logo)
	if GameFlow.splash_shown:
		_finish_splash()
	else:
		GameFlow.splash_shown = true
		_play_splash()


func _process(delta: float) -> void:
	_time += delta
	_update_background(_time)
	for locale: String in _language_buttons:
		_language_buttons[locale].set_pressed_no_signal(locale == Settings.locale)


func _input(event: InputEvent) -> void:
	var is_press: bool = (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed()
	if _splash != null and is_press:
		get_viewport().set_input_as_handled()
		_finish_splash()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"cancel") and _panel_frame.visible:
		_show_panel(null)


#region Háttér

func _create_fog() -> void:
	for i: int in 5:
		var fog: MeshInstance3D = _stage.create_cloud(Vector2(130, 13), 0.3, 0.62)
		fog.position = Vector3(12 - i * 7, 4.0 + i * 0.5, -14 - i * 13)
		var material := fog.material_override as ShaderMaterial
		material.set_shader_parameter(&"noise_scale", Vector2(2.4, 0.7))
		material.set_shader_parameter(&"offset", Vector2(i * 0.31, i * 0.17))
		material.set_shader_parameter(&"drift", Vector2(0.006 + i * 0.002, 0.0))
		material.set_shader_parameter(&"near_fade", 14.0)
		material.set_shader_parameter(&"edge_fade", 0.45)
		add_child(fog)


## A kamera lassan leng, a reléből időnként jel fut végig a talajon.
func _update_background(time: float) -> void:
	_camera.position = Vector3(1.0 + sin(time * 0.07) * 1.6, 3.4 + sin(time * 0.11) * 0.25, 19.0 + cos(time * 0.05) * 1.2)
	_camera.look_at(Vector3(3.5 + sin(time * 0.05) * 1.2, 6.6, -30.0))
	var phase: float = fposmod(time, PULSE_TIME)
	_stage.network.set_shader_parameter(&"pulse_radius", phase * PULSE_SPEED)
	_stage.set_beacon(0.25 + 0.75 * exp(-phase * 1.6))

#endregion

#region Kezelőfelület

func _create_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_root.theme = MenuUi.create_theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_root)
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_menu)
	_create_shade()
	_items.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	_items.offset_left = MARGIN
	_items.offset_top = -95.0
	_items.custom_minimum_size.x = 360.0
	_menu.add_child(_items)
	if SaveManager.get_latest_slot() != "":
		_items.add_child(MenuUi.item("MENU_CONTINUE", func() -> void: GameFlow.load_game(SaveManager.get_latest_slot())))
	_items.add_child(MenuUi.item("MENU_NEW_GAME", GameFlow.new_game))
	_items.add_child(MenuUi.item("MENU_LOAD", _show_panel.bind(_load_panel)))
	_items.add_child(MenuUi.item("MENU_SETTINGS", _show_panel.bind(_settings_panel)))
	_items.add_child(MenuUi.item("MENU_QUIT", get_tree().quit))
	_create_panels()
	_create_language_row()
	_black.color = ProjectSettings.get_setting("application/boot_splash/bg_color")
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_black)
	_root.add_child(_logo)


## Balról sötétedő sáv, hogy a menü olvasható maradjon a háttér előtt.
func _create_shade() -> void:
	var texture := GradientTexture2D.new()
	texture.gradient = Gradient.new()
	texture.gradient.set_color(0, Color(0.04, 0.025, 0.06, 0.88))
	texture.gradient.set_color(1, Color(0.04, 0.025, 0.06, 0.0))
	_shade.texture = texture
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.anchor_right = 0.62
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu.add_child(_shade)


func _create_panels() -> void:
	_panel_frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_panel_frame.offset_left = -MARGIN
	_panel_frame.offset_right = -MARGIN
	_panel_frame.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel_frame.grow_vertical = Control.GROW_DIRECTION_BOTH
	_menu.add_child(_panel_frame)
	var margin := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 22)
	_panel_frame.add_child(margin)
	for panel: Control in [_settings_panel, _load_panel]:
		panel.visible = false
		panel.connect(&"closed", _show_panel.bind(null))
		margin.add_child(panel)
	_panel_frame.visible = false


func _create_language_row() -> void:
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.offset_left = MARGIN
	row.offset_bottom = -44.0
	_menu.add_child(row)
	for locale: String in Settings.LOCALES:
		var button: Button = MenuUi.item(Settings.LOCALES[locale], _set_locale.bind(locale), 20)
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.toggle_mode = true
		_language_buttons[locale] = button
		row.add_child(button)


func _set_locale(locale: String) -> void:
	Settings.locale = locale
	Settings.save()


func _show_panel(panel: Control) -> void:
	_panel_frame.visible = panel != null
	for other: Control in [_settings_panel, _load_panel]:
		other.visible = other == panel
	if panel == null:
		_focus_menu()
		return
	_panel_frame.reset_size()
	_panel_frame.modulate.a = 0.0
	create_tween().tween_property(_panel_frame, ^"modulate:a", 1.0, 0.18)
	panel.call(&"focus_first")


func _focus_menu() -> void:
	(_items.get_child(0) as Control).grab_focus()

#endregion

#region Indítóképernyő

func _play_splash() -> void:
	_menu.modulate.a = 0.0
	_logo.reveal = 0.0
	_place_logo()
	_splash = create_tween()
	_splash.tween_interval(0.4)
	_splash.tween_property(_logo, ^"reveal", 1.0, LOGO_DRAW_TIME)
	_splash.tween_interval(LOGO_HOLD_TIME)
	_splash.tween_property(_black, ^"modulate:a", 0.0, LOGO_MOVE_TIME).set_trans(Tween.TRANS_SINE)
	_splash.parallel().tween_property(_logo, ^"position", _get_menu_logo_position(), LOGO_MOVE_TIME).set_trans(Tween.TRANS_CUBIC)
	_splash.parallel().tween_property(_logo, ^"scale", Vector2.ONE * LOGO_MENU_SCALE, LOGO_MOVE_TIME).set_trans(Tween.TRANS_CUBIC)
	_splash.tween_property(_menu, ^"modulate:a", 1.0, 0.7)
	_splash.tween_callback(_finish_splash)


## A végállapot; átugráskor azonnal ide érkezik.
func _finish_splash() -> void:
	if _splash != null:
		_splash.kill()
		_splash = null
	_black.visible = false
	_menu.modulate.a = 1.0
	_logo.reveal = 1.0
	_place_logo()
	_focus_menu()


func _place_logo() -> void:
	if _splash != null or _black.visible:
		_logo.scale = Vector2.ONE
		_logo.position = (_root.size - LogoLockup.FULL_SIZE) * 0.5
	else:
		_logo.scale = Vector2.ONE * LOGO_MENU_SCALE
		_logo.position = _get_menu_logo_position()


func _get_menu_logo_position() -> Vector2:
	return Vector2(MARGIN, _root.size.y * 0.5 - 95.0 - LogoLockup.FULL_SIZE.y * LOGO_MENU_SCALE - 40.0)

#endregion
