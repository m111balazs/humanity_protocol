class_name RegionMap
extends RefCounted
## A Vörös lapály domborzata, rácsa és lelőhelyei.

const CELL_SIZE: float = 4.0
const CITY_RADIUS: float = 23.0
## A játszható terület fél oldalhossza.
const PLAY_HALF_SIZE: float = 80.0
## A domborzatháló túlnyúlik a játszható területen, hogy ne látszódjon a széle.
const TERRAIN_STEPS: int = 80
const TERRAIN_STEP_SIZE: float = 4.0
const TERRAIN_HALF_SIZE: float = TERRAIN_STEPS * TERRAIN_STEP_SIZE / 2.0
const MAX_BUILD_SLOPE: float = 2.6

var deposits: Array[Deposit] = []

var _heights: PackedFloat32Array = []


func _init(noise_seed: int = 442) -> void:
	deposits = [
		Deposit.new("DEPOSIT_WRECK", ResourceKind.Id.METAL, Vector2(33, 10), 700),
		Deposit.new("DEPOSIT_NEAR_CRYSTAL", ResourceKind.Id.CRYSTAL, Vector2(-26, -24), 700),
		Deposit.new("DEPOSIT_IRON_RIDGE", ResourceKind.Id.METAL, Vector2(48, -42), 2500),
		Deposit.new("DEPOSIT_MIST_CRYSTAL", ResourceKind.Id.CRYSTAL, Vector2(-60, 18), 2500),
		Deposit.new("DEPOSIT_SOUTH_CRYSTAL", ResourceKind.Id.CRYSTAL, Vector2(14, 62), 2500),
		Deposit.new("DEPOSIT_PROBE_GRAVEYARD", ResourceKind.Id.METAL, Vector2(-14, -68), 2500),
	]
	_generate_heights(noise_seed)


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell) * CELL_SIZE


func world_to_cell(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL_SIZE).round())


func is_inside(point: Vector2) -> bool:
	return absf(point.x) <= PLAY_HALF_SIZE and absf(point.y) <= PLAY_HALF_SIZE


func vertex_height(ix: int, iz: int) -> float:
	var x: int = clampi(ix, 0, TERRAIN_STEPS)
	var z: int = clampi(iz, 0, TERRAIN_STEPS)
	return _heights[z * (TERRAIN_STEPS + 1) + x]


## A háló háromszögeivel pontosan egyező magasság.
func height_at(point: Vector2) -> float:
	var local: Vector2 = (point + Vector2.ONE * TERRAIN_HALF_SIZE) / TERRAIN_STEP_SIZE
	var ix: int = floori(local.x)
	var iz: int = floori(local.y)
	var u: float = local.x - ix
	var v: float = local.y - iz
	var h10: float = vertex_height(ix + 1, iz)
	var h01: float = vertex_height(ix, iz + 1)
	if u + v <= 1.0:
		var h00: float = vertex_height(ix, iz)
		return h00 + (h10 - h00) * u + (h01 - h00) * v
	var h11: float = vertex_height(ix + 1, iz + 1)
	return h11 + (h01 - h11) * (1.0 - u) + (h10 - h11) * (1.0 - v)


func slope_at_cell(cell: Vector2i) -> float:
	var center: Vector2 = cell_to_world(cell)
	var lowest: float = INF
	var highest: float = -INF
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var height: float = height_at(center + corner * CELL_SIZE * 0.5)
		lowest = minf(lowest, height)
		highest = maxf(highest, height)
	return highest - lowest


## A sugár (kamera) és a domborzat metszéspontja, vagy Vector3.INF.
func raycast(origin: Vector3, direction: Vector3) -> Vector3:
	var step: float = 1.0
	var previous: Vector3 = origin
	for i: int in 600:
		var current: Vector3 = previous + direction * step
		if current.y <= height_at(Vector2(current.x, current.z)):
			for j: int in 8:
				var middle: Vector3 = (previous + current) * 0.5
				if middle.y <= height_at(Vector2(middle.x, middle.z)):
					current = middle
				else:
					previous = middle
			return current
		previous = current
	return Vector3.INF


func _generate_heights(noise_seed: int) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = noise_seed
	noise.frequency = 0.022
	noise.fractal_octaves = 3
	var side: int = TERRAIN_STEPS + 1
	_heights.resize(side * side)
	for iz: int in side:
		for ix: int in side:
			var point := Vector2(ix, iz) * TERRAIN_STEP_SIZE - Vector2.ONE * TERRAIN_HALF_SIZE
			var distance: float = point.length()
			var height: float = maxf(noise.get_noise_2dv(point) + 0.15, -0.1) * 16.0
			# A térkép peremén hegyek zárják le a látványt.
			height += smoothstep(PLAY_HALF_SIZE, TERRAIN_HALF_SIZE, distance) * 14.0
			height *= smoothstep(CITY_RADIUS + 3.0, CITY_RADIUS + 26.0, distance)
			for deposit: Deposit in deposits:
				height *= smoothstep(Deposit.RADIUS + 1.0, Deposit.RADIUS + 14.0, point.distance_to(deposit.position))
			_heights[iz * side + ix] = height
