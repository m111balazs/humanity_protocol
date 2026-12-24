extends Node
## Mentési helyek a user://saves mappában, helyenként egy JSON-fájllal.
## A tartalmat a MacroMap adja, itt csak a fájlok és a fejléc kezelése van.

signal saved(slot: String)

const VERSION: int = 1
const AUTO_SLOT: String = "auto"
const OLD_AUTO_SLOT: String = "auto_old"
const MANUAL_SLOTS: Array[String] = ["slot_1", "slot_2", "slot_3", "slot_4", "slot_5"]
const AUTOSAVE_TIME: float = 120.0
## Ennél hosszabb képkocka szünet vagy töltés volt, nem játék.
const MAX_STEP: float = 0.5

## A tesztek külön mappát használnak.
var directory: String = "user://saves"
## Az aktuális játékmenet ideje másodpercben.
var playtime: float = 0.0

var _city: MacroMap
var _last_ticks: int = 0
var _autosave_timer: float = 0.0
## Egy másik játékmenet automatikus mentését nem írjuk felül, hanem félretesszük.
var _keep_old_auto: bool = false


## Saját órát használ, mert a játék sebessége nem számít bele a játékidőbe. A szünetmenüben áll.
func _process(_delta: float) -> void:
	var ticks: int = Time.get_ticks_msec()
	var elapsed: float = minf((ticks - _last_ticks) / 1000.0, MAX_STEP)
	_last_ticks = ticks
	if _city == null:
		return
	playtime += elapsed
	_autosave_timer += elapsed
	if _autosave_timer >= AUTOSAVE_TIME:
		autosave()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave()


## A városjelenet hívja, amikor elindult. A slot üres új játéknál.
func begin_session(city: MacroMap) -> void:
	_city = city
	_autosave_timer = 0.0
	city.tree_exiting.connect(func() -> void: _city = null, CONNECT_ONE_SHOT)


## Beállítja, honnan folytatódik a következő városjelenet; üres slot új játékot jelent.
## Hamis, ha a mentés nem olvasható.
func prepare_session(slot: String = "") -> bool:
	var data: Dictionary = {}
	if slot != "":
		data = _read(slot)
		if data.is_empty():
			return false
	GameState.pending_save = data.get("city", {})
	playtime = float(data.get("playtime", 0.0))
	_keep_old_auto = slot != AUTO_SLOT
	return true


func autosave() -> bool:
	_autosave_timer = 0.0
	if _city == null:
		return false
	if _keep_old_auto and FileAccess.file_exists(_path(AUTO_SLOT)):
		DirAccess.rename_absolute(_path(AUTO_SLOT), _path(OLD_AUTO_SLOT))
	_keep_old_auto = false
	return save_game(AUTO_SLOT)


func can_save() -> bool:
	return _city != null


func save_game(slot: String) -> bool:
	if _city == null:
		return false
	var data: Dictionary = {
		"version": VERSION,
		"saved_at": int(Time.get_unix_time_from_system()),
		"playtime": playtime,
		"act": GameState.active_act,
		"city": _city.get_save_data(),
	}
	DirAccess.make_dir_recursive_absolute(directory)
	# Előbb ideiglenes fájlba ír, így egy megszakadt írás nem rontja el a régi mentést.
	var temporary: String = _path(slot) + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_warning("A mentés nem írható: %s" % error_string(FileAccess.get_open_error()))
		return false
	var written: bool = file.store_string(JSON.stringify(data))
	file.close()
	if not written or DirAccess.rename_absolute(temporary, _path(slot)) != OK:
		return false
	saved.emit(slot)
	return true


func has_save(slot: String) -> bool:
	return FileAccess.file_exists(_path(slot))


## A hely fejléce: saved_at, playtime, act. Üres, ha a mentés nem olvasható.
func get_info(slot: String) -> Dictionary:
	var data: Dictionary = _read(slot)
	data.erase("city")
	return data


## A létező mentések, a legfrissebb elöl, az olvashatatlanok a végén.
func get_used_slots() -> Array[String]:
	var times: Dictionary[String, int] = {}
	for slot: String in [AUTO_SLOT, OLD_AUTO_SLOT] + MANUAL_SLOTS:
		if has_save(slot):
			times[slot] = int(get_info(slot).get("saved_at", -1))
	var slots: Array[String] = times.keys()
	slots.sort_custom(func(a: String, b: String) -> bool: return times[a] > times[b])
	return slots


## A folytatható legfrissebb mentés helye, vagy üres szöveg.
func get_latest_slot() -> String:
	var slots: Array[String] = get_used_slots()
	return slots[0] if not slots.is_empty() and not get_info(slots[0]).is_empty() else ""


func _read(slot: String) -> Dictionary:
	if not has_save(slot):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(_path(slot))) != OK or not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	if int(data.get("version", 0)) > VERSION or not data.get("city") is Dictionary:
		return {}
	return data


func _path(slot: String) -> String:
	return "%s/%s.json" % [directory, slot]
