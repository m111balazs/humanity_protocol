class_name GameSpeed
extends Node
## A játék sebessége: szünet, 1× és 2×. Dialógus közben az idő áll.

signal changed

const SPEEDS: Array[float] = [1.0, 2.0]

var speed: float = 1.0
var paused: bool = false

var _held: bool = false


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"speed_next", false, true):
		next_speed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"speed_pause", false, true):
		set_paused(not paused)
		get_viewport().set_input_as_handled()


func set_speed(value: float) -> void:
	speed = value
	paused = false
	_apply()


## Szünetből az előző sebesség tér vissza, különben a következő jön.
func next_speed() -> void:
	set_speed(speed if paused else SPEEDS[(SPEEDS.find(speed) + 1) % SPEEDS.size()])


func set_paused(value: bool) -> void:
	paused = value
	_apply()


## Megállítja az időt a játékos beállításának elvesztése nélkül.
func set_held(value: bool) -> void:
	_held = value
	_apply()


func _apply() -> void:
	Engine.time_scale = 0.0 if paused or _held else speed
	changed.emit()
