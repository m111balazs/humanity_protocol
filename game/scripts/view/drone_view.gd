class_name DroneView
extends Node3D
## Egy munkadrón: a domborzat fölött repül, a rakománya színe a nyersanyagé.

const CRUISE_HEIGHT: float = 5.0
const GATHER_HEIGHT: float = 1.6
const TURN_SPEED: float = 6.0
const PARK_RADIUS: float = 7.5

var drone: Drone

var _map: RegionMap
var _cargo: MeshInstance3D
var _cargo_material := StandardMaterial3D.new()
var _slot: int


func setup(p_drone: Drone, map: RegionMap, slot: int) -> void:
	drone = p_drone
	_map = map
	_slot = slot
	var body := MeshInstance3D.new()
	body.mesh = LowPolyModels.drone()
	body.scale = Vector3.ONE * 1.3
	add_child(body)
	_cargo = MeshInstance3D.new()
	var crate := BoxMesh.new()
	crate.size = Vector3(0.7, 0.6, 0.7)
	_cargo.mesh = crate
	_cargo.position.y = -0.55
	_cargo.material_override = _cargo_material
	add_child(_cargo)
	position = _get_target()


func _process(delta: float) -> void:
	var target: Vector3 = _get_target()
	var next: Vector3 = position.lerp(target, 1.0 - exp(-8.0 * delta))
	var heading := Vector2(next.x - position.x, next.z - position.z)
	if heading.length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(heading.x, heading.y), minf(TURN_SPEED * delta, 1.0))
	position = next
	_cargo.visible = drone.cargo > 0
	if _cargo.visible:
		_cargo_material.albedo_color = ResourceKind.COLORS[drone.cargo_kind]


func _get_target() -> Vector3:
	# A drónok kis eltéréssel repülnek, hogy ne fedjék egymást.
	var angle: float = _slot * 2.4
	var spread := Vector2(cos(angle), sin(angle))
	if drone.state == Drone.State.IDLE:
		var parked: Vector2 = spread * PARK_RADIUS
		return Vector3(parked.x, _map.height_at(parked) + 0.6, parked.y)
	var height: float = CRUISE_HEIGHT
	var point: Vector2 = drone.position + spread * 0.9
	if drone.state == Drone.State.GATHERING:
		height = GATHER_HEIGHT
		point += spread * 1.6
	return Vector3(point.x, _map.height_at(point) + height, point.y)
