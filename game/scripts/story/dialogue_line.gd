class_name DialogueLine
extends RefCounted
## Egy dialógussor: ki beszél, és melyik fordítási kulcsot mondja.

enum Speaker { SYSTEM, SELF, SIGNAL }

const SPEAKER_KEYS: Dictionary[int, String] = {
	Speaker.SYSTEM: "DLG_SPEAKER_SYSTEM",
	Speaker.SELF: "DLG_SPEAKER_SELF",
	Speaker.SIGNAL: "DLG_SPEAKER_SIGNAL",
}

var speaker: Speaker
var text_key: String


func _init(p_speaker: Speaker, p_text_key: String) -> void:
	speaker = p_speaker
	text_key = p_text_key
