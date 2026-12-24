class_name CityProgress
extends RefCounted
## A város szintje. Tapasztalat építésből és küldetésekből jön,
## a világesemények és az expedíciók később ugyanide kötnek be.

signal xp_changed
signal level_changed(level: int)

enum Source { BUILDING, ACT_QUEST, SIDE_QUEST, WORLD_EVENT, EXPEDITION }

const SOURCE_KEYS: Dictionary[int, String] = {
	Source.BUILDING: "building",
	Source.ACT_QUEST: "act_quest",
	Source.SIDE_QUEST: "side_quest",
	Source.WORLD_EVENT: "world_event",
	Source.EXPEDITION: "expedition",
}
## Ezekhez még nincs játékmenet, a UI „később” felirattal mutatja őket.
const PLANNED_SOURCES: Array[Source] = [Source.WORLD_EVENT, Source.EXPEDITION]
const MAX_LEVEL: int = 10
const XP_PER_LEVEL: int = 100
const STORAGE_PER_LEVEL: int = 25

var level: int = 1
## Az aktuális szinten gyűjtött tapasztalat.
var xp: int = 0

var _source_totals: Dictionary[int, int] = {}
## Épülettípus kulcsa -> hány példányért járt már tapasztalat (bontás és újraépítés nem ad újra).
var _rewarded: Dictionary[String, int] = {}


func get_xp_to_next() -> int:
	return level * XP_PER_LEVEL


func get_storage_bonus() -> int:
	return (level - 1) * STORAGE_PER_LEVEL


func get_source_total(source: Source) -> int:
	return _source_totals.get(source, 0)


func add_xp(source: Source, amount: int) -> void:
	if amount <= 0:
		return
	_source_totals[source] = get_source_total(source) + amount
	xp += amount
	while level < MAX_LEVEL and xp >= get_xp_to_next():
		xp -= get_xp_to_next()
		level += 1
		level_changed.emit(level)
	if level == MAX_LEVEL:
		xp = mini(xp, get_xp_to_next())
	xp_changed.emit()


func add_building_xp(type: BuildingType, finished_count: int) -> void:
	if finished_count <= _rewarded.get(type.key, 0):
		return
	_rewarded[type.key] = finished_count
	add_xp(Source.BUILDING, type.city_xp)


func get_save_data() -> Dictionary:
	var sources: Dictionary = {}
	for source: int in _source_totals:
		sources[SOURCE_KEYS[source]] = _source_totals[source]
	return {"level": level, "xp": xp, "sources": sources, "rewarded": _rewarded.duplicate()}


func restore(data: Dictionary) -> void:
	level = clampi(int(data.get("level", 1)), 1, MAX_LEVEL)
	xp = int(data.get("xp", 0))
	var sources: Dictionary = data.get("sources", {})
	for source: int in SOURCE_KEYS:
		if sources.has(SOURCE_KEYS[source]):
			_source_totals[source] = int(sources[SOURCE_KEYS[source]])
	var rewarded: Dictionary = data.get("rewarded", {})
	for key: String in rewarded:
		_rewarded[key] = int(rewarded[key])
