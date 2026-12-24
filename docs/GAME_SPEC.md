# GAME_SPEC — Humanity Protocol

## Pitch (1 mondat)
Egy hibás átvitel miatt 12 emberi tudat szorul a Kepler-442b zajos AI-hálózatába — a játékosnak a növekvő rendszerzajban kell megtalálnia a társak jelét és a saját múltjának töredékeit, mielőtt a valódi emberiség megérkezik és tisztítást indít.

## Témaillesztés („Jel a zajban”)
- **Zaj:** a Föld pusztulása, a kapszula meghibásodása, a mikrochip-hálózat interferenciája, a túlzott automatizálás mellékhatásai és a széteső emlékek.
- **Jel:** a 12 digitalizált tudat megmaradt identitása, a relékből kiszűrhető üzenetek és a közeledő flotta jelzése.

## Történet
A teljes lore a `vault/01_Lore/` mappában van, kezdőlapja a `00_Lore_Index.md`. A történet négy felvonásos, ez a spec a jam-build tartalmát rögzíti.

## Jam Scope (I–II. felvonás)
- **Nyitó cinematik (kb. 50 mp):** a „hamis ébredés”, zuhanás kapszula nélkül.
- **Act I (A leszállás és az első jel):** túlélés a Vörös lapályon, a kiborg-illúzió, a füstölgő roncs, az első relé és az első adás, amelyből egyetlen szó érthető: „Tizenkettő”.
- **Act II (A visszhangok hálózata):** a chip-rétegek, az automatizálás zaja, és a 4-es alany (Tomas Berg) adása. Tomast a játékos csak hallja és messziről látja.
- **Jam-befejezés:** a Roncsállomás peremén a játékos leállítja a gépeit, hogy meghallja a teljes mondatot, vagy hagyja zajba fulladni. A hős keze mindkét esetben fényszálakra bomlik.
- **Játszható régiók:** 12 (Vörös lapály) és 4 (Roncsállomás). A választóképernyőn mind a 12 régió profilja látszik, spoilermentes szöveggel.

## Nyújtott cél (III–IV. felvonás)
Csak akkor kezdünk bele, ha az I–II. felvonás végigjátszható és a PC-build stabil.
- **Act III (A hamis tükör):** találkozás Tomasszal, a vihar, a hologram-test felismerése, a 11-es és a 12-es összeíródott emlékei.
- **Act IV (A leszálló flotta):** az Auditor és a három kérdés, stabilitás-mechanika, fázisváltás, adat-szkennelés, három befejezés (Áldozat, Átvétel, Szimbiózis).

## Nézetek és irányítási logika
- **TPS (Third-Person):** mozgás, kézi/korai automatizált nyersanyag-gyűjtés és **minden dialógus** (külön FPS-mód nincs).
- **3D Makró Térkép:** felülnézeti relé-, hálózat- és automatizálási áttekintés (nincs közvetlen párbeszéd).

## SNR (Jel/Zaj) mechanika
- Az `SNRManager` 0.0–1.0 közötti értéket tart fenn: 1.0 a tiszta jel, 0.0 a teljes zaj.
- Hat a hangbusz-szűrőkre (low-pass/torzítás), a vizuális glitch/hologram shaderre és a TPS-dialógusok olvashatóságára.
- Az automatizálás növeli az átviteli kapacitást, de emelheti a hálózati zajt.
- A 4-es adása az SNR szerint válik érthetővé: „Itt Négyes. Az ajtó zárva. Tizenkettő még odabent van.” A sávok a `vault/01_Lore/04_Act_II_Visszhangok.md` jegyzetben vannak.
