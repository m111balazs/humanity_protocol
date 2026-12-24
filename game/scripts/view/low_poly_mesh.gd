class_name LowPolyMesh
extends RefCounted
## Alaptestekből épít egyetlen, lapos árnyalású, csúcsszínezett hálót.
## Az ideiglenes grafika innen jön, később kész modellek váltják.

static var _matte: StandardMaterial3D
static var _glow: StandardMaterial3D

var _matte_tool: SurfaceTool = _new_tool()
var _glow_tool: SurfaceTool = _new_tool()
var _has_matte: bool = false
var _has_glow: bool = false


static func get_matte_material() -> StandardMaterial3D:
	if _matte == null:
		_matte = StandardMaterial3D.new()
		_matte.vertex_color_use_as_albedo = true
		_matte.vertex_color_is_srgb = true
		_matte.roughness = 0.9
	return _matte


static func get_glow_material() -> StandardMaterial3D:
	if _glow == null:
		_glow = StandardMaterial3D.new()
		_glow.vertex_color_use_as_albedo = true
		_glow.vertex_color_is_srgb = true
		_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow.albedo_color = Color(1.1, 1.1, 1.1)
	return _glow


func box(center: Vector3, size: Vector3, color: Color, glow: bool = false, yaw: float = 0.0) -> LowPolyMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return add(mesh, Transform3D(Basis(Vector3.UP, yaw), center), color, glow)


## Hasáb vagy csonkakúp; a base az alja közepe.
func prism(base: Vector3, bottom: float, top: float, height: float, sides: int, color: Color, glow: bool = false) -> LowPolyMesh:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 0
	return add(mesh, Transform3D(Basis.IDENTITY, base + Vector3.UP * height * 0.5), color, glow)


func blob(center: Vector3, size: Vector3, color: Color, glow: bool = false) -> LowPolyMesh:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 2
	return add(mesh, Transform3D(Basis.from_scale(size), center), color, glow)


func add(mesh: PrimitiveMesh, transform: Transform3D, color: Color, glow: bool = false) -> LowPolyMesh:
	var tool: SurfaceTool = _glow_tool if glow else _matte_tool
	var arrays: Array = mesh.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for index: int in indices:
		tool.set_color(color)
		tool.set_smooth_group(-1)
		tool.add_vertex(transform * vertices[index])
	_has_glow = _has_glow or glow
	_has_matte = _has_matte or not glow
	return self


func commit() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if _has_matte:
		_matte_tool.generate_normals()
		_matte_tool.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, get_matte_material())
	if _has_glow:
		_glow_tool.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, get_glow_material())
	return mesh


static func _new_tool() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	return tool
