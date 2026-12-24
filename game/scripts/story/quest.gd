class_name Quest
extends RefCounted
## Egy küldetés leírása. A haladását a QuestLog számolja.

enum Kind { ACT, SIDE }

var id: StringName
var kind: Kind
var act: int
var xp: int
var target: int
## Ennek a küldetésnek a teljesítése nyitja meg. Üres: kezdettől elérhető.
var unlocked_by: StringName


func _init(p_id: StringName, p_kind: Kind, p_act: int, p_xp: int, p_target: int, p_unlocked_by: StringName = &"") -> void:
	id = p_id
	kind = p_kind
	act = p_act
	xp = p_xp
	target = p_target
	unlocked_by = p_unlocked_by


func get_title() -> String:
	return tr("QUEST_%s_TITLE" % id.to_upper())


func get_hint() -> String:
	return tr("QUEST_%s_HINT" % id.to_upper())
