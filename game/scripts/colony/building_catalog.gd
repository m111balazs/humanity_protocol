class_name BuildingCatalog
extends RefCounted
## Az összes épülettípus egy helyen. Az egyensúlyt itt kell hangolni.

## Az első relé után minden további ennyi áramkört is kér.
const EXTRA_RELAY_CIRCUITS: int = 10

const BUILD_MENU: Array[BuildingType.Id] = [
	BuildingType.Id.SOLAR,
	BuildingType.Id.HUB,
	BuildingType.Id.STORAGE,
	BuildingType.Id.MINE,
	BuildingType.Id.RELAY,
	BuildingType.Id.FABRICATOR,
	BuildingType.Id.FILTER,
]

static var _types: Dictionary[int, BuildingType] = {}


static func get_type(id: BuildingType.Id) -> BuildingType:
	if _types.is_empty():
		_create_types()
	return _types[id]


static func get_type_by_key(key: String) -> BuildingType:
	for id: BuildingType.Id in BuildingType.Id.values():
		if get_type(id).key == key:
			return get_type(id)
	return null


static func _create_types() -> void:
	var core := _add(BuildingType.Id.CORE, "core")
	core.footprint = 3
	core.power_output = 8
	core.drones_provided = 4
	core.storage_bonus = 150
	core.coverage_radius = 38.0

	var solar := _add(BuildingType.Id.SOLAR, "solar")
	solar.build_time = 8.0
	solar.city_xp = 10
	solar.cost = {ResourceKind.Id.METAL: 30, ResourceKind.Id.CRYSTAL: 10}
	solar.power_output = 6

	var hub := _add(BuildingType.Id.HUB, "hub")
	hub.build_time = 12.0
	hub.city_xp = 20
	hub.cost = {ResourceKind.Id.METAL: 40, ResourceKind.Id.CRYSTAL: 20}
	hub.power_use = 2
	hub.drones_provided = 3

	var storage := _add(BuildingType.Id.STORAGE, "storage")
	storage.build_time = 8.0
	storage.city_xp = 10
	storage.cost = {ResourceKind.Id.METAL: 50}
	storage.storage_bonus = 150

	var mine := _add(BuildingType.Id.MINE, "mine")
	mine.build_time = 14.0
	mine.city_xp = 25
	mine.placement = BuildingType.Placement.DEPOSIT
	mine.cost = {ResourceKind.Id.METAL: 40, ResourceKind.Id.CRYSTAL: 20}
	mine.power_use = 2
	mine.noise = 0.07

	var relay := _add(BuildingType.Id.RELAY, "relay")
	relay.build_time = 20.0
	relay.city_xp = 40
	relay.placement = BuildingType.Placement.FIELD
	relay.cost = {ResourceKind.Id.METAL: 60, ResourceKind.Id.CRYSTAL: 50}
	relay.power_use = 3
	relay.coverage_radius = 32.0

	var fabricator := _add(BuildingType.Id.FABRICATOR, "fabricator")
	fabricator.build_time = 16.0
	fabricator.city_xp = 30
	fabricator.cost = {ResourceKind.Id.METAL: 60, ResourceKind.Id.CRYSTAL: 40}
	fabricator.power_use = 3
	fabricator.drones_required = 2
	fabricator.noise = 0.06

	var filter := _add(BuildingType.Id.FILTER, "filter")
	filter.build_time = 14.0
	filter.city_xp = 30
	filter.cost = {ResourceKind.Id.METAL: 40, ResourceKind.Id.CRYSTAL: 40, ResourceKind.Id.CIRCUIT: 15}
	filter.power_use = 3
	filter.noise = -0.1


static func _add(id: BuildingType.Id, key: String) -> BuildingType:
	var type := BuildingType.new()
	type.id = id
	type.key = key
	_types[id] = type
	return type
