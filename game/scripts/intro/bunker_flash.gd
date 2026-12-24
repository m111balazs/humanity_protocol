class_name BunkerFlash
extends Node3D
## Egy pillanatnyi emlék: repedő vasbeton mennyezet, vörös vészfény.

const CONCRETE: Color = Color("6f6a70")
const CRACK_COLOR: Color = Color("120a0d")

var camera := Camera3D.new()


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 2187
	var m := LowPolyMesh.new()
	for x: int in range(-3, 4):
		for z: int in range(-3, 4):
			var sag: float = random.randf_range(0.0, 0.25) + (0.7 if absi(x + z) <= 1 and absi(x) < 3 else 0.0) * random.randf()
			var slab := BoxMesh.new()
			slab.size = Vector3(2.94, 0.6, 2.94)
			var tilt := Basis.from_euler(Vector3(random.randf_range(-0.07, 0.07), 0, random.randf_range(-0.07, 0.07)) * (1.0 + sag * 2.0))
			m.add(slab, Transform3D(tilt, Vector3(x * 3.0, 4.6 - sag, z * 3.0)), CONCRETE.darkened(random.randf() * 0.25))
	for side: float in [-1.0, 1.0]:
		m.box(Vector3(side * 10.0, 1.0, 0), Vector3(0.6, 9.0, 22.0), CONCRETE.darkened(0.3))
		m.box(Vector3(0, 1.0, side * 10.0), Vector3(22.0, 9.0, 0.6), CONCRETE.darkened(0.3))
	for x: float in [-6.0, 0.0, 6.0]:
		m.box(Vector3(x, 4.0, 0), Vector3(0.7, 0.8, 24.0), CONCRETE.darkened(0.35))
	# A repedés cikcakkja a mennyezeten, belőle ágakkal.
	var point := Vector3(-7.0, 3.55, -4.5)
	while point.x < 7.0:
		var next: Vector3 = point + Vector3(random.randf_range(0.5, 1.1), random.randf_range(-0.05, 0.05), random.randf_range(-0.9, 1.3))
		_crack(m, point, next, random.randf_range(0.1, 0.3))
		if random.randf() < 0.6:
			_crack(m, next, next + Vector3(random.randf_range(-0.8, 0.8), 0, random.randf_range(-2.2, 2.2)), 0.07)
		point = next
	for i: int in 46:
		var chunk := Vector3(random.randf_range(-3.5, 3.5), random.randf_range(0.6, 3.4), random.randf_range(-3.5, 2.0))
		m.blob(chunk, Vector3.ONE * random.randf_range(0.06, 0.5), CONCRETE.darkened(random.randf() * 0.4))
	var view := MeshInstance3D.new()
	view.mesh = m.commit()
	add_child(view)
	_add_light(Vector3(-3.5, 1.4, -4.0), Color(1.0, 0.08, 0.04), 9.0)
	_add_light(Vector3(4.0, 2.0, 1.5), Color(1.0, 0.16, 0.08), 4.0)
	camera.fov = 74.0
	camera.position = Vector3(0.6, 0.2, 3.2)
	camera.rotation = Vector3(0.85, 0.12, 0.16)
	add_child(camera)


func _add_light(point: Vector3, color: Color, energy: float) -> void:
	var light := OmniLight3D.new()
	light.position = point
	light.light_color = color
	light.light_energy = energy
	light.omni_range = 13.0
	light.shadow_enabled = true
	add_child(light)


static func _crack(m: LowPolyMesh, from: Vector3, to: Vector3, width: float) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, 0.5, from.distance_to(to) + width * 0.5)
	m.add(mesh, Transform3D(Basis.looking_at(to - from), (from + to) * 0.5), CRACK_COLOR)
