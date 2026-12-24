class_name Colony
extends Node
## A város szimulációja: készlet, épületek, energia, lefedettség, drónok és zaj.
## Nem tud a megjelenítésről, a nézetek és a UI a jelzéseire figyelnek.

signal stock_changed
signal building_added(building: Building)
signal building_removed(building: Building)
signal drone_added(drone: Drone)
signal drone_removed(drone: Drone)
## Energia, lefedettség, drónbeosztás vagy működési állapot változott.
signal network_changed
signal building_finished(building: Building)

const START_STOCK: Dictionary[int, int] = {
	ResourceKind.Id.METAL: 80,
	ResourceKind.Id.CRYSTAL: 40,
	ResourceKind.Id.CIRCUIT: 0,
}
const DRONE_SPEED: float = 9.0
## A drónok sebessége teljes zajban ennyiszeres.
const DRONE_NOISE_SPEED: float = 0.55
const MANUAL_GATHER_TIME: float = 5.0
const MANUAL_LOAD: int = 5
const MINE_GATHER_TIME: float = 1.5
const MINE_LOAD: int = 10
const FABRICATE_TIME: float = 4.0
const FABRICATE_INPUT: int = 2
const REFUND_RATIO: float = 0.5
const PLANET_NOISE: float = 0.6
const RELAY_NOISE_REDUCTION: float = 0.15
const PLANET_NOISE_SOURCE: StringName = &"planet"
const AUTOMATION_NOISE_SOURCE: StringName = &"automation"
const RATE_WINDOW: float = 20.0
## Az energiát és a drónokat ebben a sorrendben kapják meg az épületek.
const ACTIVATION_ORDER: Array[BuildingType.Id] = [
	BuildingType.Id.HUB,
	BuildingType.Id.FILTER,
	BuildingType.Id.MINE,
	BuildingType.Id.FABRICATOR,
]

var map: RegionMap
var buildings: Array[Building] = []
var drones: Array[Drone] = []
var core: Building
var power_supply: int = 0
var power_used: int = 0
var drones_total: int = 0
var drones_staffed: int = 0
var storage_capacity: int = 0
var circuits_made: int = 0
var city := CityProgress.new()
var skills := SkillTree.new()

var _stock: Dictionary[int, int] = {}
var _cells: Dictionary[Vector2i, Building] = {}
var _income_window: Dictionary[int, int] = {}
var _income_rate: Dictionary[int, float] = {}
var _income_timer: float = 0.0


func setup(region_map: RegionMap) -> void:
	map = region_map
	_stock = START_STOCK.duplicate()
	city.level_changed.connect(_on_city_level_changed)
	core = _create_building(BuildingCatalog.get_type(BuildingType.Id.CORE), Vector2i.ZERO)
	core.progress = 1.0
	_recalculate()


func _process(delta: float) -> void:
	if map == null or Engine.time_scale <= 0.0:
		return
	tick(delta, delta / Engine.time_scale)


## A real_delta a gyorsítás nélküli idő: az építkezés ehhez igazodik.
func tick(delta: float, real_delta: float = delta) -> void:
	_tick_construction(real_delta)
	_tick_drones(delta)
	_tick_fabricators(delta)
	_tick_income(delta)


#region Készlet

func get_stock(kind: ResourceKind.Id) -> int:
	return _stock[kind]


## Bevétel percenként, az utolsó időablak alapján (a költés nem számít bele).
func get_income_per_minute(kind: ResourceKind.Id) -> float:
	return _income_rate.get(kind, 0.0)


## Hozzáad a készlethez, a tárhely fölötti rész elvész.
func add_stock(kind: ResourceKind.Id, amount: int) -> void:
	var added: int = clampi(storage_capacity - _stock[kind], 0, amount)
	if added == 0:
		return
	_stock[kind] += added
	_income_window[kind] = _income_window.get(kind, 0) + added
	stock_changed.emit()


func get_cost(type: BuildingType) -> Dictionary[int, int]:
	var cost: Dictionary[int, int] = type.cost.duplicate()
	if type.id == BuildingType.Id.RELAY and count_buildings(BuildingType.Id.RELAY) > 0:
		cost[ResourceKind.Id.CIRCUIT] = BuildingCatalog.EXTRA_RELAY_CIRCUITS
	return cost


func can_afford(type: BuildingType) -> bool:
	var cost: Dictionary[int, int] = get_cost(type)
	for kind: int in cost:
		if _stock[kind] < cost[kind]:
			return false
	return true

