extends Node
## A városszimuláció ellenőrzése megjelenítés nélkül.
## Futtatás: godot --headless --path game res://tests/colony_test.tscn

const STEP: float = 0.1

var _failures: int = 0
var _colony: Colony
var _quests: QuestLog


func _ready() -> void:
	for test: Callable in [
		_test_start,
		_test_manual_gathering,
		_test_mine_is_faster_and_noisy,
		_test_placement_rules,
		_test_power_shortage,
		_test_relay_chain,
		_test_losing_hub_trims_drones,
		_test_demolish,
		_test_save_round_trip,
		_test_build_time_ignores_speed,
		_test_city_level,
		_test_skill,
		_test_quests,
		_test_translations,
		_test_full_playthrough,
	]:
		_reset()
		test.call()
		print("lefutott: ", test.get_method())
	print("HIBÁK: %d" % _failures)
	get_tree().quit(1 if _failures > 0 else 0)


func _reset() -> void:
	if _colony != null:
		_colony.free()
		_quests.free()
	SNRManager.reset()
	GameState.reset()
	_colony = Colony.new()
	_quests = QuestLog.new()
	_colony.set_process(false)
	_quests.set_process(false)
	add_child(_colony)
	add_child(_quests)
	_colony.setup(RegionMap.new())
	_quests.setup(_colony)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		printerr("HIBA: ", message)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP):
		_colony.tick(STEP)
		_quests.tick(STEP)


func _fill_stock() -> void:
	for kind: ResourceKind.Id in ResourceKind.Id.values():
		_colony.add_stock(kind, 100000)


## Teli raktárból épít, és megvárja, amíg elkészül.
func _build(id: BuildingType.Id, point: Vector2) -> Building:
	_fill_stock()
	var building: Building = _colony.place_building(id, point)
	_check(building != null, "nem építhető: %s %s (%s)" % [
		BuildingCatalog.get_type(id).key, point,
		_colony.get_placement_error(BuildingCatalog.get_type(id), point)])
	_run(21.0)
	return building


func _test_start() -> void:
	_check(_colony.drones.size() == 4, "4 drónnal indul")
	_check(is_equal_approx(SNRManager.snr, 0.4), "40%-os jellel indul")
	for deposit: Deposit in _colony.map.deposits:
		_check(deposit.position.length() > RegionMap.CITY_RADIUS + Deposit.RADIUS, "a lelőhely a városon kívül van")


func _test_manual_gathering() -> void:
	var deposit: Deposit = _colony.map.deposits[0]
	_check(_colony.assign_drones(deposit, 2), "beosztható")
	_run(60.0)
	_check(_colony.get_stock(ResourceKind.Id.METAL) > 80, "a drónok hordják a fémet")
	_check(deposit.amount < deposit.initial_amount, "a lelőhely fogy")
	_colony.assign_drones(deposit, -2)
	_run(30.0)
	_check(_colony.drones.all(func(d: Drone) -> bool: return d.state == Drone.State.IDLE), "visszahívás után pihennek")
	_check(not _colony.assign_drones(deposit, -1), "nem mehet nulla alá")


func _test_mine_is_faster_and_noisy() -> void:
	var deposit: Deposit = _colony.map.deposits[0]
	_colony.assign_drones(deposit, 2)
	_run(60.0)
	var manual: int = deposit.initial_amount - deposit.amount
	var snr_before: float = SNRManager.snr
	_build(BuildingType.Id.MINE, deposit.position)
	_check(SNRManager.snr < snr_before, "a bányafej zajos")
	var before: int = deposit.amount
	_run(60.0)
	_check(before - deposit.amount > manual * 1.5, "a bányafej legalább másfélszer gyorsabb")


func _test_placement_rules() -> void:
	_fill_stock()
	var solar: BuildingType = BuildingCatalog.get_type(BuildingType.Id.SOLAR)
	var relay: BuildingType = BuildingCatalog.get_type(BuildingType.Id.RELAY)
	var mine: BuildingType = BuildingCatalog.get_type(BuildingType.Id.MINE)
	_check(_colony.get_placement_error(solar, Vector2.ZERO) == "HUD_ERROR_OCCUPIED", "a Magra nem lehet építeni")
	_check(_colony.get_placement_error(solar, Vector2(32, 0)) != "", "a városon kívül nincs városi épület")
	_check(_colony.get_placement_error(solar, Vector2(12, 0)) == "", "a városban építhető")
	_check(_colony.get_placement_error(mine, Vector2(12, 0)) != "", "bánya csak lelőhelyre")
	_check(_colony.get_placement_error(mine, _colony.map.deposits[2].position) == "HUD_ERROR_NO_COVERAGE", "a távoli lelőhelyhez relé kell")
	_check(_colony.get_placement_error(relay, Vector2(72, 0)) != "", "relé csak lefedett helyre")


