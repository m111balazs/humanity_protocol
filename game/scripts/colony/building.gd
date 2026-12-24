class_name Building
extends RefCounted
## Egy megépített (vagy épülő) épület állapota. A megjelenítés a BuildingView dolga.

var type: BuildingType
var cell: Vector2i
var position: Vector2
## 0.0 és 1.0 között; 1.0-nál kész.
var progress: float = 0.0
## A játékos kapcsolója.
var enabled: bool = true
## Ténylegesen működik-e (kész, bekapcsolt, van energia, lefedettség, személyzet).
var active: bool = false
## Fordítási kulcs.
var status: String = ""
## Csak bányafejnél: a lelőhely, amelyen áll.
var deposit: Deposit
var production_timer: float = 0.0


func is_finished() -> bool:
	return progress >= 1.0


## Hátralévő építési idő valós másodpercben.
func get_remaining_time() -> float:
	return (1.0 - progress) * type.build_time


func can_toggle() -> bool:
	return is_finished() and type.id != BuildingType.Id.CORE and type.id != BuildingType.Id.STORAGE
