# ARCHITECTURE — Humanity Protocol (Godot 4, PC)

## Autoloadok (`game/autoloads/`)
- `snr_manager.gd`: központi `snr` állapot, `snr_changed(value)` jelzés, zajszint-számítás.
- `camera_mode_manager.gd`: `MACRO_MAP` (alapértelmezett) és `TPS` (elhalasztva) mód, `mode_changed(new_mode)` jelzés.
- `game_state.gd`: `active_act` (a jam-buildben 1–2, a `LAST_ACT` emelhető 4-re, ha a nyújtott cél belefér), `selected_region_id` (1–12, a lore alanyainak sorszáma), alapvető slice-állapotok.

## Jelenetek és rétegek
- `scenes/main/jam_slice.tscn`: a februári vertikális szelet belépési pontja.
- `scenes/modes/macro_map/macro_map.tscn`: a városmenedzsment nézete, a `macro_map.gd` köti össze a rétegeket.
- `scenes/modes/tps_world/`: elhalasztva, még nem létezik.
- `scripts/colony/`: a szimuláció (készlet, épületek, drónok, energia, lefedettség, városszint, képességek). Nem hivatkozik a megjelenítésre.
- `scripts/story/`: küldetések (`quest_log.gd`) és dialógusok (`dialogue_catalog.gd`).
- `localization/game.csv`: a játékon belüli szövegek angolul, németül és magyarul. Kódba csak fordítási kulcs kerül, a kulcsok meglétét teszt ellenőrzi.
- Mentés: `MacroMap.get_save_data()` ad pillanatképet, betöltés a jelenetváltás előtt beállított `GameState.pending_save`-ből.
- `scripts/view/`: 3D nézetek, kamera, egérkezelés. A `low_poly_models.gd` az ideiglenes modellek egyetlen forrása, a végleges grafika ezt váltja ki.
- `scripts/ui/`: a kezelőfelület paneljei.
- `tests/colony_test.tscn`: a szimuláció tesztje, exportba nem kerül. Futtatás: `godot --headless --path game res://tests/colony_test.tscn`.
- `shaders/`: `hologram.gdshader`, `glitch_post.gdshader`, `macro_grid.gdshader`.
- `audio/buses/default_bus_layout.tres`: SNR-vezérelt hangbuszok (még üres).

## Célplatform és build
- Letölthető **PC** build a `builds/pc/` mappába (gitignored).
- Nincs külön FPS-mód, nincs Android/VR-scope a jam-verzióban.