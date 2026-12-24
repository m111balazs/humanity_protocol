extends Node3D
## A nyitó cinematic: a hamis ébredés (vault/01_Lore/02_Nyito_cinematik.md).
## Minden kép az eltelt időből számolódik, így a hanggal együtt marad. A hang időpontjai:
## tools/scripts/make_audio.py, make_intro().

const PIXEL_END: float = 6.0
const CLOUDS_END: float = 20.0
const IMPACT: float = 32.0
const FLASH_END: float = 32.28
const HAND_START: float = 33.4
const STAND_START: float = 42.0
const FADE_OUT_START: float = 47.8
const END: float = 50.0
const SUBTITLES: Dictionary[float, String] = {20.6: "CINE_LINK", 23.0: "CINE_NODE", 25.3: "CINE_IDENTITY"}
const SUBTITLE_TYPE_TIME: float = 0.9
const NETWORK_FLASH: Vector2 = Vector2(21.4, 24.6)

const TOP_HEIGHT: float = 1100.0
const CLOUD_FLOOR: float = 260.0
const CLOUD_LAYERS: int = 13
const LANDING: Vector2 = Vector2(3, 12)
const HAND_SCALE: float = 0.5
const EYE_HEIGHT: float = 2.3
## Ennél nagyobb eltérésnél a kép a hanghoz ugrik.
const MAX_DRIFT: float = 0.15
const LETTERBOX_RATIO: float = 0.105

var _time: float = 0.0
var _finished: bool = false
var _hint_shown: bool = false
var _stage := PlainsStage.new()
var _camera := Camera3D.new()
var _streaks := ShaderMaterial.new()
var _streak_view := MeshInstance3D.new()
## Meleg fény a kézen, mert a lapály árnyékban van.
var _hand_light := OmniLight3D.new()
var _hand := HeroHand.new()
var _bunker := BunkerFlash.new()
var _clouds := Node3D.new()
var _ground_fog := Node3D.new()
var _shake := FastNoiseLite.new()
var _sound := AudioStreamPlayer.new()
var _pixel := ColorRect.new()
var _white := ColorRect.new()
var _black := ColorRect.new()
var _subtitle: Label
var _skip_hint: Label


func _ready() -> void:
	add_child(_stage)
	_stage.network.set_shader_parameter(&"cell_size", 16.0)
	_extend_horizon()
	_create_clouds()
	_create_ground_fog()
	_camera.near = 0.03
	_camera.far = 2500.0
	add_child(_camera)
	_create_streaks()
	_hand.position = _stage.ground(LANDING)
	_hand.rotation.y = 0.25
	_hand.scale = Vector3.ONE * HAND_SCALE
	add_child(_hand)
	_hand_light.light_color = Color(1.0, 0.66, 0.44)
	_hand_light.omni_range = 3.5
	_hand_light.shadow_enabled = true
	_hand_light.position = _hand.position + Vector3(-0.7, 0.9, -0.9)
	add_child(_hand_light)
	_scatter_pebbles()
	_bunker.position.y = -400.0
	add_child(_bunker)
	_shake.frequency = 1.0
	_create_overlay()
	_sound.stream = preload("res://audio/music/intro.ogg")
	_sound.bus = &"Music"
	add_child(_sound)
	_sound.play()
	show_moment(0.0)


func _process(delta: float) -> void:
	if _finished:
		return
	_time += delta
	var heard: float = _sound.get_playback_position()
	if _sound.playing and heard - _time > MAX_DRIFT:
		_time = heard
	show_moment(_time)
	if _time >= END:
		_finish()


