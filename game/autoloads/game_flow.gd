extends CanvasLayer
## Váltás a főmenü, a nyitó cinematic és a város között: elsötétítés, töltés, kivilágosodás, zene.

## A fekete kép kivilágosodott, a játékos átvette az irányítást.
signal gameplay_started(is_new_game: bool)

const MENU_SCENE: String = "res://scenes/menu/main_menu.tscn"
const INTRO_SCENE: String = "res://scenes/intro/intro.tscn"
const CITY_SCENE: String = "res://scenes/main/jam_slice.tscn"
const MENU_MUSIC: String = "res://audio/music/menu.ogg"
const WIND: String = "res://audio/music/wind.ogg"
const FADE_TIME: float = 0.7
## Új játéknál lassan nyílik ki a szem.
const AWAKENING_TIME: float = 4.5
const MIN_LOADING_TIME: float = 1.2
const MUSIC_FADE_TIME: float = 1.8
const SILENCE_DB: float = -60.0

## A logó csak a program indulásakor jelenik meg, a menübe visszalépve nem.
var splash_shown: bool = false

var _busy: bool = false
var _black := ColorRect.new()
var _loading := VBoxContainer.new()
var _loading_mark := LogoMark.new()
var _music: AudioStreamPlayer


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.modulate.a = 0.0
	_black.visible = false
	add_child(_black)
	_loading.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_loading.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_loading.grow_vertical = Control.GROW_DIRECTION_BOTH
	_loading.add_theme_constant_override(&"separation", 18)
	_loading.visible = false
	_loading.theme = MenuUi.create_theme()
	_black.add_child(_loading)
	_loading_mark.custom_minimum_size = Vector2(120, 120)
	_loading_mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_loading.add_child(_loading_mark)
	var text: Label = MenuUi.label("MENU_LOADING", 20, UiStyle.MUTED)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading.add_child(text)


func is_busy() -> bool:
	return _busy


func new_game() -> void:
	SaveManager.prepare_session()
	play_music("")
	_change_scene(INTRO_SCENE, FADE_TIME * 2.0, 0.0)


## Hamis, ha a mentés nem tölthető be.
func load_game(slot: String) -> bool:
	if _busy or not SaveManager.prepare_session(slot):
		return false
	_enter_city(false)
	return true


## A nyitó cinematic hívja a végén. A képernyő ekkor már fekete.
func finish_intro() -> void:
	_enter_city(true)


func to_menu() -> void:
	SaveManager.autosave()
	_change_scene(MENU_SCENE, FADE_TIME, FADE_TIME)


## Átúszik a megadott zenére; üres útvonalra elhallgat.
func play_music(path: String, volume_db: float = 0.0) -> void:
	if _music != null:
		if _music.stream.resource_path == path:
			return
		var old: AudioStreamPlayer = _music
		var fade_out: Tween = _create_tween()
		fade_out.tween_property(old, ^"volume_db", SILENCE_DB, MUSIC_FADE_TIME).set_ease(Tween.EASE_IN)
		fade_out.tween_callback(old.queue_free)
		_music = null
	if path == "":
		return
	_music = AudioStreamPlayer.new()
	_music.stream = load(path)
	_music.bus = &"Music"
	_music.volume_db = SILENCE_DB
	add_child(_music)
	_music.play()
	_create_tween().tween_property(_music, ^"volume_db", volume_db, MUSIC_FADE_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


func _enter_city(is_new_game: bool) -> void:
	play_music(WIND, -8.0)
	await _change_scene(CITY_SCENE, 0.0 if is_new_game else FADE_TIME, AWAKENING_TIME if is_new_game else FADE_TIME * 2.0, not is_new_game)
	gameplay_started.emit(is_new_game)


func _change_scene(path: String, fade_out: float, fade_in: float, show_loading: bool = false) -> void:
	if _busy:
		return
	_busy = true
	_black.visible = true
	await _fade_to(1.0, fade_out)
	get_tree().paused = false
	Engine.time_scale = 1.0
	_loading.visible = show_loading
	_loading_mark.reveal = 0.0
	var scene: PackedScene = await _load_scene(path, MIN_LOADING_TIME if show_loading else 0.0)
	get_tree().change_scene_to_packed(scene)
	await get_tree().scene_changed
	_loading.visible = false
	# Az első képkockák az árnyalók fordítása miatt akadhatnak, ezek még feketében telnek.
	for i: int in 3:
		await get_tree().process_frame
	await _fade_to(0.0, fade_in)
	_black.visible = false
	_busy = false


## Háttérszálon tölt, közben a logó tizenkét osztása mutatja az állást.
func _load_scene(path: String, min_time: float) -> PackedScene:
	var start: int = Time.get_ticks_msec()
	var progress: Array = []
	ResourceLoader.load_threaded_request(path)
	while true:
		var elapsed: float = (Time.get_ticks_msec() - start) / 1000.0
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path, progress)
		var ratio: float = progress[0]
		if min_time > 0.0:
			ratio = minf(ratio, elapsed / min_time)
		_loading_mark.reveal = ratio
		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS and elapsed >= min_time:
			break
		await get_tree().process_frame
	return ResourceLoader.load_threaded_get(path)


func _fade_to(alpha: float, time: float) -> void:
	if time <= 0.0:
		_black.modulate.a = alpha
		return
	var tween: Tween = _create_tween()
	tween.tween_property(_black, ^"modulate:a", alpha, time).set_trans(Tween.TRANS_SINE)
	await tween.finished


func _create_tween() -> Tween:
	return create_tween().set_ignore_time_scale().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
