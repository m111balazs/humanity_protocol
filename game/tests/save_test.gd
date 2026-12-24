extends Node
## A mentési helyek ellenőrzése a valódi városjelenettel, külön mappában.
## Futtatás: godot --headless --path game res://tests/save_test.tscn

const CITY: PackedScene = preload("res://scenes/main/jam_slice.tscn")
const TEST_DIRECTORY: String = "user://saves_test"

var _failures: int = 0


func _ready() -> void:
	SaveManager.directory = TEST_DIRECTORY
	_clear()
	_check(SaveManager.get_latest_slot() == "" and not SaveManager.can_save(), "üresen nincs mit folytatni")
	SaveManager.prepare_session()
	var city: Node = await _open_city()
	var colony: Colony = city.get_node(^"MacroMap").colony
	colony.add_stock(ResourceKind.Id.METAL, 40)
	colony.assign_drones(colony.map.deposits[0], 2)
	_check(colony.place_building(BuildingType.Id.SOLAR, Vector2(12, 0)) != null, "építhető")
	_check(SaveManager.save_game("slot_2"), "menthető")
	var metal: int = colony.get_stock(ResourceKind.Id.METAL)
	_check(SaveManager.autosave(), "automatikusan is menthető")
	await _close(city)
	_check(not SaveManager.can_save(), "város nélkül nem menthető")

	_check(SaveManager.prepare_session("slot_2"), "betölthető")
	city = await _open_city()
	colony = city.get_node(^"MacroMap").colony
	_check(absi(colony.get_stock(ResourceKind.Id.METAL) - metal) <= 5, "a készlet visszajön")
	_check(colony.count_buildings(BuildingType.Id.SOLAR) == 1, "az épület visszajön")
	_check(colony.map.deposits[0].assigned_drones == 2, "a beosztás visszajön")
	SaveManager.autosave()
	_check(SaveManager.has_save(SaveManager.OLD_AUTO_SLOT), "a másik játékmenet automatikus mentése megmarad")
	await _close(city)

	FileAccess.open(TEST_DIRECTORY + "/slot_1.json", FileAccess.WRITE).store_string("{hibás")
	FileAccess.open(TEST_DIRECTORY + "/slot_3.json", FileAccess.WRITE).store_string('{"version": 99, "city": {}}')
	_check(not SaveManager.prepare_session("slot_1"), "a sérült mentés nem töltődik be")
	_check(not SaveManager.prepare_session("slot_3"), "az újabb verzió mentése nem töltődik be")
	_check(SaveManager.get_latest_slot() in ["auto", "auto_old", "slot_2"], "a folytatás kihagyja a sérült mentést")
	_check(SaveManager.get_used_slots().size() == 5, "a lista a sérülteket is mutatja")
	_clear()
	print("HIBÁK: %d" % _failures)
	get_tree().quit(1 if _failures > 0 else 0)


func _open_city() -> Node:
	var city: Node = CITY.instantiate()
	add_child(city)
	await get_tree().process_frame
	return city


func _close(city: Node) -> void:
	city.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _clear() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIRECTORY)
	for file: String in DirAccess.get_files_at(TEST_DIRECTORY):
		DirAccess.remove_absolute(TEST_DIRECTORY + "/" + file)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		printerr("HIBA: ", message)
