class_name BuildController
extends Node3D
## Egérkezelés a térképen: kijelölés, építési előnézet és lerakás.

signal selection_changed(building: Building, deposit: Deposit)
signal build_mode_changed(type: BuildingType)
## Fordítási kulcsot ad, vagy üres szöveget.
signal hint_changed(key: String)

const VALID_TINT: Color = Color(0.35, 0.95, 1.0)
const INVALID_TINT: Color = Color(1.0, 0.3, 0.2)
## Ennél nagyobb elmozdulás már kamerahúzás, nem kattintás.
const CLICK_TOLERANCE: float = 6.0

@export var hologram_shader: Shader

var build_type: BuildingType

var _colony: Colony
var _camera: Camera3D
var _views: Callable
var _ghost: MeshInstance3D
var _ghost_material: ShaderMaterial
var _press_position := Vector2.ZERO
var _hint: String = ""
var _has_selection: bool = false


## A views a kattintható nézetek listáját adja (BuildingView és DepositView).
func setup(colony: Colony, camera: Camera3D, views: Callable) -> void:
	_colony = colony
	_camera = camera
	_views = views
	_ghost_material = ShaderMaterial.new()
	_ghost_material.shader = hologram_shader
	_ghost = MeshInstance3D.new()
	_ghost.material_override = _ghost_material
	_ghost.visible = false
	add_child(_ghost)


func start_build(id: BuildingType.Id) -> void:
	build_type = BuildingCatalog.get_type(id)
	_ghost.mesh = LowPolyModels.building(id)
	_select(null, null)
	build_mode_changed.emit(build_type)


func cancel_build() -> void:
	if build_type == null:
		return
	build_type = null
	_ghost.visible = false
	_set_hint("")
	build_mode_changed.emit(null)


func _process(_delta: float) -> void:
	if build_type != null:
		_update_ghost()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"cancel"):
		# Ha nincs mit megszakítani, az Esc a szünetmenüé marad.
		if build_type != null:
			cancel_build()
		elif _has_selection:
			_select(null, null)
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.pressed:
		_press_position = event.position
		if event.button_index == MOUSE_BUTTON_LEFT:
			if build_type != null:
				_try_place(event.shift_pressed)
			else:
				_select_at(event.position)
	elif event.button_index == MOUSE_BUTTON_RIGHT and event.position.distance_to(_press_position) < CLICK_TOLERANCE:
		cancel_build()


func _get_ground_point(screen_position: Vector2) -> Vector3:
	return _colony.map.raycast(
		_camera.project_ray_origin(screen_position), _camera.project_ray_normal(screen_position))


func _update_ghost() -> void:
	var hit: Vector3 = _get_ground_point(get_viewport().get_mouse_position())
	_ghost.visible = hit != Vector3.INF
	if not _ghost.visible:
		return
	var point := Vector2(hit.x, hit.z)
	var error: String = _colony.get_placement_error(build_type, point)
	var center: Vector2 = _colony.map.cell_to_world(_colony.map.world_to_cell(point))
	var deposit: Deposit = _colony.get_deposit_near(point)
	if build_type.placement == BuildingType.Placement.DEPOSIT and deposit != null:
		center = deposit.position
	_ghost.position = Vector3(center.x, _colony.map.height_at(center) + 0.05, center.y)
	_ghost_material.set_shader_parameter(&"tint", VALID_TINT if error == "" else INVALID_TINT)
	_set_hint(error if error != "" else "HUD_BUILD_HINT")


func _try_place(keep_building: bool) -> void:
	var hit: Vector3 = _get_ground_point(get_viewport().get_mouse_position())
	if hit == Vector3.INF:
		return
	if _colony.place_building(build_type.id, Vector2(hit.x, hit.z)) != null and not keep_building:
		cancel_build()


## A sugárhoz legközelebbi eltalált nézetet választja ki. Az épület megelőzi a lelőhelyet.
func _select_at(screen_position: Vector2) -> void:
	var origin: Vector3 = _camera.project_ray_origin(screen_position)
	var direction: Vector3 = _camera.project_ray_normal(screen_position)
	var building: Building
	var deposit: Deposit
	var nearest: float = INF
	for view: Node3D in _views.call():
		var bounds: AABB = view.call(&"get_bounds")
		var hit: Variant = bounds.intersects_ray(origin, direction)
		if hit == null:
			continue
		var distance: float = origin.distance_to(hit)
		if view is BuildingView and (distance < nearest or building == null):
			building = (view as BuildingView).building
			nearest = distance
		elif view is DepositView and building == null and distance < nearest:
			deposit = (view as DepositView).deposit
			nearest = distance
	if building != null:
		deposit = building.deposit
	_select(building, deposit)


func _select(building: Building, deposit: Deposit) -> void:
	_has_selection = building != null or deposit != null
	selection_changed.emit(building, deposit)


func _set_hint(text: String) -> void:
	if text != _hint:
		_hint = text
		hint_changed.emit(text)
