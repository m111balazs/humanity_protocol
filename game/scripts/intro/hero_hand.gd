class_name HeroHand
extends Node3D
## A hős bal keze a talajon. Felfelé pergő szemcsékből áll össze (vault/01_Lore/02_Nyito_cinematik.md).

const SKIN: Color = Color("c08a70")
const SLEEVE: Color = Color("3b3444")
const GRAIN_COUNT: int = 2600
const STRAY_COUNT: int = 500
const GRAIN_SIZE: float = 0.011
## Az ujjak töve és az ízek hossza.
const FINGERS: Array[Dictionary] = [
	{"base": Vector3(-0.155, 0.12, -0.19), "yaw": 0.16, "bones": [0.14, 0.1, 0.075], "width": 0.066},
	{"base": Vector3(-0.053, 0.125, -0.21), "yaw": 0.05, "bones": [0.17, 0.12, 0.085], "width": 0.074},
	{"base": Vector3(0.053, 0.125, -0.21), "yaw": -0.05, "bones": [0.18, 0.13, 0.09], "width": 0.076},
	{"base": Vector3(0.155, 0.12, -0.19), "yaw": -0.17, "bones": [0.16, 0.11, 0.08], "width": 0.072},
	{"base": Vector3(0.19, 0.09, 0.08), "yaw": -0.85, "bones": [0.15, 0.12], "width": 0.085},
]
const REST_BEND: Array[float] = [0.16, -0.3, -0.34]
const CURL_BEND: Array[float] = [0.3, -0.75, -0.8]

var _body := ShaderMaterial.new()
var _grains := ShaderMaterial.new()
var _grain_view := MultiMeshInstance3D.new()
var _parts: Array[MeshInstance3D] = []
var _joints: Array[Array] = []


func _ready() -> void:
	_body.shader = preload("res://shaders/hologram_body.gdshader")
	_grains.shader = preload("res://shaders/assembling_grains.gdshader")
	_add_part(self, LowPolyMesh.new().add(_block(0.2, 0.13, 0.4), Transform3D(Basis.IDENTITY, Vector3(0, 0.1, 0)), SKIN) \
		.add(_block(0.17, 0.11, 0.16), Transform3D(Basis.IDENTITY, Vector3(0, 0.1, 0.24)), SKIN))
	var forearm := CylinderMesh.new()
	forearm.top_radius = 0.13
	forearm.bottom_radius = 0.19
	forearm.height = 1.5
	forearm.radial_segments = 7
	forearm.rings = 0
	_add_part(self, LowPolyMesh.new().add(forearm, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0 + 0.1), Vector3(0, 0.2, 1.02)), SLEEVE))
	for finger: Dictionary in FINGERS:
		_add_finger(finger)
	set_curl(0.0)
	_create_grains()
	set_assembly(0.0, 0.0)


## Az assemble a szemcsék útja, a solidity a tömör test aránya.
func set_assembly(assemble: float, solidity: float) -> void:
	_grains.set_shader_parameter(&"assemble", assemble)
	_grains.set_shader_parameter(&"absorbed", smoothstep(0.4, 1.0, solidity))
	_body.set_shader_parameter(&"solidity", solidity)
	_grain_view.visible = assemble > 0.0 and solidity < 1.0
	for part: MeshInstance3D in _parts:
		part.visible = solidity > 0.0


## 0.0 a nyugvó, 1.0 a talajba markoló kéz.
func set_curl(amount: float) -> void:
	for joints: Array in _joints:
		for i: int in joints.size():
			(joints[i] as Node3D).rotation.x = lerpf(REST_BEND[i], CURL_BEND[i], amount)


func _add_finger(finger: Dictionary) -> void:
	var root := Node3D.new()
	root.position = finger["base"]
	root.rotation.y = finger["yaw"]
	add_child(root)
	var parent: Node3D = root
	var joints: Array[Node3D] = []
	var bones: Array = finger["bones"]
	for i: int in bones.size():
		var length: float = bones[i]
		var width: float = finger["width"] * (1.0 - i * 0.1)
		var joint := Node3D.new()
		if i > 0:
			joint.position.z = -float(bones[i - 1])
		parent.add_child(joint)
		_add_part(joint, LowPolyMesh.new().add(
			_block(width * 0.5, width * 0.92, length * 1.06), Transform3D(Basis.IDENTITY, Vector3(0, 0, -length * 0.5)), SKIN.lightened(i * 0.03)))
		joints.append(joint)
		parent = joint
	_joints.append(joints)


func _add_part(parent: Node3D, builder: LowPolyMesh) -> void:
	var part := MeshInstance3D.new()
	part.mesh = builder.commit()
	part.material_override = _body
	parent.add_child(part)
	_parts.append(part)


static func _block(half_width: float, height: float, length: float) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(half_width * 2.0, height, length)
	return mesh


func _create_grains() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 12
	var triangles := PackedVector3Array()
	var areas := PackedFloat32Array()
	for part: MeshInstance3D in _parts:
		var to_hand: Transform3D = _get_transform_in_hand(part)
		var faces: PackedVector3Array = part.mesh.get_faces()
		for i: int in range(0, faces.size(), 3):
			var a: Vector3 = to_hand * faces[i]
			var b: Vector3 = to_hand * faces[i + 1]
			var c: Vector3 = to_hand * faces[i + 2]
			triangles.append_array([a, b, c])
			areas.append((b - a).cross(c - a).length())
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * GRAIN_SIZE
	var grains := MultiMesh.new()
	grains.transform_format = MultiMesh.TRANSFORM_3D
	grains.use_custom_data = true
	grains.mesh = cube
	grains.instance_count = GRAIN_COUNT + STRAY_COUNT
	for i: int in grains.instance_count:
		var triangle: int = random.rand_weighted(areas) * 3
		var u: float = sqrt(random.randf())
		var v: float = random.randf()
		var point: Vector3 = triangles[triangle] * (1.0 - u) + triangles[triangle + 1] * u * (1.0 - v) + triangles[triangle + 2] * u * v
		var is_stray: bool = i >= GRAIN_COUNT
		# Az ujjhegyektől a kar felé épül fel.
		var delay: float = clampf((point.z + 0.6) / 2.2 + random.randf_range(-0.12, 0.2), 0.0, 1.0)
		grains.set_instance_transform(i, Transform3D(Basis.IDENTITY, point))
		grains.set_instance_custom_data(i, Color(random.randf() if is_stray else delay, random.randf(), 1.0 if is_stray else 0.0))
	_grain_view.multimesh = grains
	_grain_view.material_override = _grains
	_grain_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_grain_view)


func _get_transform_in_hand(node: Node3D) -> Transform3D:
	var result := Transform3D.IDENTITY
	var current: Node3D = node
	while current != self:
		result = current.transform * result
		current = current.get_parent_node_3d()
	return result