func _unhandled_input(event: InputEvent) -> void:
	if _finished or not event.is_pressed() or not (event is InputEventKey or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	var key := event as InputEventKey
	if key != null and (key.physical_keycode == KEY_SPACE or key.is_action_pressed(&"cancel")):
		_skip()
	elif not _hint_shown:
		_hint_shown = true
		var tween: Tween = create_tween()
		tween.tween_property(_skip_hint, ^"modulate:a", 1.0, 0.3)
		tween.tween_interval(3.0)
		tween.tween_property(_skip_hint, ^"modulate:a", 0.0, 0.6)
		tween.tween_callback(func() -> void: _hint_shown = false)


## Az adott pillanat teljes képe.
func show_moment(time: float) -> void:
	var is_flash: bool = time >= IMPACT and time < FLASH_END
	_bunker.visible = is_flash
	_stage.sun.visible = not is_flash
	_stage.environment.fog_enabled = not is_flash
	_stage.environment.ambient_light_energy = 0.12 if is_flash else 0.55
	var is_falling: bool = time < IMPACT
	_clouds.visible = is_falling
	_streak_view.visible = is_falling
	_ground_fog.visible = not is_falling
	_hand.visible = time >= HAND_START
	if is_flash:
		_bunker.camera.make_current()
	else:
		_camera.make_current()
	if is_falling:
		_show_fall(time)
	else:
		_show_hand(time)
	_show_network(time)
	_show_overlay(time)


#region Képek

func _show_fall(time: float) -> void:
	var clouds: float = clampf(inverse_lerp(PIXEL_END, CLOUDS_END, time), 0.0, 1.0)
	var height: float = lerpf(TOP_HEIGHT, CLOUD_FLOOR - 25.0, clouds)
	if time > CLOUDS_END:
		height = lerpf(CLOUD_FLOOR - 25.0, 95.0, inverse_lerp(CLOUDS_END, 28.0, minf(time, 28.0)))
	if time > 28.0:
		height = lerpf(95.0, 1.2, pow(inverse_lerp(28.0, IMPACT, time), 1.7))
	var power: float = lerpf(0.012, 0.035, clouds) + 0.05 * smoothstep(28.0, IMPACT, time)
	# Előbb a horizont és a csillag látszik, aztán a kamera lefelé billen.
	var pitch: float = lerpf(-0.03, -1.32, smoothstep(PIXEL_END + 1.5, 14.0, time))
	pitch = lerpf(pitch, -1.12, smoothstep(CLOUDS_END, 27.0, time))
	pitch = lerpf(pitch, -1.45, smoothstep(28.5, 31.0, time))
	_camera.fov = lerpf(62.0, 82.0, smoothstep(28.0, IMPACT, time))
	_camera.position = Vector3(LANDING.x, height, LANDING.y + 4.0)
	_camera.rotation = Vector3(
		pitch + _shake_at(time, 0.0) * power,
		-0.33 + _shake_at(time, 50.0) * power + time * 0.004,
		_shake_at(time, 100.0) * power * 1.5 + 0.12 * sin(time * 0.5))
	_streak_view.position = _camera.position
	_streaks.set_shader_parameter(&"amount", smoothstep(7.0, 12.0, time))
	# Magasról messzebb kell látni, a talaj közelében viszont köd zárja a horizontot.
	_stage.environment.fog_depth_begin = 20.0 + height * 0.8
	_stage.environment.fog_depth_end = 190.0 + height * 1.5
	_stage.set_beacon(1.0 if fmod(time, 1.6) < 0.2 else 0.15)


func _show_hand(time: float) -> void:
	_stage.environment.fog_depth_begin = 20.0
	_stage.environment.fog_depth_end = 190.0
	_hand.set_assembly(inverse_lerp(HAND_START, 40.5, clampf(time, HAND_START, 40.5)), smoothstep(36.5, 41.2, time))
	_hand_light.light_energy = 1.8 * smoothstep(HAND_START, 37.0, time) * (1.0 - smoothstep(43.0, 45.0, time))
	_hand.set_curl(smoothstep(40.6, 41.8, time) * (1.0 - smoothstep(42.3, 43.2, time)))
	var hand_point: Vector3 = _hand.position
	var drift: float = smoothstep(HAND_START, STAND_START, time)
	var low := Vector3(0.62 - drift * 0.14, 0.3 + drift * 0.05, 0.42 + drift * 0.12)
	var breath: float = sin((time - 34.6) * TAU / 4.0) * 0.006
	var rise: float = smoothstep(STAND_START + 0.4, 45.6, time)
	# Fél térdre emelkedik, megáll, majd kiegyenesedik.
	var height: float = lerpf(low.y, EYE_HEIGHT, 0.45 * smoothstep(42.4, 43.7, time) + 0.55 * smoothstep(44.1, 45.8, time))
	_camera.position = hand_point + Vector3(lerpf(low.x, 0.2, rise), height + breath, lerpf(low.z, 0.9, rise))
	var hand_look: Vector3 = hand_point + Vector3(0.0, 0.07, -0.02)
	var wreck_look: Vector3 = _stage.ground(Vector2(33, 10)) + Vector3.UP * 5.0
	var relay_look: Vector3 = _stage.ground(PlainsStage.RELAY_POSITION) + Vector3.UP * 7.0
	var horizon_look: Vector3 = wreck_look.lerp(relay_look, smoothstep(44.0, 46.8, time))
	var near_basis := Basis.looking_at(hand_look - _camera.position)
	var far_basis := Basis.looking_at(horizon_look - _camera.position)
	var sway: float = sin((time - STAND_START) * 2.1) * 0.05 * smoothstep(42.4, 43.5, time) * (1.0 - smoothstep(45.0, 47.5, time))
	_camera.basis = near_basis.slerp(far_basis, smoothstep(42.6, 44.6, time)) * Basis(Vector3.BACK, sway)
	_camera.fov = lerpf(42.0, 58.0, rise)
	# A torony a távoli adás ütemére villog.
	_stage.set_beacon(1.0 if _shake.get_noise_1d(floorf(time * 9.0) * 7.3) > 0.0 and time > 45.0 else 0.2)


## A felhők alatt egyszer végigvillan a talajba növesztett hálózat, aztán kialszik.
func _show_network(time: float) -> void:
	var elapsed: float = time - NETWORK_FLASH.x
	var is_on: bool = elapsed >= 0.0 and time < NETWORK_FLASH.y
	_stage.network.set_shader_parameter(&"pulse_radius", elapsed * 110.0 if is_on else -1000.0)
	_stage.network.set_shader_parameter(&"pulse_width", 60.0)
	_stage.network.set_shader_parameter(&"flash", 0.45 * smoothstep(0.6, 1.2, elapsed) * (1.0 - smoothstep(1.9, 3.1, elapsed)) if is_on else 0.0)


func _show_overlay(time: float) -> void:
	_pixel.visible = time < PIXEL_END + 0.1
	if _pixel.visible:
		var strength: float = smoothstep(0.8, PIXEL_END, time)
		_pixel.modulate.a = smoothstep(0.4, 1.6, time) * (0.55 + 0.45 * _shake_at(time * 5.0, 0.0))
		_pixel.pivot_offset = _pixel.size * 0.5
		_pixel.scale = Vector2.ONE * (1.0 + 60.0 * pow(smoothstep(5.75, PIXEL_END + 0.1, time), 3.0))
		_pixel.position = get_window().get_visible_rect().size * 0.5 - _pixel.size * 0.5 \
			+ Vector2(_shake_at(time * 9.0, 10.0), _shake_at(time * 9.0, 20.0)) * 3.0 * strength
	_white.color.a = 0.0
	if time >= PIXEL_END and time < 8.0:
		_white.color.a = 1.0 - smoothstep(PIXEL_END, 8.0, time)
	elif time >= IMPACT and time < FLASH_END:
		_white.color.a = 0.6 * (1.0 - smoothstep(IMPACT, IMPACT + 0.1, time))
	var black: float = 1.0 if time < PIXEL_END else 0.0
	if time >= FLASH_END:
		black = 1.0 - smoothstep(HAND_START, HAND_START + 1.8, time)
	black = maxf(black, smoothstep(FADE_OUT_START, END - 0.2, time))
	_black.color.a = black
	_subtitle.text = ""
	for start: float in SUBTITLES:
		if time >= start and time < 28.4:
			_subtitle.text = SUBTITLES[start]
			_subtitle.visible_ratio = clampf((time - start) / SUBTITLE_TYPE_TIME, 0.0, 1.0)
	_subtitle.modulate.a = 1.0 - smoothstep(27.6, 28.3, time)


func _shake_at(time: float, offset: float) -> float:
	return _shake.get_noise_1d(time * 1.7 + offset) * 1.6

#endregion

#region Befejezés

func _skip() -> void:
	_finished = true
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_black, ^"color:a", 1.0, 0.5)
	tween.tween_property(_sound, ^"volume_db", -50.0, 0.5)
	tween.tween_property(_subtitle, ^"modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(GameFlow.finish_intro)


func _finish() -> void:
	_finished = true
	GameFlow.finish_intro()

#endregion

#region Díszlet

## A domborzat tükörképei minden irányban, hogy magasról se látszódjon a térkép széle.
func _extend_horizon() -> void:
	var source := _stage.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	for x: int in range(-1, 2):
		for z: int in range(-1, 2):
			if x == 0 and z == 0:
				continue
			var copy := MeshInstance3D.new()
			copy.mesh = source.mesh
			copy.material_override = source.material_override
			copy.material_overlay = source.material_overlay
			copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			copy.position = Vector3(x, 0, z) * RegionMap.TERRAIN_HALF_SIZE * 2.0
			copy.scale = Vector3(-1.0 if x != 0 else 1.0, 1.0, -1.0 if z != 0 else 1.0)
			_stage.add_child(copy)


func _create_clouds() -> void:
	add_child(_clouds)
	for i: int in CLOUD_LAYERS:
		var depth: float = float(i) / (CLOUD_LAYERS - 1)
		var cloud: MeshInstance3D = _stage.create_cloud(Vector2.ONE * 3200.0, 0.92, lerpf(0.42, 0.78, depth))
		cloud.rotation.x = -PI / 2.0
		cloud.position = Vector3(0, lerpf(TOP_HEIGHT - 110.0, CLOUD_FLOOR, depth), 0)
		# Az átlátszó rétegek hátulról előre rajzolódnak.
		cloud.sorting_offset = -i * 10.0
		var material := cloud.material_override as ShaderMaterial
		material.set_shader_parameter(&"noise_scale", Vector2.ONE * (4.0 + i * 0.35))
		material.set_shader_parameter(&"offset", Vector2(i * 0.37, i * 0.61))
		material.set_shader_parameter(&"near_fade", 45.0)
		material.set_shader_parameter(&"edge_fade", 0.2)
		_clouds.add_child(cloud)


func _create_ground_fog() -> void:
	add_child(_ground_fog)
	for i: int in 6:
		var fog: MeshInstance3D = _stage.create_cloud(Vector2(90, 7.0 + i * 1.5), 0.22, 0.62)
		fog.position = Vector3(LANDING.x + 6.0 - i * 3.0, 2.0 + i * 0.5, LANDING.y - 5.0 - i * 8.0)
		var material := fog.material_override as ShaderMaterial
		material.set_shader_parameter(&"noise_scale", Vector2(2.4, 0.5))
		material.set_shader_parameter(&"offset", Vector2(i * 0.31, i * 0.17))
		material.set_shader_parameter(&"drift", Vector2(0.008, 0.0))
		material.set_shader_parameter(&"near_fade", 9.0)
		material.set_shader_parameter(&"edge_fade", 0.45)
		_ground_fog.add_child(fog)


func _create_streaks() -> void:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 4.0
	cylinder.bottom_radius = 4.0
	cylinder.height = 26.0
	cylinder.cap_top = false
	cylinder.cap_bottom = false
	_streaks.shader = preload("res://shaders/fall_streaks.gdshader")
	_streak_view.mesh = cylinder
	_streak_view.material_override = _streaks
	_streak_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_streak_view)