#endregion

#region Építés

func count_buildings(id: BuildingType.Id, only_active: bool = false) -> int:
	var count: int = 0
	for building: Building in buildings:
		if building.type.id == id and (building.active or not only_active):
			count += 1
	return count


func get_deposit_near(point: Vector2) -> Deposit:
	for deposit: Deposit in map.deposits:
		if deposit.position.distance_to(point) <= Deposit.RADIUS:
			return deposit
	return null


## Az építés akadályának fordítási kulcsa, vagy üres szöveg, ha építhető.
func get_placement_error(type: BuildingType, point: Vector2) -> String:
	var cell: Vector2i = map.world_to_cell(point)
	var center: Vector2 = map.cell_to_world(cell)
	match type.placement:
		BuildingType.Placement.DEPOSIT:
			var deposit: Deposit = get_deposit_near(point)
			if deposit == null:
				return "HUD_ERROR_DEPOSIT_ONLY"
			if deposit.mine != null:
				return "HUD_ERROR_HAS_MINE"
			if not is_covered(deposit.position):
				return "HUD_ERROR_NO_COVERAGE"
		BuildingType.Placement.CITY:
			if center.length() > RegionMap.CITY_RADIUS:
				return "HUD_ERROR_CITY_ONLY"
			if _cells.has(cell):
				return "HUD_ERROR_OCCUPIED"
		BuildingType.Placement.FIELD:
			if not map.is_inside(center) or not is_covered(center):
				return "HUD_ERROR_NO_COVERAGE"
			if _cells.has(cell) or _is_near_deposit(center):
				return "HUD_ERROR_OCCUPIED"
			if map.slope_at_cell(cell) > RegionMap.MAX_BUILD_SLOPE:
				return "HUD_ERROR_STEEP"
	if not can_afford(type):
		return "HUD_ERROR_RESOURCES"
	return ""


## Megépíti az épületet, vagy null, ha nem lehet.
func place_building(id: BuildingType.Id, point: Vector2) -> Building:
	var type: BuildingType = BuildingCatalog.get_type(id)
	if get_placement_error(type, point) != "":
		return null
	var cost: Dictionary[int, int] = get_cost(type)
	for kind: int in cost:
		_stock[kind] -= cost[kind]
	var building: Building
	if type.placement == BuildingType.Placement.DEPOSIT:
		var deposit: Deposit = get_deposit_near(point)
		building = _create_building(type, map.world_to_cell(deposit.position), deposit)
	else:
		building = _create_building(type, map.world_to_cell(point))
	stock_changed.emit()
	_recalculate()
	return building


## Lebontja az épületet, és visszaadja az alapár felét.
func demolish(building: Building) -> void:
	if building == core or not buildings.has(building):
		return
	buildings.erase(building)
	if building.deposit != null:
		building.deposit.mine = null
	else:
		_cells.erase(building.cell)
	_recalculate()
	for kind: int in building.type.cost:
		var refund: int = floori(building.type.cost[kind] * REFUND_RATIO)
		_stock[kind] = maxi(_stock[kind], mini(_stock[kind] + refund, storage_capacity))
	stock_changed.emit()
	building_removed.emit(building)


func set_enabled(building: Building, enabled: bool) -> void:
	if not building.can_toggle() or building.enabled == enabled:
		return
	building.enabled = enabled
	_recalculate()


## Egyszerre kapcsolja az összes zajos gépet.
func set_machines_enabled(enabled: bool) -> void:
	for building: Building in buildings:
		if building.type.noise > 0.0 and building.can_toggle():
			building.enabled = enabled
	_recalculate()


func has_running_machines() -> bool:
	return buildings.any(func(building: Building) -> bool:
		return building.type.noise > 0.0 and building.is_finished() and building.enabled)


## Lefedi-e egy működő relé vagy a Mag a pontot.
func is_covered(point: Vector2) -> bool:
	return buildings.any(func(building: Building) -> bool:
		return building.active and building.position.distance_to(point) <= building.type.coverage_radius)

#endregion

#region Drónok

func get_assigned_drones() -> int:
	var total: int = 0
	for deposit: Deposit in map.deposits:
		total += deposit.assigned_drones
	return total


func get_free_drones() -> int:
	return drones_total - get_assigned_drones() - drones_staffed


