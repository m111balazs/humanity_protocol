extends Node
## A nézetek közötti váltás. Egyelőre csak a makró térkép készült el, a TPS későbbre maradt.

signal mode_changed(new_mode: Mode)

enum Mode { TPS, MACRO_MAP }

## Csak olvasható: a set_mode() és a toggle_mode() változtatja.
var current_mode: Mode:
	get:
		return _current_mode

var _current_mode: Mode = Mode.MACRO_MAP


func set_mode(new_mode: Mode) -> void:
	if new_mode == _current_mode:
		return
	_current_mode = new_mode
	mode_changed.emit(_current_mode)


func toggle_mode() -> void:
	set_mode(Mode.MACRO_MAP if _current_mode == Mode.TPS else Mode.TPS)
