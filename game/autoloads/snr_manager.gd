extends Node
## Központi SNR (jel/zaj) állapot. Az érték 0.0 (csak zaj) és 1.0 (tiszta jel) közötti.

signal snr_changed(value: float)

const SNR_MIN: float = 0.0
const SNR_MAX: float = 1.0

## A jelminőség zaj nélkül. A zajforrások ebből vonnak le.
var base_signal: float = SNR_MAX:
	set(value):
		base_signal = clampf(value, SNR_MIN, SNR_MAX)
		_recalculate()

## Csak olvasható: a base_signal és a zajforrások határozzák meg.
var snr: float:
	get:
		return _snr

var _snr: float = SNR_MAX
var _noise_sources: Dictionary[StringName, float] = {}


## Beállítja egy nevesített zajforrás (pl. automatizálás) erősségét; 0.0 törli.
func set_noise_source(source_id: StringName, amount: float) -> void:
	var clamped: float = clampf(amount, 0.0, 1.0)
	if is_zero_approx(clamped):
		_noise_sources.erase(source_id)
	else:
		_noise_sources[source_id] = clamped
	_recalculate()


func clear_noise_source(source_id: StringName) -> void:
	set_noise_source(source_id, 0.0)


## Az összesített zajszint 0.0 és 1.0 között.
func get_noise_level() -> float:
	var total: float = 0.0
	for amount: float in _noise_sources.values():
		total += amount
	return clampf(total, 0.0, 1.0)


func reset() -> void:
	_noise_sources.clear()
	base_signal = SNR_MAX


func _recalculate() -> void:
	var new_snr: float = clampf(base_signal - get_noise_level(), SNR_MIN, SNR_MAX)
	if is_equal_approx(new_snr, _snr):
		return
	_snr = new_snr
	snr_changed.emit(_snr)