## Drónokat rendel a lelőhelyhez (vagy von vissza). Igaz, ha változott valami.
func assign_drones(deposit: Deposit, change: int) -> bool:
	var target: int = clampi(deposit.assigned_drones + change, 0, deposit.assigned_drones + get_free_drones())
	if target == deposit.assigned_drones:
		return false
	deposit.assigned_drones = target
	_recalculate()
	return true

#endregion


func _create_building(type: BuildingType, cell: Vector2i, deposit: Deposit = null) -> Building:
	var building := Building.new()
	building.type = type
	building.cell = cell
	building.deposit = deposit
	if deposit != null:
		building.position = deposit.position
		deposit.mine = building
	else:
		building.position = map.cell_to_world(cell)
		var reach: int = floori(type.footprint / 2.0)
		for x: int in range(-reach, reach + 1):
			for y: int in range(-reach, reach + 1):
				_cells[cell + Vector2i(x, y)] = building
	buildings.append(building)
	building_added.emit(building)
	return building


func _count_finished(id: BuildingType.Id) -> int:
	var count: int = 0
	for building: Building in buildings:
		if building.type.id == id and building.is_finished():
			count += 1
	return count


func _on_city_level_changed(level: int) -> void:
	skills.set_earned_points(level - 1)
	_recalculate()


func _is_near_deposit(point: Vector2) -> bool:
	return map.deposits.any(func(deposit: Deposit) -> bool:
		return deposit.position.distance_to(point) <= Deposit.RADIUS + RegionMap.CELL_SIZE * 0.5)


#region Hálózat

func _recalculate() -> void:
	power_supply = 0
	power_used = 0
	drones_total = 0
	drones_staffed = 0
	storage_capacity = 0
	for building: Building in buildings:
		building.active = false
		if not building.is_finished():
			building.status = "HUD_STATUS_BUILDING"
		elif not building.enabled:
			building.status = "HUD_STATUS_OFF"
		elif building.type.power_use == 0:
			_activate(building)
		else:
			building.status = "HUD_STATUS_NO_POWER"
	storage_capacity += city.get_storage_bonus()
	_activate_relays()
	for id: BuildingType.Id in ACTIVATION_ORDER:
		if id == BuildingType.Id.MINE:
			_trim_assignments()
		for building: Building in buildings:
			if building.type.id == id and building.is_finished() and building.enabled:
				_try_activate(building)
	_sync_drones()
	_update_noise()
	network_changed.emit()


func _activate(building: Building) -> void:
	building.active = true
	building.status = "HUD_STATUS_ACTIVE"
	power_supply += building.type.power_output
	power_used += building.type.power_use
	drones_total += building.type.drones_provided
	drones_staffed += building.type.drones_required
	storage_capacity += building.type.storage_bonus


func _try_activate(building: Building) -> void:
	if building.deposit != null and not is_covered(building.position):
		building.status = "HUD_ERROR_NO_COVERAGE"
	elif building.type.drones_required > maxi(get_free_drones(), 0):
		building.status = "HUD_STATUS_NO_DRONE"
	elif power_used + building.type.power_use <= power_supply:
		_activate(building)


## A relék láncban kapcsolódnak a Maghoz: csak lefedett relé működhet.
func _activate_relays() -> void:
	var changed: bool = true
	while changed:
		changed = false
		for building: Building in buildings:
			if building.type.id != BuildingType.Id.RELAY or building.active:
				continue
			if not building.is_finished() or not building.enabled:
				continue
			_try_activate(building)
			if not is_covered(building.position):
				building.status = "HUD_STATUS_DISCONNECTED"
				continue
			changed = changed or building.active


func _trim_assignments() -> void:
	var excess: int = get_assigned_drones() - drones_total
	for i: int in range(map.deposits.size() - 1, -1, -1):
		var removed: int = clampi(excess, 0, map.deposits[i].assigned_drones)
		map.deposits[i].assigned_drones -= removed
		excess -= removed


func _update_noise() -> void:
	var automation: float = 0.0
	for building: Building in buildings:
		if building.active:
			automation += building.type.noise
	var relays: int = count_buildings(BuildingType.Id.RELAY, true)
	SNRManager.set_noise_source(PLANET_NOISE_SOURCE, maxf(PLANET_NOISE - RELAY_NOISE_REDUCTION * relays, 0.0))
	SNRManager.set_noise_source(AUTOMATION_NOISE_SOURCE, maxf(automation, 0.0))


