class_name MacroCamera
extends Camera3D
## Felülnézeti kamera: a várostól a teljes makró térképig zoomol.
## Saját órát használ, így szünetben és gyorsításkor is egyformán mozog.

const MIN_DISTANCE: float = 22.0
const MAX_DISTANCE: float = 205.0
const CITY_DISTANCE: float = 84.0
## Az áttekintő nézet lejjebb néz, hogy az építési sáv ne takarja a déli lelőhelyet.
const OVERVIEW_OFFSET: float = 14.0
const ZOOM_STEP: float = 1.14
const PAN_SPEED: float = 0.9
const ROTATE_SPEED: float = 1.6
const DRAG_ROTATE_SPEED: float = 0.006
const SMOOTHING: float = 10.0
const NEAR_PITCH: float = deg_to_rad(46.0)
const FAR_PITCH: float = deg_to_rad(68.0)

var _focus := Vector2.ZERO
var _distance: float = CITY_DISTANCE
var _yaw: float = 0.5
var _shown_focus := Vector2.ZERO
var _shown_distance: float = CITY_DISTANCE
var _shown_yaw: float = 0.5
var _last_ticks: int = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	var ticks: int = Time.get_ticks_usec()
	var delta: float = minf((ticks - _last_ticks) / 1000000.0, 0.1)
	_last_ticks = ticks
	var pan: Vector2 = Input.get_vector(&"camera_left", &"camera_right", &"camera_forward", &"camera_back")
	_pan(pan * _distance * PAN_SPEED * delta)
	_yaw += Input.get_axis(&"camera_rotate_left", &"camera_rotate_right") * ROTATE_SPEED * delta
	var weight: float = 1.0 - exp(-SMOOTHING * delta)
	_shown_focus = _shown_focus.lerp(_focus, weight)
	_shown_distance = lerpf(_shown_distance, _distance, weight)
	_shown_yaw = lerpf(_shown_yaw, _yaw, weight)
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_overview"):
		toggle_overview()
	elif event is InputEventMouseButton and event.is_pressed():
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_WHEEL_UP:
			_distance = maxf(_distance / ZOOM_STEP, MIN_DISTANCE)
		elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_distance = minf(_distance * ZOOM_STEP, MAX_DISTANCE)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if motion.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			_yaw -= motion.relative.x * DRAG_ROTATE_SPEED
		elif motion.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			_pan(-motion.relative * _distance * 0.0016)


## A teljes térkép és a város közelnézete között vált.
func toggle_overview() -> void:
	_focus = Vector2.ZERO
	if _distance > (CITY_DISTANCE + MAX_DISTANCE) * 0.5:
		_distance = CITY_DISTANCE
	else:
		_distance = MAX_DISTANCE
		_pan(Vector2.DOWN * OVERVIEW_OFFSET)


func _pan(offset: Vector2) -> void:
	var limit := Vector2.ONE * RegionMap.PLAY_HALF_SIZE
	_focus = (_focus + offset.rotated(-_yaw)).clamp(-limit, limit)


func _apply() -> void:
	var zoom: float = inverse_lerp(CITY_DISTANCE, MAX_DISTANCE, _shown_distance)
	var pitch: float = lerpf(NEAR_PITCH, FAR_PITCH, clampf(zoom, 0.0, 1.0))
	var view_basis := Basis(Vector3.UP, _shown_yaw) * Basis(Vector3.RIGHT, -pitch)
	var target := Vector3(_shown_focus.x, 1.0, _shown_focus.y)
	global_transform = Transform3D(view_basis, target + view_basis.z * _shown_distance)
