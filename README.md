# Humanity Protocol

Kísérleti sci-fi narratív–menedzsment játék prototípusa a **Telekom GameKraft** game jamre (*Téma: Jel a zajban*).

## Koncepció (röviden)
A 2187-es földfelszíni katasztrófa és a kényszerített evakuálás után a 12 kibernetikai tesztalany átvitele a **Kepler-442b** bolygóra meghibásodik. A játékos az egyikük, Tizenkettő, aki lezuhant túlélőnek hiszi magát, és a növekvő rendszerzajban próbálja összerakni a múlt töredékeit, a társak jelét és a saját létezésének határait.

A történet négy felvonásos. A jam-verzió az **I–II. felvonás**, a III–IV. nyújtott cél. A teljes lore a `vault/01_Lore/` mappában van (végig spoileres).

## Játékmenet és nézetek (Jam Scope)
- **3D Makró Térkép (ez készül most):** városépítés a Mag körül, drónos nyersanyagszerzés a várostól távolabbi lelőhelyeken, relék és automatizálás. A grafika egyelőre low poly.
- **TPS (Third-Person):** elhalasztva, a városmenedzsment alapjai után dől el.
- **SNR (Jel/Zaj) mechanika:** vezérli a hangszűrőket, a vizuális glitch effektet, a drónok sebességét és a vett adás olvashatóságát.

## Irányítás
| Gomb | Művelet |
| :--- | :--- |
| W / S, nyilak, jobb gombos húzás | térkép mozgatása |
| A / D, középső gombos húzás | forgatás |
| Görgő | zoom |
| M | váltás a város és a teljes makró térkép között |
| 1–7, bal kattintás | épület kiválasztása és lerakása (Shift: több egymás után) |
| Esc, jobb kattintás | építés megszakítása (az Esc a kijelölést, az ablakot és a dialógust is bezárja) |
| Szóköz | szünet, dialógus közben folytatás |
| Ctrl+Szóköz | sebességváltás (1x, 2x) |
| Q / E / K / C / T | küldetések, készlet, képességek, város, tippek |
| Esc, ha nincs mit bezárni | szünetmenü: mentés, betöltés, beállítások |
| Szóköz vagy Esc a cinematic alatt | átugrás |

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