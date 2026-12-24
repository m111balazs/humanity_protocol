class_name Transmission
extends RefCounted
## A 4-es alany adása. Az SNR dönti el, mennyi érthető belőle
## (vault/01_Lore/04_Act_II_Visszhangok.md).

const CLEAR_SNR: float = 0.85
const NO_SIGNAL: String = "DLG_FOUR_NONE"


## Ennyi működő relé mellett, ilyen SNR-nél ez hallatszik (fordítási kulcs).
static func get_text_key(relay_count: int, snr: float) -> String:
	if relay_count == 0:
		return NO_SIGNAL
	if relay_count < 3:
		return "DLG_FOUR_WORD"
	if snr < 0.3:
		return "DLG_FOUR_0"
	if snr < 0.6:
		return "DLG_FOUR_1"
	if not is_clear(snr):
		return "DLG_FOUR_2"
	return "DLG_FOUR_3"


static func is_clear(snr: float) -> bool:
	return snr >= CLEAR_SNR or is_equal_approx(snr, CLEAR_SNR)