## Kavicsok és apró kristályok a kéz körül.
func _scatter_pebbles() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for i: int in 90:
		var point: Vector2 = LANDING + Vector2.from_angle(random.randf() * TAU) * random.randf_range(0.45, 4.5)
		var pebble := MeshInstance3D.new()
		var is_crystal: bool = i % 5 == 0
		pebble.mesh = LowPolyModels.wild_crystal() if is_crystal else LowPolyModels.rock()
		pebble.position = _stage.ground(point)
		pebble.rotation.y = random.randf() * TAU
		pebble.scale = Vector3.ONE * (random.randf_range(0.1, 0.24) if is_crystal else random.randf_range(0.015, 0.09))
		add_child(pebble)


func _create_overlay() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.theme = MenuUi.create_theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	_black.color = Color.BLACK
	_white.color = Color(1.0, 0.93, 0.88, 0.0)
	for rect: ColorRect in [_white, _black]:
		rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(rect)
	_pixel.size = Vector2(3, 3)
	_pixel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_pixel)
	for is_bottom: bool in [false, true]:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.anchor_right = 1.0
		bar.anchor_top = 1.0 - LETTERBOX_RATIO if is_bottom else 0.0
		bar.anchor_bottom = 1.0 if is_bottom else LETTERBOX_RATIO
		root.add_child(bar)
	_subtitle = MenuUi.label("", 30, UiStyle.ACCENT)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_subtitle.set_anchors_preset(Control.PRESET_FULL_RECT)
	_subtitle.anchor_top = 1.0 - LETTERBOX_RATIO
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(_subtitle)
	_skip_hint = MenuUi.label("CINE_SKIP", 20, UiStyle.MUTED)
	_skip_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_skip_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_skip_hint.offset_right = -40.0
	_skip_hint.offset_bottom = -32.0
	_skip_hint.modulate.a = 0.0
	root.add_child(_skip_hint)

#endregion