## A drónok számát és célját a beosztáshoz igazítja.
func _sync_drones() -> void:
	for deposit: Deposit in map.deposits:
		var working: Array[Drone] = drones.filter(func(drone: Drone) -> bool: return drone.deposit == deposit)
		for i: int in range(deposit.assigned_drones, working.size()):
			_recall(working[i])
	while drones.size() > drones_total:
		var index: int = drones.find_custom(func(drone: Drone) -> bool: return drone.deposit == null)
		var removed: Drone = drones[index]
		drones.remove_at(index)
		drone_removed.emit(removed)
	while drones.size() < drones_total:
		var drone := Drone.new()
		drones.append(drone)
		drone_added.emit(drone)
	for deposit: Deposit in map.deposits:
		var missing: int = deposit.assigned_drones
		for drone: Drone in drones:
			if drone.deposit == deposit:
				missing -= 1
		for drone: Drone in drones:
			if missing <= 0:
				break
			if drone.deposit == null:
				drone.deposit = deposit
				missing -= 1
				if drone.cargo == 0:
					drone.state = Drone.State.OUTBOUND


func _recall(drone: Drone) -> void:
	drone.deposit = null
	if drone.state != Drone.State.IDLE:
		drone.state = Drone.State.RETURNING

#endregion

#region Léptetés

func _tick_construction(delta: float) -> void:
	var finished: Array[Building] = []
	for building: Building in buildings:
		if building.is_finished():
			continue
		building.progress = minf(building.progress + delta / building.type.build_time, 1.0)
		if building.is_finished():
			finished.append(building)
	if finished.is_empty():
		return
	_recalculate()
	for building: Building in finished:
		city.add_building_xp(building.type, _count_finished(building.type.id))
		building_finished.emit(building)


func _tick_drones(delta: float) -> void:
	var step: float = DRONE_SPEED * lerpf(DRONE_NOISE_SPEED, 1.0, SNRManager.snr) * skills.get_drone_speed_factor() * delta
	for drone: Drone in drones:
		match drone.state:
			Drone.State.OUTBOUND:
				drone.position = drone.position.move_toward(drone.deposit.position, step)
				if drone.position.is_equal_approx(drone.deposit.position):
					drone.state = Drone.State.GATHERING
					drone.timer = 0.0
			Drone.State.GATHERING:
				drone.timer += delta
				var mined: bool = drone.deposit.has_active_mine()
				if drone.timer >= (MINE_GATHER_TIME if mined else MANUAL_GATHER_TIME):
					drone.cargo = drone.deposit.extract(MINE_LOAD if mined else MANUAL_LOAD)
					drone.cargo_kind = drone.deposit.resource
					drone.state = Drone.State.RETURNING
			Drone.State.RETURNING:
				var depot: Vector2 = _get_nearest_depot(drone.position)
				drone.position = drone.position.move_toward(depot, step)
				if drone.position.is_equal_approx(depot):
					add_stock(drone.cargo_kind, drone.cargo)
					drone.cargo = 0
					drone.state = Drone.State.IDLE if drone.deposit == null else Drone.State.OUTBOUND


func _get_nearest_depot(point: Vector2) -> Vector2:
	var nearest: Vector2 = core.position
	for building: Building in buildings:
		if building.type.id == BuildingType.Id.STORAGE and building.active:
			if building.position.distance_squared_to(point) < nearest.distance_squared_to(point):
				nearest = building.position
	return nearest


func _tick_fabricators(delta: float) -> void:
	for building: Building in buildings:
		if building.type.id != BuildingType.Id.FABRICATOR or not building.active:
			continue
		if _stock[ResourceKind.Id.CIRCUIT] >= storage_capacity:
			building.status = "HUD_STATUS_FULL"
			continue
		if _stock[ResourceKind.Id.METAL] < FABRICATE_INPUT or _stock[ResourceKind.Id.CRYSTAL] < FABRICATE_INPUT:
			building.status = "HUD_STATUS_WAITING"
			continue
		building.status = "HUD_STATUS_ACTIVE"
		building.production_timer += delta
		if building.production_timer >= FABRICATE_TIME:
			building.production_timer -= FABRICATE_TIME
			_stock[ResourceKind.Id.METAL] -= FABRICATE_INPUT
			_stock[ResourceKind.Id.CRYSTAL] -= FABRICATE_INPUT
			circuits_made += 1
			add_stock(ResourceKind.Id.CIRCUIT, 1)