func _test_power_shortage() -> void:
	var fabricators: Array[Building] = []
	for x: int in 3:
		fabricators.append(_build(BuildingType.Id.FABRICATOR, Vector2(-12, x * 4)))
	_check(_colony.power_used <= _colony.power_supply, "nem fogy több energia, mint amennyi van")
	_check(fabricators[1].active and not fabricators[2].active, "a harmadik gyártósor már nem kap erőforrást")


func _test_relay_chain() -> void:
	var first: Building = _build(BuildingType.Id.RELAY, _find_relay_spot(Vector2(48, -42)))
	_check(is_equal_approx(SNRManager.snr, 0.55), "a relé tisztítja a jelet")
	_check(_colony.is_covered(_colony.map.deposits[2].position), "a relé lefedi a távoli lelőhelyet")
	var mine: Building = _build(BuildingType.Id.MINE, _colony.map.deposits[2].position)
	_check(mine.active, "a távoli bánya működik")
	_colony.set_enabled(first, false)
	_check(not mine.active, "relé nélkül a távoli bánya leáll")


func _test_losing_hub_trims_drones() -> void:
	var hub: Building = _build(BuildingType.Id.HUB, Vector2(12, 0))
	_check(_colony.drones.size() == 7, "a csarnok 3 drónt ad")
	_colony.assign_drones(_colony.map.deposits[0], 7)
	_run(5.0)
	_colony.set_enabled(_colony.core, false)
	_check(_colony.core.active, "a Mag nem kapcsolható ki")
	_build(BuildingType.Id.SOLAR, Vector2(12, 4))
	_check(_colony.drones.size() == 7, "más építkezés nem veszi el a drónokat")
	_colony.set_enabled(hub, false)
	_check(_colony.drones.size() == 4 and _colony.get_assigned_drones() == 4, "a beosztás követi a drónszámot")
	_run(60.0)


func _test_demolish() -> void:
	var storage: Building = _build(BuildingType.Id.STORAGE, Vector2(12, 0))
	_check(_colony.storage_capacity == 300, "a raktár növeli a tárhelyet")
	_colony.demolish(storage)
	_check(_colony.storage_capacity == 150, "bontás után csökken")
	_check(_colony.get_placement_error(storage.type, Vector2(12, 0)) == "", "a hely felszabadul")
	_colony.demolish(_colony.core)
	_check(_colony.buildings.has(_colony.core), "a Mag nem bontható")


## A mentés JSON-on átmegy, és a betöltött város ugyanúgy folytatódik.
func _test_save_round_trip() -> void:
	_build(BuildingType.Id.SOLAR, Vector2(12, 0))
	_build(BuildingType.Id.HUB, Vector2(12, 4))
	_build(BuildingType.Id.RELAY, _find_relay_spot(Vector2(48, -42)))
	_build(BuildingType.Id.MINE, _colony.map.deposits[0].position)
	_colony.assign_drones(_colony.map.deposits[0], 3)
	_colony.assign_drones(_colony.map.deposits[1], 1)
	_run(23.0)
	_fill_stock()
	_colony.place_building(BuildingType.Id.STORAGE, Vector2(12, -4))
	_run(1.0)
	var saved: String = JSON.stringify(_colony.get_save_data())
	var snr: float = SNRManager.snr
	_run(60.0)
	var expected: Dictionary = _colony.get_save_data()
	_reset()
	_colony.load_save_data(JSON.parse_string(saved))
	_check(JSON.stringify(_colony.get_save_data()) == saved, "a betöltött állapot egyezik a mentettel")
	_check(is_equal_approx(SNRManager.snr, snr), "a jelminőség is visszaáll")
	_run(60.0)
	var stock: Dictionary = _colony.get_save_data()["stock"]
	_check(stock == expected["stock"], "betöltés után ugyanúgy termel")


