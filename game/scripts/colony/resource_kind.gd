class_name ResourceKind
extends RefCounted
## A készletezhető nyersanyagok.

enum Id { METAL, CRYSTAL, CIRCUIT }

const KEYS: Dictionary[int, String] = {
	Id.METAL: "metal",
	Id.CRYSTAL: "crystal",
	Id.CIRCUIT: "circuit",
}

const COLORS: Dictionary[int, Color] = {
	Id.METAL: Color("e39a68"),
	Id.CRYSTAL: Color("6fdcf0"),
	Id.CIRCUIT: Color("bfe873"),
}


static func get_display_name(kind: Id) -> String:
	return TranslationServer.translate("RES_%s_NAME" % KEYS[kind].to_upper())


static func get_description(kind: Id) -> String:
	return TranslationServer.translate("RES_%s_DESC" % KEYS[kind].to_upper())


static func get_icon(kind: Id) -> Texture2D:
	return load("res://ui/icons/%s.svg" % KEYS[kind])
