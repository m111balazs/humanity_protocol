# GAME_SPEC — Humanity Protocol

## Pitch (1 mondat)
Egy hibás átvitel miatt 12 emberi tudat szorul a Kepler-442b zajos AI-hálózatába — a játékosnak a növekvő rendszerzajban (SNR) kell megtalálnia a társak jelét és a saját múltjának töredékeit, mielőtt a valódi emberiség megérkezik és tisztítást indít.

## Témaillesztés („Jel a zajban”)
- **Zaj:** a Föld pusztulása, a kapszula meghibásodása, a mikrochip-hálózat interferenciája, a túlzott automatizálás mellékhatásai és a széteső emlékek.
- **Jel:** a 12 digitalizált tudat megmaradt identitása, a relékből kiszűrhető üzenetek és a közeledő flotta jelzése.

## Jam Scope (1–2 Felvonás)
- **Act I (Leszállás és az első jel):** a felszíni túlélés és a kiborg-illúzió alapjai, rövid, töredékes emlékképekkel.
- **Act II (Visszhangok és az első törés):** a chip-rétegek és az első tesztalany felbukkanása; a játékos már sejti, hogy a teste nem szimpla biológiai/fém burkolat.
- **Lore-háttér (12 régió):** a választóképernyőn mind a 12 tesztalany/régió profilja látszik, de a jam-slice-ban 1–2 játszható régió a fókusz (a többi későbbi inkubációs tartalom).

## Nézetek és irányítási logika
- **TPS (Third-Person):** mozgás, kézi/korai automatizált nyersanyag-gyűjtés és **minden dialógus** (külön FPS-mód nincs).
- **3D Makró Térkép:** felülnézeti relé-, hálózat- és automatizálási áttekintés (nincs közvetlen párbeszéd).

## SNR (Jel/Zaj) mechanika
- Az `SNRManager` 0.0–1.0 közötti (vagy százalékos) értéket tart fenn.
- Hat a hangbusz-szűrőkre (low-pass/torzítás), a vizuális glitch/hologram shaderre és a TPS-dialógusok olvashatóságára.
- Az automatizálás növeli az átviteli kapacitást, de emelheti a hálózati zajt.