## Csalás nélkül, valódi bevételből játssza végig a célokat.
func _test_full_playthrough() -> void:
	var elapsed: float = 0.0
	var wreck: Deposit = _colony.map.deposits[0]
	var crystals: Deposit = _colony.map.deposits[1]
	_colony.assign_drones(wreck, 2)
	_colony.assign_drones(crystals, 2)
	var plan: Array[Array] = [
		[BuildingType.Id.SOLAR, Vector2(12, 0)],
		[BuildingType.Id.HUB, Vector2(12, 4)],
		[BuildingType.Id.RELAY, _find_relay_spot(Vector2(48, -42))],
		[BuildingType.Id.MINE, wreck.position],
		[BuildingType.Id.MINE, crystals.position],
		[BuildingType.Id.SOLAR, Vector2(12, 8)],
		[BuildingType.Id.HUB, Vector2(12, -4)],
		[BuildingType.Id.FABRICATOR, Vector2(12, -8)],
		[BuildingType.Id.SOLAR, Vector2(-12, 0)],
		[BuildingType.Id.RELAY, _find_relay_spot(Vector2(-60, 18))],
		[BuildingType.Id.RELAY, _find_relay_spot(Vector2(14, 62))],
	]
	for entry: Array in plan:
		while _colony.place_building(entry[0], entry[1]) == null and elapsed < 3600.0:
			_run(1.0)
			elapsed += 1.0
		_run(20.0)
		elapsed += 20.0
		if entry[0] == BuildingType.Id.HUB:
			_colony.assign_drones(wreck, 2)
			_colony.assign_drones(crystals, 1)
			if _colony.count_buildings(BuildingType.Id.HUB) == 2:
				_colony.assign_drones(wreck, -2)
		print("  %4d mp: %s, SNR %.2f, küldetés: %s" % [elapsed, BuildingCatalog.get_type(entry[0]).key, SNRManager.snr, _quests.tracked.id])
	_run(5.0)
	_check(_is_active(&"listen"), "az utolsó cél a hallgatás")
	_run(30.0)
	_check(_is_active(&"listen"), "járó gépek mellett nem érthető az adás")
	_colony.set_machines_enabled(false)
	_run(10.0)
	_check(_quests.is_done(_quests.get_quest(&"listen")), "a gépek leállítása után végighallgatható")
	_check(GameState.active_act == 2, "az első relé a II. felvonásba visz")


## A célhoz legközelebbi hely, ahová relé építhető.
func _find_relay_spot(target: Vector2) -> Vector2:
	var best := Vector2.INF
	var map: RegionMap = _colony.map
	for x: int in range(-20, 21):
		for y: int in range(-20, 21):
			var point: Vector2 = map.cell_to_world(Vector2i(x, y))
			if point.distance_to(target) >= best.distance_to(target) or not _colony.is_covered(point):
				continue
			if point.distance_to(target) > Deposit.RADIUS + 4.0 and map.slope_at_cell(Vector2i(x, y)) <= RegionMap.MAX_BUILD_SLOPE:
				best = point
	return best


func _is_active(id: StringName) -> bool:
	return _quests.is_active(_quests.get_quest(id))


## Kétszeres sebességnél a gyűjtés gyorsul, az építkezés nem.
func _test_build_time_ignores_speed() -> void:
	var solar: Building = _colony.place_building(BuildingType.Id.SOLAR, Vector2(12, 0))
	for i: int in roundi(4.0 / STEP):
		_colony.tick(STEP * 2.0, STEP)
	_check(is_equal_approx(solar.progress, 0.5), "4 valós mp után félkész")
	_check(is_equal_approx(solar.get_remaining_time(), 4.0), "4 mp van hátra")


func _test_city_level() -> void:
	var city: CityProgress = _colony.city
	var solar: Building = _build(BuildingType.Id.SOLAR, Vector2(12, 0))
	_check(city.xp == 10, "az első napelem tapasztalatot ad")
	_colony.demolish(solar)
	_build(BuildingType.Id.SOLAR, Vector2(12, 0))
	_check(city.xp == 10, "az újraépítés nem ad újra")
	city.add_xp(CityProgress.Source.WORLD_EVENT, 300)
	_check(city.level == 3 and city.xp == 10, "több szintet is léphet egyszerre")
	_check(_colony.storage_capacity == 200, "a szint tárhelyet ad")
	_check(_colony.skills.get_free_points() == 2, "a szint képességpontot ad")


