class_name MacroMap
extends Node3D
## A városmenedzsment nézete: összeköti a szimulációt, a 3D nézeteket és a kezelőfelületet.

const LABEL_REFRESH_TIME: float = 0.5

var map := RegionMap.new()

var _building_views: Dictionary[Building, BuildingView] = {}
var _deposit_views: Array[DepositView] = []
var _drone_views: Dictionary[Drone, DroneView] = {}
var _drone_slot: int = 0
var _label_timer: float = 0.0

@onready var colony: Colony = $Colony
@onready var objectives: Objectives = $Objectives
@onready var hud: Hud = $Hud
@onready var camera: MacroCamera = $MacroCamera
@onready var controller: BuildController = $BuildController
@onready var _terrain: TerrainView = $Terrain
@onready var _views: Node3D = $Views
@onready var _noise_rect: ColorRect = $NoiseLayer/Noise


func _ready() -> void:
	CameraModeManager.set_mode(CameraModeManager.Mode.MACRO_MAP)
	SNRManager.reset()
	GameState.reset()
	GameState.selected_region_id = GameState.REGION_COUNT
	_terrain.setup(map)
	for i: int in map.deposits.size():
		var view := DepositView.new()
		_views.add_child(view)
		view.setup(map.deposits[i], map.height_at(map.deposits[i].position), i)
		_deposit_views.append(view)
	colony.building_added.connect(_on_building_added)
	colony.building_removed.connect(_on_building_removed)
	colony.drone_added.connect(_on_drone_added)
	colony.drone_removed.connect(_on_drone_removed)
	colony.network_changed.connect(_on_network_changed)
	SNRManager.snr_changed.connect(_on_snr_changed)
	colony.setup(map)
	objectives.setup(colony)
	controller.setup(colony, camera, _get_selectable_views)
	hud.setup(colony, objectives)
	hud.build_bar.build_requested.connect(controller.start_build)
	controller.hint_changed.connect(hud.build_bar.set_hint)
	controller.selection_changed.connect(hud.selection_panel.show_selection)
	controller.build_mode_changed.connect(func(type: BuildingType) -> void: _terrain.set_grid_visible(type != null))
	_on_snr_changed(SNRManager.snr)
	if not GameState.pending_save.is_empty():
		load_save_data(GameState.pending_save)
		GameState.pending_save = {}


## A játékállás JSON-ba írható formában.
func get_save_data() -> Dictionary:
	return {
		"act": GameState.active_act,
		"region": GameState.selected_region_id,
		"colony": colony.get_save_data(),
		"objectives": objectives.get_save_data(),
	}


func load_save_data(data: Dictionary) -> void:
	GameState.active_act = int(data.get("act", GameState.FIRST_ACT))
	GameState.selected_region_id = int(data.get("region", GameState.REGION_COUNT))
	colony.load_save_data(data.get("colony", {}))
	objectives.load_save_data(data.get("objectives", {}))


func _process(delta: float) -> void:
	_label_timer += delta
	if _label_timer >= LABEL_REFRESH_TIME:
		_label_timer = 0.0
		_refresh_deposits()


func _get_selectable_views() -> Array[Node3D]:
	var result: Array[Node3D] = []
	result.assign(_building_views.values())
	result.append_array(_deposit_views)
	return result


func _refresh_deposits() -> void:
	for view: DepositView in _deposit_views:
		view.refresh()


func _on_building_added(building: Building) -> void:
	var view := BuildingView.new()
	_views.add_child(view)
	view.setup(building, map.height_at(building.position))
	_building_views[building] = view


func _on_building_removed(building: Building) -> void:
	_building_views[building].queue_free()
	_building_views.erase(building)


func _on_drone_added(drone: Drone) -> void:
	var view := DroneView.new()
	_views.add_child(view)
	view.setup(drone, map, _drone_slot)
	_drone_slot += 1
	_drone_views[drone] = view


func _on_drone_removed(drone: Drone) -> void:
	_drone_views[drone].queue_free()
	_drone_views.erase(drone)


func _on_network_changed() -> void:
	for view: BuildingView in _building_views.values():
		view.refresh()
	_refresh_deposits()
	_terrain.update_coverage(colony.buildings)


func _on_snr_changed(value: float) -> void:
	(_noise_rect.material as ShaderMaterial).set_shader_parameter(&"noise_amount", 1.0 - value)
