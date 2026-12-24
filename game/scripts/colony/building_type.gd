class_name BuildingType
extends RefCounted
## Egy épülettípus adatai. A példányokat a BuildingCatalog hozza létre.

enum Id { CORE, SOLAR, HUB, STORAGE, FABRICATOR, FILTER, RELAY, MINE }
## CITY: csak a városi fennsíkon. FIELD: bárhol a relélefedettségben. DEPOSIT: lelőhelyre.
enum Placement { CITY, FIELD, DEPOSIT }

var id: Id
var display_name: String
var description: String
var placement: Placement = Placement.CITY
## Nyersanyag (ResourceKind.Id) -> mennyiség.
var cost: Dictionary[int, int] = {}
var build_time: float = 4.0
var power_output: int = 0
var power_use: int = 0
var drones_provided: int = 0
var drones_required: int = 0
var storage_bonus: int = 0
## Ennyivel emeli az automatizálás zaját, amíg működik. Negatív érték: szűr.
var noise: float = 0.0
var coverage_radius: float = 0.0
## Foglalt cellák az él mentén (páratlan szám).
var footprint: int = 1
