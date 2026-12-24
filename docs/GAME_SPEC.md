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
- **3D Makró Térkép:** jelenleg az egyetlen nézet. A városközelitől a teljes régióig zoomol, itt zajlik az építés, a nyersanyagszerzés és a relék kezelése.
- **TPS (Third-Person):** elhalasztva (2026-12-24-i döntés), nem törölve. Addig a történet a vett adáson és a célokon keresztül jut el a játékoshoz.

## Városmenedzsment (core loop)
1. **Nyersanyag:** a fém- és kristálylelőhelyek a városi fennsíkon kívül vannak. A játékos drónokat oszt be, amelyek a Magba vagy a legközelebbi raktárba hordanak.
2. **Építés:** a városi épületek csak a fennsíkra kerülhetnek, a relé bárhová a lefedettségen belül, a bányafej lefedett lelőhelyre.
3. **Korlátok:** energia, szabad drónok és tárhely.
4. **Terjeszkedés:** a relé növeli a lefedettséget, így elérhetők a távolabbi, nagyobb lelőhelyek. A második relétől áramkör is kell hozzá.
5. **Dilemma:** a bányafej és a gyártósor gyors, de zajos. A 4-es adásához csend kell.

| Épület | Hatás | Zaj |
| :--- | :--- | :--- |
| Mag | +8 energia, 4 drón, 150 tárhely, lefedettség | – |
| Napelemmező | +6 energia | – |
| Dróncsarnok | +3 drón | – |
| Raktár | +150 tárhely, lerakodóhely | – |
| Bányafej | dupla rakomány, gyorsabb rakodás | +7% |
| Relétorony | lefedettség, −15% bolygózaj | – |
| Gyártósor | 2 fém + 2 kristály → 1 áramkör, 2 drónt köt le | +6% |
| Jelszűrő | elnyeli a gépzaj egy részét | −10% |

**Építési idő:** valós időben telik, a gyorsítás nem rövidíti, szünetben áll.

**Városszint:** tapasztalat építésből és küldetésekből jön, később világeseményekből és expedíciókból is. Minden szint +25 tárhelyet és egy képességpontot ad.

**Képességfa:** egyetlen csomópont van benne, „Az ébredés” (+10% drónsebesség).

**Küldetések:** a fő küldetések sorban követik egymást, mellettük négy mellékküldetés van. Egyszerre egy küldetés követhető. A fontos lépéseket dialógus kíséri, közben a játék megáll.

**Nyelv:** az alap az angol, mellette német és magyar.

**Célok sorrendben:** drónok beosztása, energia és drónok, első relé (I. felvonás vége), első bányafej, 10 áramkör, három relé, az adás végighallgatása legalább 85%-os jellel. A számok a `game/scripts/colony/building_catalog.gd` és `colony.gd` fájlban hangolhatók.

## SNR (Jel/Zaj) mechanika
- Az `SNRManager` 0.0–1.0 közötti értéket tart fenn: 1.0 a tiszta jel, 0.0 a teljes zaj.
- Hat a vizuális glitch shaderre, a drónok sebességére és a vett adás olvashatóságára. A hangbusz-szűrő a hangokkal együtt készül el.
- Az automatizálás növeli az átviteli kapacitást, de emelheti a hálózati zajt.
- A 4-es adása az SNR szerint válik érthetővé: „Itt Négyes. Az ajtó zárva. Tizenkettő még odabent van.” A sávok a `vault/01_Lore/04_Act_II_Visszhangok.md` jegyzetben vannak.
