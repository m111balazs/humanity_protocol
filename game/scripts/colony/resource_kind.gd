class_name ResourceKind
extends RefCounted
## A készletezhető nyersanyagok.

enum Id { METAL, CRYSTAL, CIRCUIT }

const NAMES: Dictionary[int, String] = {
	Id.METAL: "Fém",
	Id.CRYSTAL: "Kristály",
	Id.CIRCUIT: "Áramkör",
}

const COLORS: Dictionary[int, Color] = {
	Id.METAL: Color("d98a5b"),
	Id.CRYSTAL: Color("6fd6e8"),
	Id.CIRCUIT: Color("b6e36a"),
}
