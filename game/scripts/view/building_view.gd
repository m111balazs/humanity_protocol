class_name BuildingView
extends Node3D
## Egy épület megjelenítése: építés közben kiemelkedik a talajból, kikapcsolva elsötétül.

const INACTIVE_TINT: Color = Color(0.35, 0.33, 0.38)

static var _inactive_material: StandardMaterial3D

var building: Building

var _mesh: MeshInstance3D
var _marker: Label3D


func setup(p_building: Building, ground_height: float) -> void:
	building = p_building
	position = Vector3(building.position.x, ground_height, building.position.y)
	_mesh = MeshInstance3D.new()
	_mesh.mesh = LowPolyModels.building(building.type.id)
	add_child(_mesh)
	_marker = Label3D.new()
	_marker.text = "!"
	_marker.modulate = LowPolyModels.AMBER
	_marker.font_size = 160
	_marker.outline_size = 40
	_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marker.no_depth_test = true
	_marker.position.y = _mesh.mesh.get_aabb().size.y + 1.4
	add_child(_marker)
	refresh()


func _process(_delta: float) -> void:
	if not building.is_finished():
		_mesh.scale.y = lerpf(0.08, 1.0, building.progress)
	elif _mesh.scale.y < 1.0:
		_mesh.scale.y = 1.0


## A működési állapot változásakor hívandó.
func refresh() -> void:
	var dark: bool = building.is_finished() and not building.active
	_mesh.material_override = _get_inactive_material() if dark else null
	_marker.visible = dark and building.enabled


func get_bounds() -> AABB:
	return global_transform * _mesh.mesh.get_aabb()


static func _get_inactive_material() -> StandardMaterial3D:
	if _inactive_material == null:
		_inactive_material = StandardMaterial3D.new()
		_inactive_material.vertex_color_use_as_albedo = true
		_inactive_material.vertex_color_is_srgb = true
		_inactive_material.albedo_color = INACTIVE_TINT
	return _inactive_material