func _test_skill() -> void:
	_check(not _colony.skills.unlock(SkillTree.AWAKENING), "pont nélkül nem oldható fel")
	_colony.city.add_xp(CityProgress.Source.SIDE_QUEST, 100)
	_check(_colony.skills.unlock(SkillTree.AWAKENING), "ponttal feloldható")
	_check(_colony.skills.get_drone_speed_factor() > 1.0, "gyorsítja a drónokat")
	_check(_colony.skills.get_free_points() == 0, "elhasználja a pontot")


func _test_quests() -> void:
	_check(_quests.tracked.id == &"gather", "az első fő küldetés a követett")
	_colony.assign_drones(_colony.map.deposits[0], 1)
	_colony.assign_drones(_colony.map.deposits[1], 1)
	_run(1.0)
	_check(_quests.tracked.id == &"grow", "teljesítés után a következőt követi")
	_build(BuildingType.Id.SOLAR, Vector2(12, 0))
	_build(BuildingType.Id.HUB, Vector2(12, 4))
	_quests.track(_quests.get_quest(&"storage"))
	_build(BuildingType.Id.RELAY, _find_relay_spot(Vector2(48, -42)))
	_check(_quests.tracked.id == &"storage", "a választott mellékküldetés marad követve")
	var loaded := QuestLog.new()
	loaded.set_process(false)
	var restarted: Array[Quest] = []
	loaded.quest_started.connect(func(quest: Quest) -> void: restarted.append(quest))
	loaded.setup(_colony, JSON.parse_string(JSON.stringify(_quests.get_save_data())))
	_check(loaded.tracked.id == &"storage" and loaded.is_done(loaded.get_quest(&"first_relay")), "a napló visszatölthető")
	_check(restarted.is_empty(), "betöltéskor nem indul újra dialógus")
	loaded.free()


## Minden használt kulcs megvan mindhárom nyelven, azonos helyőrzőkkel.
func _test_translations() -> void:
	var keys: Dictionary[String, bool] = {}
	var file := FileAccess.open("res://localization/game.csv", FileAccess.READ)
	file.get_csv_line()
	var placeholder := RegEx.create_from_string("%[ds%]")
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() < 4:
			continue
		_check(not keys.has(row[0]), "kétszer szerepel: " + row[0])
		keys[row[0]] = true
		var expected: Array = placeholder.search_all(row[1]).map(func(found: RegExMatch) -> String: return found.get_string())
		for i: int in range(1, 4):
			var actual: Array = placeholder.search_all(row[i]).map(func(found: RegExMatch) -> String: return found.get_string())
			_check(row[i] != "" and actual == expected, "hibás fordítás: %s (%d)" % [row[0], i])
	var used: Array[String] = []
	for id: BuildingType.Id in BuildingType.Id.values():
		used.append_array(["BUILDING_%s_NAME" % BuildingCatalog.get_type(id).key.to_upper(), "BUILDING_%s_DESC" % BuildingCatalog.get_type(id).key.to_upper()])
	for key: String in ResourceKind.KEYS.values():
		used.append_array(["RES_%s_NAME" % key.to_upper(), "RES_%s_DESC" % key.to_upper()])
	for key: String in CityProgress.SOURCE_KEYS.values():
		used.append("CITY_SOURCE_" + key.to_upper())
	for quest: Quest in _quests.quests:
		used.append_array(["QUEST_%s_TITLE" % quest.id.to_upper(), "QUEST_%s_HINT" % quest.id.to_upper()])
		for line: DialogueLine in DialogueCatalog.get_start_lines(quest) + DialogueCatalog.get_done_lines(quest):
			used.append(line.text_key)
	for i: int in TipsWindow.TIP_COUNT:
		used.append("TIP_%d" % (i + 1))
	# A kódban szövegként szereplő kulcsok.
	var literal := RegEx.create_from_string("\"((?:HUD|QUEST|CITY|SKILL|DLG|DEPOSIT)_[A-Z0-9_]*[A-Z0-9])\"")
	for folder: String in ["colony", "story", "ui", "view"]:
		for script: String in DirAccess.get_files_at("res://scripts/" + folder):
			if script.ends_with(".gd"):
				for found: RegExMatch in literal.search_all(FileAccess.get_file_as_string("res://scripts/%s/%s" % [folder, script])):
					used.append(found.get_string(1))
	for key: String in used:
		_check(keys.has(key), "hiányzó fordítás: " + key)
