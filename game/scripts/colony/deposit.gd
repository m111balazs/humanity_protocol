class_name Deposit
extends RefCounted
## Nyersanyag-lelőhely a várostól távolabb.

const RADIUS: float = 5.0

## Fordítási kulcs.
var name_key: String
var resource: ResourceKind.Id
var position: Vector2
var amount: int
var initial_amount: int
var assigned_drones: int = 0
var mine: Building


func _init(p_name_key: String, p_resource: ResourceKind.Id, p_position: Vector2, p_amount: int) -> void:
	name_key = p_name_key
	resource = p_resource
	position = p_position
	amount = p_amount
	initial_amount = p_amount


func has_active_mine() -> bool:
	return mine != null and mine.active


## Kivesz legfeljebb ennyit. A kimerült lelőhely is ad egy keveset, hogy ne akadhasson el a játék.
func extract(wanted: int) -> int:
	if amount <= 0:
		return 1
	var taken: int = mini(wanted, amount)
	amount -= taken
	return taken
