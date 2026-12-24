class_name DialogueCatalog
extends RefCounted
## Melyik küldetés elején és végén ki beszél. A szöveg a localization/game.csv-ben van,
## DLG_<START|DONE>_<KÜLDETÉS>_<sorszám> kulccsal.

const SYSTEM := DialogueLine.Speaker.SYSTEM
const SELF := DialogueLine.Speaker.SELF
const SIGNAL := DialogueLine.Speaker.SIGNAL

const ON_START: Dictionary[StringName, Array] = {
	&"gather": [SYSTEM, SELF, SYSTEM, SYSTEM],
	&"grow": [SELF, SYSTEM],
	&"first_relay": [SELF, SYSTEM, SYSTEM],
	&"first_mine": [SYSTEM, SYSTEM],
	&"circuits": [SELF, SELF, SYSTEM],
	&"triangulate": [SELF, SYSTEM],
	&"listen": [SYSTEM, SELF, SELF],
}
const ON_DONE: Dictionary[StringName, Array] = {
	&"first_relay": [SELF, SIGNAL, SYSTEM, SELF],
	&"listen": [SIGNAL, SELF, SYSTEM],
}


static func get_start_lines(quest: Quest) -> Array[DialogueLine]:
	return _create_lines("START", ON_START, quest.id)


static func get_done_lines(quest: Quest) -> Array[DialogueLine]:
	return _create_lines("DONE", ON_DONE, quest.id)


static func _create_lines(moment: String, table: Dictionary[StringName, Array], quest_id: StringName) -> Array[DialogueLine]:
	var lines: Array[DialogueLine] = []
	var speakers: Array = table.get(quest_id, [])
	for i: int in speakers.size():
		lines.append(DialogueLine.new(speakers[i], "DLG_%s_%s_%d" % [moment, quest_id.to_upper(), i + 1]))
	return lines
