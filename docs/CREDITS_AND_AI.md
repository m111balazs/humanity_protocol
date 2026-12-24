# CREDITS_AND_AI — Forrás- és AI-napló

Ezt a fájlt folyamatosan frissíteni kell, hogy az itch.io-s leírásban a külső assetek kreditálása és az `AI generation disclosure` pontos legyen.

## Használati szabályok
- Csak jogtiszta assetek és források használhatók.
- Minden AI-generált vagy külső elemnél rögzíteni kell a típust, az eszközt/forrást (pl. `Codex`, `Claude Code`, `Sculta`), a licencet és a felhasználás módját.

## Nyilvántartás

| Típus | Fájl / Mappa | Eszköz / Forrás | Licenc / Megjegyzés | Felhasználás (kód/shader/asset) |
| :--- | :--- | :--- | :--- | :--- |
| Kód | `game/autoloads/` | Claude Code (AI-támogatott) | Saját projekt | Váz-autoloadok / állapotgép |
| Doksik | `CLAUDE.md`, `AGENTS.md` | Codex + Claude Code (AI-támogatott) | Saját projekt | Ágens-szabályok |
| Doksik | `docs/GAME_SPEC.md`, `docs/ARCHITECTURE.md`, `README.md` | Claude Code (AI-támogatott) | Saját projekt | Specifikáció és leírás igazítása a történethez |
| Kód | `game/scripts/`, `game/tests/`, `game/scenes/modes/macro_map/` | Claude Code (AI-generált) | Saját projekt | Városmenedzsment, makró térkép, kezelőfelület, tesztek |
| 3D modell | `game/scripts/view/low_poly_models.gd` | Claude Code (AI-generált, kódból épített) | Saját projekt | Ideiglenes low poly épületek, drón, lelőhelyek, roncs |
| Ikonok | `game/ui/icons/` | Claude Code (AI-generált) | Saját projekt | Nyersanyag-, épület- és HUD-ikonok (SVG) |
| Betűkészlet | `game/ui/fonts/` | Chakra Petch (Cadson Demak), a `@fontsource/chakra-petch` csomagból | SIL Open Font License 1.1 (`OFL.txt`), nem AI | A kezelőfelület betűkészlete |
| Szöveg / Fordítás | `game/localization/game.csv` | Claude Code (AI-generált) | Saját projekt | Játékszövegek és dialógusok angolul, németül, magyarul |
| 3D modell | `assets_raw/models/` | Sculta | Ellenőrizendő | Relé, kapszula, kristály, hologram |
| Hang / Zene | `game/audio/` | [Kitöltendő] | [CC / AI / Saját] | Ambient, zajréteg, SFX |
| Shader | `game/shaders/` | Claude Code (AI-generált) | Saját projekt | Hologram, glitch, makró rács |
| Projektfájl / Jelenet | `game/project.godot`, `game/export_presets.cfg`, `game/scenes/main/` | Claude Code (AI-generált) | Saját projekt | Godot-projekt, Windows-exportbeállítás, belépő jelenet |
| Hangbusz | `game/audio/buses/default_bus_layout.tres` | Claude Code (AI-generált) | Saját projekt | Üres hangbusz-kiosztás |
| Lore / Szöveg | `vault/01_Lore/` | Claude Code (AI-generált), a készítő AI-jal generált vázlata alapján | Saját projekt | Történet, karakterek, régiók, naplószövegek |
