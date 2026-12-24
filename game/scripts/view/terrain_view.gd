class_name TerrainView
extends Node3D
## A domborzat hálója, a szórt sziklák és kristályok, valamint a lefedettség kirajzolása.

const MAX_COVERAGE_NODES: int = 32
const LOW_COLOR: Color = Color("8c4636")
const HIGH_COLOR: Color = Color("d08a58")
const CITY_COLOR: Color = Color("7b5a52")
const SCATTER_COUNT: int = 300

@export var ground_shader: Shader

var _material: ShaderMaterial


func setup(map: RegionMap) -> void:
	_material = ShaderMaterial.new()
	_material.shader = ground_shader
	_material.set_shader_parameter(&"cell_size", RegionMap.CELL_SIZE)
	_material.set_shader_parameter(&"city_radius", RegionMap.CITY_RADIUS)
	var ground := MeshInstance3D.new()
	ground.mesh = _create_ground(map)
	ground.material_override = _material
	add_child(ground)
	_scatter(map, LowPolyModels.rock(), 1)
	_scatter(map, LowPolyModels.wild_crystal(), 2)


func set_grid_visible(grid_visible: bool) -> void:
	_material.set_shader_parameter(&"grid_strength", 1.0 if grid_visible else 0.0)


func update_coverage(buildings: Array[Building]) -> void:
	var nodes := PackedVector3Array()
	for building: Building in buildings:
		if building.active and building.type.coverage_radius > 0.0 and nodes.size() < MAX_COVERAGE_NODES:
			nodes.append(Vector3(building.position.x, building.position.y, building.type.coverage_radius))
	_material.set_shader_parameter(&"coverage_count", nodes.size())
	nodes.resize(MAX_COVERAGE_NODES)
	_material.set_shader_parameter(&"coverage_nodes", nodes)


func _create_ground(map: RegionMap) -> ArrayMesh:
	var random := RandomNumberGenerator.new()
	random.seed = 1
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iz: int in RegionMap.TERRAIN_STEPS:
		for ix: int in RegionMap.TERRAIN_STEPS:
			var a: Vector3 = _vertex(map, ix, iz)
			var b: Vector3 = _vertex(map, ix + 1, iz)
			var c: Vector3 = _vertex(map, ix, iz + 1)
			var d: Vector3 = _vertex(map, ix + 1, iz + 1)
			_add_triangle(tool, a, b, c, random)
			_add_triangle(tool, b, d, c, random)
	tool.generate_normals()
	return tool.commit()


func _vertex(map: RegionMap, ix: int, iz: int) -> Vector3:
	return Vector3(
		ix * RegionMap.TERRAIN_STEP_SIZE - RegionMap.TERRAIN_HALF_SIZE,
		map.vertex_height(ix, iz),
		iz * RegionMap.TERRAIN_STEP_SIZE - RegionMap.TERRAIN_HALF_SIZE)


func _add_triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, random: RandomNumberGenerator) -> void:
	var center: Vector3 = (a + b + c) / 3.0
	var color: Color = LOW_COLOR.lerp(HIGH_COLOR, clampf(center.y / 11.0, 0.0, 1.0))
	if Vector2(center.x, center.z).length() < RegionMap.CITY_RADIUS + 2.0:
		color = CITY_COLOR
	color = color.lightened(random.randf() * 0.07)
	for vertex: Vector3 in [a, b, c]:
		tool.set_color(color.srgb_to_linear())
		tool.set_smooth_group(-1)
		tool.add_vertex(vertex)


func _scatter(map: RegionMap, mesh: Mesh, scatter_seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = scatter_seed
	var transforms: Array[Transform3D] = []
	for i: int in SCATTER_COUNT:
		var limit: float = RegionMap.PLAY_HALF_SIZE * 1.4
		var point := Vector2(random.randf_range(-limit, limit), random.randf_range(-limit, limit))
		var basis := Basis(Vector3.UP, random.randf() * TAU).scaled(Vector3.ONE * random.randf_range(0.5, 1.5))
		if point.length() < RegionMap.CITY_RADIUS + 4.0:
			continue
		if map.deposits.any(func(deposit: Deposit) -> bool: return deposit.position.distance_to(point) < Deposit.RADIUS + 2.0):
			continue
		transforms.append(Transform3D(basis, Vector3(point.x, map.height_at(point), point.y)))
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for i: int in transforms.size():
		multimesh.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	add_child(instance)