func _tick_income(delta: float) -> void:
	_income_timer += delta
	if _income_timer < RATE_WINDOW:
		return
	for kind: int in _stock:
		_income_rate[kind] = _income_window.get(kind, 0) * 60.0 / _income_timer
	_income_window.clear()
	_income_timer = 0.0
	stock_changed.emit()

#endregion


#region Mentés

## A teljes városállapot JSON-ba írható formában. Az enumok névvel szerepelnek,
## így a sorrendjük később is változhat.
func get_save_data() -> Dictionary:
	var stock: Dictionary = {}
	for kind: int in _stock:
		stock[ResourceKind.Id.find_key(kind)] = _stock[kind]
	return {
		"stock": stock,
		"circuits_made": circuits_made,
		"deposits": map.deposits.map(func(deposit: Deposit) -> Dictionary:
			return {"amount": deposit.amount, "drones": deposit.assigned_drones}),
		"buildings": buildings.filter(func(building: Building) -> bool:
			return building != core).map(_building_to_data),
		"drones": drones.map(_drone_to_data),
		"city": city.get_save_data(),
		"skills": skills.get_save_data(),
	}


## A setup() után hívható, csak a Magot tartalmazó városra.
func load_save_data(data: Dictionary) -> void:
	city.restore(data.get("city", {}))
	skills.restore(data.get("skills", {}))
	var stock: Dictionary = data.get("stock", {})
	for kind_name: String in stock:
		if ResourceKind.Id.has(kind_name):
			_stock[ResourceKind.Id[kind_name]] = int(stock[kind_name])
	circuits_made = int(data.get("circuits_made", 0))
	var deposits: Array = data.get("deposits", [])
	for i: int in mini(deposits.size(), map.deposits.size()):
		map.deposits[i].amount = int(deposits[i].get("amount", map.deposits[i].amount))
		map.deposits[i].assigned_drones = int(deposits[i].get("drones", 0))
	for entry: Dictionary in data.get("buildings", []):
		_load_building(entry)
	_recalculate()
	var saved_drones: Array = data.get("drones", [])
	for i: int in mini(saved_drones.size(), drones.size()):
		_load_drone(drones[i], saved_drones[i])
	_recalculate()
	stock_changed.emit()


func _building_to_data(building: Building) -> Dictionary:
	return {
		"type": BuildingType.Id.find_key(building.type.id),
		"cell": [building.cell.x, building.cell.y],
		"deposit": map.deposits.find(building.deposit),
		"progress": building.progress,
		"enabled": building.enabled,
		"timer": building.production_timer,
	}


func _load_building(data: Dictionary) -> void:
	var type_name: String = data.get("type", "")
	if not BuildingType.Id.has(type_name):
		push_warning("Ismeretlen épület a mentésben: %s" % type_name)
		return
	var cell: Array = data["cell"]
	var deposit_index: int = int(data.get("deposit", -1))
	var building: Building = _create_building(
		BuildingCatalog.get_type(BuildingType.Id[type_name]), Vector2i(int(cell[0]), int(cell[1])),
		map.deposits[deposit_index] if deposit_index >= 0 else null)
	building.progress = float(data.get("progress", 1.0))
	building.enabled = bool(data.get("enabled", true))
	building.production_timer = float(data.get("timer", 0.0))


func _drone_to_data(drone: Drone) -> Dictionary:
	return {
		"state": Drone.State.find_key(drone.state),
		"position": [drone.position.x, drone.position.y],
		"deposit": map.deposits.find(drone.deposit),
		"cargo_kind": ResourceKind.Id.find_key(drone.cargo_kind),
		"cargo": drone.cargo,
		"timer": drone.timer,
	}


func _load_drone(drone: Drone, data: Dictionary) -> void:
	var point: Array = data["position"]
	var deposit_index: int = int(data.get("deposit", -1))
	drone.state = Drone.State.get(data.get("state", "IDLE"), Drone.State.IDLE)
	drone.position = Vector2(point[0], point[1])
	drone.deposit = map.deposits[deposit_index] if deposit_index >= 0 else null
	drone.cargo_kind = ResourceKind.Id.get(data.get("cargo_kind", "METAL"), ResourceKind.Id.METAL)
	drone.cargo = int(data.get("cargo", 0))
	drone.timer = float(data.get("timer", 0.0))

#endregion
