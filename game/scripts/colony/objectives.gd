class_name Objectives
extends Node
## Az I–II. felvonás városépítő céljai sorban. Az utolsó az adás tiszta vétele.

signal objective_changed
signal completed

enum Step { GATHER, GROW, FIRST_RELAY, FIRST_MINE, CIRCUITS, TRIANGULATE, LISTEN, DONE }

const TARGET_CIRCUITS: int = 10
const TARGET_RELAYS: int = 3
const LISTEN_TIME: float = 8.0

const TITLES: Dictionary[int, String] = {
	Step.GATHER: "Küldj drónokat egy fém- és egy kristálylelőhelyre",
	Step.GROW: "Építs napelemmezőt és dróncsarnokot",
	Step.FIRST_RELAY: "Állíts üzembe egy relétornyot",
	Step.FIRST_MINE: "Építs bányafejet egy lelőhelyre",
	Step.CIRCUITS: "Gyárts 10 áramkört",
	Step.TRIANGULATE: "Háromszögeld az adást három relével",
	Step.LISTEN: "Hallgasd végig az adást legalább 85%-os jellel",
	Step.DONE: "Az adás megvan. Építkezz tovább szabadon",
}

const HINTS: Dictionary[int, String] = {
	Step.GATHER: "Kattints egy lelőhelyre a várostól távolabb, és oszd be a drónokat.",
	Step.GROW: "Az épületeket az alsó sávból választhatod ki.",
	Step.FIRST_RELAY: "A relé tisztítja a jelet, és távolabbi lelőhelyeket is lefed.",
	Step.FIRST_MINE: "A bányafej gyors, de zajos. Figyeld a jelminőséget.",
	Step.CIRCUITS: "A gyártósorhoz két szabad drón kell.",
	Step.TRIANGULATE: "A további relék áramkört is kérnek. Építs a lefedettség szélére.",
	Step.LISTEN: "Állítsd le a zajos gépeket, vagy építs jelszűrőt és több relét.",
	Step.DONE: "",
}

var step: Step = Step.GATHER
var listen_progress: float = 0.0

var _colony: Colony


func setup(colony: Colony) -> void:
	_colony = colony


func _process(delta: float) -> void:
	if _colony != null:
		tick(delta)


func tick(delta: float) -> void:
	if step == Step.DONE:
		return
	if step == Step.LISTEN:
		_tick_listening(delta)
	if not _is_step_done():
		return
	if step == Step.FIRST_RELAY:
		GameState.active_act = 2
	step = (step + 1) as Step
	objective_changed.emit()
	if step == Step.DONE:
		completed.emit()


## Rövid állás a cél mellé, például „4 / 10”.
func get_progress_text() -> String:
	match step:
		Step.CIRCUITS:
			return "%d / %d" % [mini(_colony.circuits_made, TARGET_CIRCUITS), TARGET_CIRCUITS]
		Step.TRIANGULATE:
			return "%d / %d" % [_active_relays(), TARGET_RELAYS]
		Step.LISTEN:
			return "%d%%" % roundi(listen_progress / LISTEN_TIME * 100.0)
	return ""


func _is_step_done() -> bool:
	match step:
		Step.GATHER:
			return _is_gathering(ResourceKind.Id.METAL) and _is_gathering(ResourceKind.Id.CRYSTAL)
		Step.GROW:
			return _colony.count_buildings(BuildingType.Id.SOLAR, true) > 0 \
				and _colony.count_buildings(BuildingType.Id.HUB, true) > 0
		Step.FIRST_RELAY:
			return _active_relays() > 0
		Step.FIRST_MINE:
			return _colony.count_buildings(BuildingType.Id.MINE, true) > 0
		Step.CIRCUITS:
			return _colony.circuits_made >= TARGET_CIRCUITS
		Step.TRIANGULATE:
			return _active_relays() >= TARGET_RELAYS
		Step.LISTEN:
			return listen_progress >= LISTEN_TIME
	return false


func _tick_listening(delta: float) -> void:
	if _active_relays() >= TARGET_RELAYS and Transmission.is_clear(SNRManager.snr):
		listen_progress = minf(listen_progress + delta, LISTEN_TIME)
	else:
		listen_progress = 0.0


func _is_gathering(kind: ResourceKind.Id) -> bool:
	return _colony.map.deposits.any(func(deposit: Deposit) -> bool:
		return deposit.resource == kind and deposit.assigned_drones > 0)


func _active_relays() -> int:
	return _colony.count_buildings(BuildingType.Id.RELAY, true)


#region Mentés

func get_save_data() -> Dictionary:
	return {"step": Step.find_key(step), "listen_progress": listen_progress}


func load_save_data(data: Dictionary) -> void:
	step = Step.get(data.get("step", "GATHER"), Step.GATHER)
	listen_progress = float(data.get("listen_progress", 0.0))
	objective_changed.emit()

#endregion
