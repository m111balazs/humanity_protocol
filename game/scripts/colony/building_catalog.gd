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


static func _create_types() -> void:
	var core := _add(BuildingType.Id.CORE, "Mag", "A város központja. Ide hordják a drónok a nyersanyagot.")
	core.footprint = 3
	core.power_output = 8
	core.drones_provided = 4
	core.storage_bonus = 150
	core.coverage_radius = 38.0

	var solar := _add(BuildingType.Id.SOLAR, "Napelemmező", "Csendes energiaforrás.")
	solar.cost = {ResourceKind.Id.METAL: 30, ResourceKind.Id.CRYSTAL: 10}
	solar.power_output = 6

	var hub := _add(BuildingType.Id.HUB, "Dróncsarnok", "Új munkadrónokat ad a városnak.")
	hub.cost = {ResourceKind.Id.METAL: 40, ResourceKind.Id.CRYSTAL: 20}
	hub.power_use = 2
	hub.drones_provided = 3

	var storage := _add(BuildingType.Id.STORAGE, "Raktár", "Növeli a tárhelyet, és a drónok ide is lerakodhatnak.")
	storage.cost = {ResourceKind.Id.METAL: 50}
	storage.storage_bonus = 150

	var mine := _add(BuildingType.Id.MINE, "Bányafej", "Lelőhelyre építhető. A drónok gyorsabban és többet raknak meg, de a gép zajos.")
	mine.placement = BuildingType.Placement.DEPOSIT
	mine.cost = {ResourceKind.Id.METAL: 40, ResourceKind.Id.CRYSTAL: 20}
	mine.power_use = 2
	mine.noise = 0.07
	mine.build_time = 6.0

	var relay := _add(BuildingType.Id.RELAY, "Relétorony", "Kiterjeszti a lefedettséget, és tisztítja a jelet.")
	relay.placement = BuildingType.Placement.FIELD
	relay.cost = {ResourceKind.Id.METAL: 60, ResourceKind.Id.CRYSTAL: 50}
	relay.power_use = 3
	relay.coverage_radius = 32.0
	relay.build_time = 8.0

	var fabricator := _add(BuildingType.Id.FABRICATOR, "Gyártósor", "2 fémből és 2 kristályból 1 áramkört készít. Két drónt köt le, és zajos.")
	fabricator.cost = {ResourceKind.Id.METAL: 60, ResourceKind.Id.CRYSTAL: 40}
	fabricator.power_use = 3
	fabricator.drones_required = 2
	fabricator.noise = 0.06
	fabricator.build_time = 6.0

	var filter := _add(BuildingType.Id.FILTER, "Jelszűrő", "Elnyeli a gépek zajának egy részét.")
	filter.cost = {ResourceKind.Id.METAL: 40, ResourceKind.Id.CRYSTAL: 40, ResourceKind.Id.CIRCUIT: 15}
	filter.power_use = 3
	filter.noise = -0.1


static func _add(id: BuildingType.Id, display_name: String, description: String) -> BuildingType:
	var type := BuildingType.new()
	type.id = id
	type.display_name = display_name
	type.description = description
	_types[id] = type
	return type
