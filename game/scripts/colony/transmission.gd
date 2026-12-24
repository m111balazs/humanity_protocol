class_name Transmission
extends RefCounted
## A 4-es alany adása. Az SNR dönti el, mennyi érthető belőle
## (vault/01_Lore/04_Act_II_Visszhangok.md).

const CLEAR_SNR: float = 0.85
const NO_SIGNAL: String = "Nincs vehető adás. Relétorony szükséges."


## Ennyi működő relé mellett, ilyen SNR-nél ez hallatszik.
static func get_text(relay_count: int, snr: float) -> String:
	if relay_count == 0:
		return NO_SIGNAL
	if relay_count < 3:
		return "„…Tizenkettő…”"
	if snr < 0.3:
		return "„…tt …gy… …jtó… …va…”"
	if snr < 0.6:
		return "„Itt Négy… Az ajtó zár… Tizenk…”"
	if not is_clear(snr):
		return "„Itt Négyes. Az ajtó zárva. Tizenkettő még…”"
	return "„Itt Négyes. Az ajtó zárva. Tizenkettő még odabent van.”"


static func is_clear(snr: float) -> bool:
	return snr >= CLEAR_SNR or is_equal_approx(snr, CLEAR_SNR)
