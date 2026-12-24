class_name Drone
extends RefCounted
## Egy munkadrón állapota. A mozgását a Colony lépteti.

enum State { IDLE, OUTBOUND, GATHERING, RETURNING }

var state: State = State.IDLE
var position: Vector2 = Vector2.ZERO
var deposit: Deposit
var cargo_kind: ResourceKind.Id = ResourceKind.Id.METAL
var cargo: int = 0
var timer: float = 0.0
