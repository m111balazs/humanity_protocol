class_name QuestLog
extends Node
## Az I–II. felvonás fő- és mellékküldetései. Egyszerre egy követett küldetés van.

signal quest_started(quest: Quest)
signal quest_completed(quest: Quest)
signal tracked_changed

const LISTEN_TIME: float = 8.0
const RELAYS_TO_TRIANGULATE: int = 3

var quests: Array[Quest] = [
	Quest.new(&"gather", Quest.Kind.ACT, 1, 40, 2),
	Quest.new(&"grow", Quest.Kind.ACT, 1, 50, 2, &"gather"),
	Quest.new(&"first_relay", Quest.Kind.ACT, 1, 80, 1, &"grow"),
	Quest.new(&"first_mine", Quest.Kind.ACT, 2, 60, 1, &"first_relay"),
	Quest.new(&"circuits", Quest.Kind.ACT, 2, 80, 10, &"first_mine"),
	Quest.new(&"triangulate", Quest.Kind.ACT, 2, 120, RELAYS_TO_TRIANGULATE, &"circuits"),
	Quest.new(&"listen", Quest.Kind.ACT, 2, 200, 100, &"triangulate"),
	Quest.new(&"storage", Quest.Kind.SIDE, 1, 40, 2, &"grow"),
	Quest.new(&"swarm", Quest.Kind.SIDE, 1, 60, 10, &"grow"),
	Quest.new(&"deep_veins", Quest.Kind.SIDE, 2, 80, 3, &"first_mine"),
	Quest.new(&"quiet", Quest.Kind.SIDE, 2, 60, 1, &"circuits"),
]
## Null, ha nincs mit követni.
var tracked: Quest

var _colony: Colony
var _done: Array[StringName] = []
var _started: Array[StringName] = []
var _listen_progress: float = 0.0


## A hallgatók bekötése után hívandó: azonnal elindítja a nyitó küldetéseket.
func setup(colony: Colony, save_data: Dictionary = {}) -> void:
	_colony = colony
	for id: String in save_data.get("done", []):
		_done.append(StringName(id))
	# A mentésben már futó küldetések nem indítják újra a dialógusukat.
	for quest: Quest in quests:
		if not save_data.is_empty() and is_active(quest):
			_started.append(quest.id)
	GameState.active_act = 2 if _done.has(&"first_relay") else 1
	_start_available()
	track(get_quest(StringName(save_data.get("tracked", ""))))
	if tracked == null:
		_track_next()


func _process(delta: float) -> void:
	if _colony != null:
		tick(delta)


func tick(delta: float) -> void:
	for quest: Quest in quests:
		if not is_active(quest):
			continue
		if quest.id == &"listen":
			_tick_listening(delta)
		if get_progress(quest) >= quest.target:
			_complete(quest)


func get_quest(id: StringName) -> Quest:
	for quest: Quest in quests:
		if quest.id == id:
			return quest
	return null


func is_done(quest: Quest) -> bool:
	return _done.has(quest.id)


func is_active(quest: Quest) -> bool:
	return not is_done(quest) and (quest.unlocked_by == &"" or _done.has(quest.unlocked_by))


func track(quest: Quest) -> void:
	if quest == null or not is_active(quest) or quest == tracked:
		return
	tracked = quest
	tracked_changed.emit()


## Hány egység van meg a küldetés céljából.
func get_progress(quest: Quest) -> int:
	if is_done(quest):
		return quest.target
	match quest.id:
		&"gather":
			return int(_is_gathering(ResourceKind.Id.METAL)) + int(_is_gathering(ResourceKind.Id.CRYSTAL))
		&"grow":
			return mini(_active(BuildingType.Id.SOLAR), 1) + mini(_active(BuildingType.Id.HUB), 1)
		&"first_relay", &"triangulate":
			return mini(_active(BuildingType.Id.RELAY), quest.target)
		&"first_mine", &"deep_veins":
			return mini(_active(BuildingType.Id.MINE), quest.target)
		&"circuits":
			return mini(_colony.circuits_made, quest.target)
		&"listen":
			return floori(_listen_progress / LISTEN_TIME * quest.target)
		&"storage":
			return mini(_active(BuildingType.Id.STORAGE), quest.target)
		&"swarm":
			return mini(_colony.drones_total, quest.target)
		&"quiet":
			return mini(_active(BuildingType.Id.FILTER), quest.target)
	return 0


func get_save_data() -> Dictionary:
	var done: Array[String] = []
	for id: StringName in _done:
		done.append(String(id))
	return {"done": done, "tracked": String(tracked.id) if tracked != null else ""}


func _complete(quest: Quest) -> void:
	_done.append(quest.id)
	if quest.id == &"first_relay":
		GameState.active_act = 2
	var source: CityProgress.Source = CityProgress.Source.ACT_QUEST if quest.kind == Quest.Kind.ACT else CityProgress.Source.SIDE_QUEST
	quest_completed.emit(quest)
	_colony.city.add_xp(source, quest.xp)
	_start_available()
	if quest == tracked:
		_track_next()


func _start_available() -> void:
	for quest: Quest in quests:
		if is_active(quest) and not _started.has(quest.id):
			_started.append(quest.id)
			quest_started.emit(quest)


## A főküldetés az első, utána jönnek a mellékküldetések.
func _track_next() -> void:
	tracked = null
	for quest: Quest in quests:
		if is_active(quest):
			tracked = quest
			break
	tracked_changed.emit()


func _tick_listening(delta: float) -> void:
	if _active(BuildingType.Id.RELAY) >= RELAYS_TO_TRIANGULATE and Transmission.is_clear(SNRManager.snr):
		_listen_progress = minf(_listen_progress + delta, LISTEN_TIME)
	else:
		_listen_progress = 0.0


func _is_gathering(kind: ResourceKind.Id) -> bool:
	return _colony.map.deposits.any(func(deposit: Deposit) -> bool:
		return deposit.resource == kind and deposit.assigned_drones > 0)


func _active(id: BuildingType.Id) -> int:
	return _colony.count_buildings(id, true)
