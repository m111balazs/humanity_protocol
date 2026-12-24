extends Node
## A jam-slice alapállapota: aktív felvonás és kiválasztott régió.

signal active_act_changed(act: int)
signal selected_region_changed(region_id: int)

const FIRST_ACT: int = 1
const LAST_ACT: int = 2
const REGION_COUNT: int = 12
const NO_REGION: int = 0

## A következő városjelenet ezt tölti be, majd kiüríti. Üresen új játék indul.
var pending_save: Dictionary = {}

var active_act: int = FIRST_ACT:
	set(value):
		var clamped: int = clampi(value, FIRST_ACT, LAST_ACT)
		if clamped == active_act:
			return
		active_act = clamped
		active_act_changed.emit(active_act)

## 1–12 közötti régióazonosító, vagy NO_REGION, ha nincs kiválasztva.
var selected_region_id: int = NO_REGION:
	set(value):
		if value < NO_REGION or value > REGION_COUNT:
			push_warning("Ismeretlen régióazonosító: %d" % value)
			return
		if value == selected_region_id:
			return
		selected_region_id = value
		selected_region_changed.emit(selected_region_id)


func reset() -> void:
	active_act = FIRST_ACT
	selected_region_id = NO_REGION
