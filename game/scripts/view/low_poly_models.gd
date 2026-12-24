class_name LowPolyModels
extends RefCounted
## Az ideiglenes low poly modellek. A végleges grafika ezt a fájlt váltja ki.

const HULL: Color = Color("b3aba3")
const DARK: Color = Color("4a4350")
const RUST: Color = Color("a8593a")
const PANEL: Color = Color("2f4d7a")
const CYAN: Color = Color("4fdcf5")
const AMBER: Color = Color("ffa02e")
const LIME: Color = Color("b6e36a")
const CRYSTAL: Color = Color("3fb4d0")
## A díszítő kristályok tompábbak, hogy a lelőhelyek kitűnjenek.
const WILD_CRYSTAL: Color = Color("8a7f96")

static var _buildings: Dictionary[int, ArrayMesh] = {}


static func building(id: BuildingType.Id) -> ArrayMesh:
	if not _buildings.has(id):
		_buildings[id] = _create_building(id)
	return _buildings[id]


static func _create_building(id: BuildingType.Id) -> ArrayMesh:
	var m := LowPolyMesh.new()
	match id:
		BuildingType.Id.CORE:
			m.prism(Vector3.ZERO, 5.8, 5.2, 0.8, 8, DARK)
			m.prism(Vector3(0, 0.8, 0), 4.2, 3.2, 2.6, 8, HULL)
			m.prism(Vector3(0, 3.4, 0), 3.3, 3.3, 0.35, 8, CYAN, true)
			m.prism(Vector3(0, 3.75, 0), 3.0, 1.2, 2.2, 8, HULL)
			m.prism(Vector3(0, 5.95, 0), 0.5, 0.2, 3.4, 6, DARK)
			m.blob(Vector3(0, 9.7, 0), Vector3.ONE * 1.1, CYAN, true)
			for i: int in 4:
				var angle: float = PI / 4.0 + i * PI / 2.0
				var offset := Vector3(cos(angle), 0, sin(angle)) * 4.6
				m.prism(offset, 0.8, 0.7, 2.0, 6, RUST)
				m.prism(offset + Vector3.UP * 2.0, 0.7, 0.1, 0.7, 6, DARK)
		BuildingType.Id.SOLAR:
			for side: float in [-0.85, 0.85]:
				m.box(Vector3(side, 0.5, 0), Vector3(0.2, 1.0, 0.2), DARK)
				var plate := BoxMesh.new()
				plate.size = Vector3(1.5, 0.12, 3.1)
				var tilt := Transform3D(Basis(Vector3.BACK, 0.35), Vector3(side, 1.15, 0))
				m.add(plate, tilt, PANEL)
				plate = BoxMesh.new()
				plate.size = Vector3(1.55, 0.05, 0.08)
				m.add(plate, tilt.translated_local(Vector3(0, 0.08, 0)), CYAN, true)
		BuildingType.Id.HUB:
			m.box(Vector3(0, 0.2, 0), Vector3(3.4, 0.4, 3.4), DARK)
			m.box(Vector3(0, 1.1, -0.4), Vector3(3.0, 1.5, 2.2), HULL)
			m.box(Vector3(0, 2.0, -0.4), Vector3(2.4, 0.4, 1.7), RUST)
			for x: float in [-0.9, 0.0, 0.9]:
				m.box(Vector3(x, 0.85, 0.72), Vector3(0.6, 0.8, 0.1), AMBER, true)
		BuildingType.Id.STORAGE:
			m.box(Vector3(0, 0.15, 0), Vector3(3.4, 0.3, 3.4), DARK)
			m.box(Vector3(-0.8, 0.95, -0.7), Vector3(1.4, 1.3, 1.6), RUST)
			m.box(Vector3(0.8, 0.95, -0.7), Vector3(1.4, 1.3, 1.6), Color("6b7f8c"))
			m.box(Vector3(0, 2.1, -0.7), Vector3(1.4, 1.0, 1.6), HULL)
			m.box(Vector3(0.6, 0.7, 0.95), Vector3(1.8, 0.8, 1.0), Color("8c6b4f"))
		BuildingType.Id.FABRICATOR:
			m.box(Vector3(0, 0.9, 0), Vector3(3.3, 1.8, 2.6), DARK)
			m.box(Vector3(0, 1.95, 0), Vector3(2.7, 0.3, 2.0), HULL)
			m.prism(Vector3(-1.0, 1.8, -0.7), 0.4, 0.3, 2.2, 6, RUST)
			m.prism(Vector3(-0.1, 1.8, -0.7), 0.4, 0.3, 1.7, 6, RUST)
			m.box(Vector3(0, 0.9, 1.32), Vector3(2.6, 0.35, 0.06), LIME, true)
		BuildingType.Id.FILTER:
			m.prism(Vector3.ZERO, 1.7, 1.5, 0.5, 6, DARK)
			m.prism(Vector3(0, 0.5, 0), 0.5, 0.5, 2.6, 6, HULL)
			for y: float in [1.0, 1.7, 2.4]:
				m.prism(Vector3(0, y, 0), 1.25 - y * 0.2, 1.25 - y * 0.2, 0.18, 6, CYAN, true)
		BuildingType.Id.RELAY:
			m.prism(Vector3.ZERO, 1.7, 1.4, 0.6, 6, DARK)
			m.prism(Vector3(0, 0.6, 0), 0.75, 0.25, 7.0, 4, HULL)
			m.prism(Vector3(0, 3.6, 0), 1.0, 1.0, 0.2, 6, RUST)
			m.prism(Vector3(0, 6.2, 0), 0.3, 1.5, 0.6, 8, RUST)
			m.blob(Vector3(0, 8.0, 0), Vector3.ONE * 0.8, CYAN, true)
		BuildingType.Id.MINE:
			for corner: Vector3 in [Vector3(-1.5, 0, -1.5), Vector3(1.5, 0, -1.5), Vector3(-1.5, 0, 1.5), Vector3(1.5, 0, 1.5)]:
				m.box(corner + Vector3.UP * 1.6, Vector3(0.35, 3.2, 0.35), DARK)
			m.box(Vector3(0, 3.3, 0), Vector3(3.8, 0.5, 3.8), RUST)
			m.prism(Vector3(0, 3.5, 0), 1.0, 0.8, 1.4, 6, HULL)
			m.prism(Vector3(0, 0.1, 0), 0.1, 0.7, 3.0, 6, HULL)
			m.box(Vector3(0, 3.3, 1.92), Vector3(2.4, 0.2, 0.06), AMBER, true)
	return m.commit()


