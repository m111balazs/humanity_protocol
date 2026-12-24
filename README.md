# Humanity Protocol

Kísérleti sci-fi narratív–menedzsment játék prototípusa a **Telekom GameKraft** game jamre (*Téma: Jel a zajban*).

## Koncepció (röviden)
A 2187-es földfelszíni katasztrófa és a kényszerített evakuálás után a 12 kibernetikai tesztalany átvitele a **Kepler-442b** bolygóra meghibásodik. A játékos az egyikük, Tizenkettő, aki lezuhant túlélőnek hiszi magát, és a növekvő rendszerzajban próbálja összerakni a múlt töredékeit, a társak jelét és a saját létezésének határait.

A történet négy felvonásos. A jam-verzió az **I–II. felvonás**, a III–IV. nyújtott cél. A teljes lore a `vault/01_Lore/` mappában van (végig spoileres).

## Játékmenet és nézetek (Jam Scope)
- **TPS (Third-Person):** mozgás, nyersanyag-gyűjtés, korai automatizálás-interakció és **dialógusok** (külön FPS-mód nélkül).
- **3D Makró Térkép:** felülnézeti relé-, hálózat- és automatizálási áttekintés (a 12 régió/tesztalany a lore-ban jelenik meg, a jam-slice-ban szűkített játszható fókusszal).
- **SNR (Jel/Zaj) mechanika:** vezérli a hangszűrőket, a vizuális glitch/hologram effekteket és a dialógusok olvashatóságát.

## Technikai stack és célplatform
- **Motor:** Godot 4
- **Célplatform:** Letölthető **PC** build (`builds/pc/`, gitignored)
- **Munkafolyamat:** Git repó, Obsidian Vault (`vault/`), AI-támogatott fejlesztés (kód/asset-források naplózása a `docs/CREDITS_AND_AI.md` fájlban).

## Mappastruktúra
- `docs/` — specifikáció, architektúra, kredit/AI-napló, leadási checklist
- `vault/` — Obsidian lore-, dizájn- és devlog-jegyzetek
- `assets_raw/` — nyers Sculta/AI/külső forrásanyagok
- `tools/` — fejlesztői segédeszközök
- `CLAUDE.md`, `AGENTS.md` — AI-ágensek szabályai (Claude Code, illetve Codex); a gyökérben kell maradniuk, hogy betöltődjenek
- `game/` — Godot projekt
- `builds/` — lokális exportok (nincs verziókövetve)

## Mérföldkövek
- **Indulás:** 2026. december 5. (a projekt a jam keretében indult)
- **Leadási határidő:** 2027. február 28., 23:59 (GameKraft + itch.io)

## Kredit és AI-nyilatkozat
A külső és AI-generált elemek (3D modellek, hangok, kód) forrását és az itch.io-s `AI generation disclosure` alapját a `docs/CREDITS_AND_AI.md` fájl vezeti.