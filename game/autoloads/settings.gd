extends Node
## A játékos beállításai: nyelv, kijelző és hangerő. A user://settings.cfg fájlban maradnak meg.

const PATH: String = "user://settings.cfg"
const SECTION: String = "settings"
const DEFAULT_LOCALE: String = "en"
## A nyelvek a saját nevükön szerepelnek, ezeket nem kell fordítani.
const LOCALES: Dictionary[String, String] = {"en": "English", "de": "Deutsch", "hu": "Magyar"}

var locale: String = DEFAULT_LOCALE:
	set(value):
		locale = value if LOCALES.has(value) else DEFAULT_LOCALE
		TranslationServer.set_locale(locale)

var fullscreen: bool = false:
	set(value):
		fullscreen = value
		get_window().mode = Window.MODE_FULLSCREEN if value else Window.MODE_WINDOWED

var vsync: bool = true:
	set(value):
		vsync = value
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if value else DisplayServer.VSYNC_DISABLED)

## A hangerők 0.0 és 1.0 közötti, lineáris értékek.
var master_volume: float = 0.8:
	set(value):
		master_volume = _set_bus_volume(&"Master", value)

var music_volume: float = 0.8:
	set(value):
		music_volume = _set_bus_volume(&"Music", value)

var sfx_volume: float = 0.8:
	set(value):
		sfx_volume = _set_bus_volume(&"SFX", value)


func _ready() -> void:
	var file := ConfigFile.new()
	file.load(PATH)
	for key: String in _get_values():
		set(key, _read(file, key))


func save() -> void:
	var file := ConfigFile.new()
	var values: Dictionary[String, Variant] = _get_values()
	for key: String in values:
		file.set_value(SECTION, key, values[key])
	var error: Error = file.save(PATH)
	if error != OK:
		push_warning("A beállítások mentése nem sikerült: %s" % error_string(error))


func _get_values() -> Dictionary[String, Variant]:
	return {
		"locale": locale,
		"fullscreen": fullscreen,
		"vsync": vsync,
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
	}


## Hiányzó vagy hibás típusú értéknél az alapérték marad.
func _read(file: ConfigFile, key: String) -> Variant:
	var default: Variant = get(key)
	var value: Variant = file.get_value(SECTION, key, default)
	return value if typeof(value) == typeof(default) else default


func _set_bus_volume(bus: StringName, value: float) -> float:
	var volume: float = clampf(value, 0.0, 1.0)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), volume)
	return volume