static func deposit(resource: ResourceKind.Id, noise_seed: int) -> ArrayMesh:
	var m := LowPolyMesh.new()
	var random := RandomNumberGenerator.new()
	random.seed = noise_seed
	for i: int in 11:
		var angle: float = i * TAU / 11.0 + random.randf_range(-0.2, 0.2)
		var center := Vector3(cos(angle), 0, sin(angle)) * random.randf_range(2.8, 4.8)
		if resource == ResourceKind.Id.CRYSTAL:
			_crystal(m, center, random.randf_range(1.8, 4.2), random)
		else:
			m.blob(center + Vector3.UP * 0.3, Vector3(1.8, 1.4, 1.6) * random.randf_range(0.6, 1.2), Color("9c5b3c").darkened(random.randf() * 0.3))
			m.blob(center + Vector3(0.4, 0.9, 0.2), Vector3.ONE * 0.5, Color("e8a878"))
	return m.commit()


## A flotta lezuhant szondája, amelyet a hős a saját kapszulájának hisz.
static func wreck() -> ArrayMesh:
	var m := LowPolyMesh.new()
	var hull := CylinderMesh.new()
	hull.bottom_radius = 1.5
	hull.top_radius = 0.9
	hull.height = 5.5
	hull.radial_segments = 7
	hull.rings = 0
	m.add(hull, Transform3D(Basis(Vector3(0.3, 0, 1).normalized(), 1.2), Vector3(0.5, 1.2, -3.4)), HULL)
	m.box(Vector3(-3.5, 0.4, 0.5), Vector3(2.0, 0.2, 1.4), HULL, false, 0.6)
	m.box(Vector3(3.6, 0.5, 1.6), Vector3(1.6, 0.9, 0.3), DARK, false, -0.5)
	m.box(Vector3(1.0, 0.3, 3.8), Vector3(1.4, 0.5, 1.0), RUST, false, 0.9)
	m.box(Vector3(-2.4, 0.3, 3.0), Vector3(1.0, 0.6, 0.8), DARK, false, 0.2)
	m.blob(Vector3(2.7, 0.8, -3.3), Vector3.ONE * 0.9, AMBER, true)
	return m.commit()


static func drone() -> ArrayMesh:
	var m := LowPolyMesh.new()
	m.box(Vector3.ZERO, Vector3(0.7, 0.3, 0.9), HULL)
	m.box(Vector3(0, 0.02, 0.47), Vector3(0.4, 0.12, 0.05), CYAN, true)
	for corner: Vector3 in [Vector3(-0.6, 0.1, -0.5), Vector3(0.6, 0.1, -0.5), Vector3(-0.6, 0.1, 0.5), Vector3(0.6, 0.1, 0.5)]:
		m.prism(corner, 0.32, 0.32, 0.08, 6, DARK)
	return m.commit()


static func rock() -> ArrayMesh:
	return LowPolyMesh.new().blob(Vector3(0, 0.2, 0), Vector3(1.6, 1.2, 1.3), Color("7a4238")).commit()


static func wild_crystal() -> ArrayMesh:
	var m := LowPolyMesh.new()
	var random := RandomNumberGenerator.new()
	random.seed = 12
	for i: int in 3:
		_crystal(m, Vector3(i * 0.5 - 0.5, 0, (i % 2) * 0.5), 0.7 + i * 0.4, random, true)
	return m.commit()


static func _crystal(m: LowPolyMesh, base: Vector3, height: float, random: RandomNumberGenerator, wild: bool = false) -> void:
	var tilt := Basis(Vector3(random.randf_range(-1, 1), 0, random.randf_range(-1, 1)).normalized(), random.randf_range(0.0, 0.35))
	var color: Color = (WILD_CRYSTAL if wild else CRYSTAL).lightened(random.randf() * 0.2)
	var shaft := CylinderMesh.new()
	shaft.bottom_radius = height * 0.16
	shaft.top_radius = height * 0.2
	shaft.height = height
	shaft.radial_segments = 5
	shaft.rings = 0
	m.add(shaft, Transform3D(tilt, base + tilt.y * height * 0.45), color)
	var tip := CylinderMesh.new()
	tip.bottom_radius = height * 0.2
	tip.top_radius = 0.0
	tip.height = height * 0.4
	tip.radial_segments = 5
	tip.rings = 0
	m.add(tip, Transform3D(tilt, base + tilt.y * height * 1.15), color.lightened(0.2), not wild)
