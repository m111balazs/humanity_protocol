# Project Rules: Humanity Protocol

## 1. Projekt és Scope Korlátok
- **Verseny:** Telekom GameKraft game jam (*Téma: Jel a zajban*).
- **Határidő:** 2027. február 28., 23:59 (dupla leadás: GameKraft + itch.io).
- **Motor:** Godot 4 (GDScript / gdshader).
- **Célplatform:** Kizárólag letölthető **PC** build (`builds/pc/`, gitignored). Nincs Android APK, nincs WebGL, nincs VR.
- **Narratív scope:** 1–2 felvonásos (Act) vertikális szelet; 12 régió/tesztalany a lore-ban és a választóképernyőn, a jam-buildben 1–2 játszható régió.
- **Kamerák és dialógus:** Egyelőre egyetlen nézet van: a **3D Makró Térkép** (városmenedzsment, nyersanyagszerzés, relék). A **TPS** elhalasztva, nem törölve; ne kezdj bele külön kérés nélkül. **Nincs külön FPS-mód.**
- **Grafika:** Egyelőre ideiglenes **low poly** modellek kódból (`game/scripts/view/low_poly_models.gd`), a végleges grafika a core featurek után jön.
- **Fő mechanika (SNR):** Az `SNRManager` (0.0–1.0) értéke közvetlenül vezérli a hangbusz-szűrőt, a vizuális glitch/hologram shadert és a vett adás (később a dialógusok) olvashatóságát.

## 2. Kódolási és Architektúra Szabályok
- A változtatások (diffek) legyenek kicsik, fókuszáltak és modulárisak.
- **Core Autoloadok (`game/autoloads/`):** `snr_manager.gd`, `camera_mode_manager.gd`, `game_state.gd`. Ne szórj szét globális állapotokat a jelenetfájlokban.
- Ne módosíts feleslegesen generált vagy nyers asseteket (`assets_raw/`).
- Használj tiszta típusjelölést (typed GDScript) és jelzés-alapú (`signal`) kommunikációt a nézetek és a UI között.

## 3. Kötelező Dokumentáció- és DevLog-rutin
**Minden jelentősebb munkamenet, funkció, refactor vagy scope-döntés végén automatikusan hajtsd végre az alábbiakat:**

### A. Napi DevLog létrehozása / frissítése
- Helye: `vault/05_Devlog_Jam/YYYY-MM-DD-<rovid-tema>.md` (az aznapi dátummal).
- Ha aznapra már létezik DevLog-fájl, **frissítsd** azt új szekcióval vagy bővítsd a pontokat; ne duplikáld feleslegesen.
- **`docs/CREDITS_AND_AI.md`:** Minden új AI-generált vagy külső elem (kód, 3D modell, hang, zene, shader, textúra) esetén azonnal vegyél fel új sort a táblázatba. Az **Eszköz / Forrás** oszlopban **mindig jelöld meg a ténylegesen részt vevő ágenst/eszközt** (pl. `Codex` vagy `Claude Code`, ha mindketten dolgoztak rajta, akkor `Codex + Claude Code`), a **Licenc / Megjegyzés** oszlopban pedig tüntesd fel, hogy AI-támogatott/generált elem-e.
- **Kötelező formátum** (az `2026-12-24-setup.md` mintájára):
  ```markdown
  ---
  date: YYYY-MM-DD
  project: Kepler-442b
  jam: Telekom GameKraft
  theme: Jel a zajban
  tags: [devlog, godot, jam]
  ---

  # DevLog — <Rövid cím összefoglaló> (YYYY-MM-DD)

  ## Mai cél
  <1-2 mondat arról, mi volt a cél.>

  ## Elvégzett munka / Meghozott döntések
  - **<Terület>:** <konkrét változtatás, fájl vagy döntés.>

  ## Nyitott kérdések / Következő lépések
  - <Konkrét feladat. következő>