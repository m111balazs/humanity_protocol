# ARCHITECTURE — Humanity Protocol (Godot 4, PC)

## Autoloadok (`game/autoloads/`)
- `snr_manager.gd`: központi `snr` állapot, `snr_changed(value)` jelzés, zajszint-számítás.
- `camera_mode_manager.gd`: `TPS` és `MACRO_MAP` módok közötti váltás, `mode_changed(new_mode)` jelzés (dialógus TPS-ben fut).
- `game_state.gd`: `active_act` (a jam-buildben 1–2, a `LAST_ACT` emelhető 4-re, ha a nyújtott cél belefér), `selected_region_id` (1–12, a lore alanyainak sorszáma), alapvető slice-állapotok.

## Jelenetek és rétegek
- `scenes/main/jam_slice.tscn`: a februári vertikális szelet belépési pontja.
- `scenes/modes/tps_world/`: karakter, környezet, dialógus-triggerek, gyűjtőpontok.
- `scenes/modes/macro_map/`: felülnézeti relé- és hálózat-áttekintés.
- `shaders/`: `hologram.gdshader`, `glitch_post.gdshader`, `macro_grid.gdshader`.
- `audio/buses/default_bus_layout.tres`: SNR-vezérelt hangbuszok.

## Célplatform és build
- Letölthető **PC** build a `builds/pc/` mappába (gitignored).
- Nincs külön FPS-mód, nincs Android/VR-scope a jam-verzióban.