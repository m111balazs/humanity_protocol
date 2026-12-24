class_name SkillTree
extends RefCounted
## Képességek. Minden városszint egy pontot ad. Egyelőre egyetlen csomópont van.

signal changed

const AWAKENING: StringName = &"awakening"
const COSTS: Dictionary[StringName, int] = {AWAKENING: 1}
const AWAKENING_DRONE_SPEED: float = 1.1

var _earned_points: int = 0
var _unlocked: Array[StringName] = []


func set_earned_points(points: int) -> void:
	_earned_points = points
	changed.emit()


func get_free_points() -> int:
	var spent: int = 0
	for skill: StringName in _unlocked:
		spent += COSTS[skill]
	return _earned_points - spent


func is_unlocked(skill: StringName) -> bool:
	return _unlocked.has(skill)


func can_unlock(skill: StringName) -> bool:
	return not is_unlocked(skill) and get_free_points() >= COSTS[skill]


func unlock(skill: StringName) -> bool:
	if not can_unlock(skill):
		return false
	_unlocked.append(skill)
	changed.emit()
	return true


func get_drone_speed_factor() -> float:
	return AWAKENING_DRONE_SPEED if is_unlocked(AWAKENING) else 1.0


func get_save_data() -> Dictionary:
	var unlocked: Array[String] = []
	for skill: StringName in _unlocked:
		unlocked.append(String(skill))
	return {"points": _earned_points, "unlocked": unlocked}


func restore(data: Dictionary) -> void:
	_earned_points = int(data.get("points", 0))
	for skill: String in data.get("unlocked", []):
		if COSTS.has(StringName(skill)):
			_unlocked.append(StringName(skill))
