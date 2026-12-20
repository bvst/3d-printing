# TIE-fighter på sokkel (gave til pappa)

**Type:** accessory (pyntemodell)  **Status:** designet – ikke printet ennå  **Printer:** Prusa XL+ 2T HF0.4

Stilisert TIE-fighter fra Imperiet, ca. 120 mm høye vinger, 85 mm bred, på rund sokkel (Ø 90 mm)
med teksten «BESTE PAPPA I GALAKSEN». Skipet står 15° med nesa opp og kan løftes av sokkelen.

![montert](out/assembly_front.png)

| Del | Fil | Antall på plata | Materiale | Plate | Retning | Support |
|-----|-----|-----------------|-----------|-------|---------|---------|
| Kule + armer | `out/body.3mf` | 2 halvdeler | PLA | Satin | deleflaten ned, armen opp | nei |
| Vinger | `out/wings.3mf` | 2 | PLA | Satin | innsiden ned, ribbene opp | nei |
| Sokkel | `out/stand.3mf` | 1 | PLA | Satin | flatt | nei |
| **Alt på én plate (én farge)** | `out/all_parts.3mf` | alle 5 delene | PLA | Satin | som over | nei |

Åpne .3mf-filene i PrusaSlicer → Slice → print. 0,2 mm lag, 3 vegger, 15 % infill (ligger i filene).

## Farger (eieren har hvit, svart, rød, blå)
| Print | Fil | Verktøy 1 | Verktøy 2 | Verktøybytte (ligger i filen) |
|-------|-----|-----------|-----------|-------------------------------|
| 1 Vinger | `out/wings.3mf` | hvit (ramme + nav) | svart (paneler) | starter på verktøy 2, ved 2,60 mm → verktøy 1 |
| 2 Sokkel | `out/stand.3mf` | rød (tekst) | svart | starter på verktøy 2, ved 5,20 mm → verktøy 1, ved 6,00 mm → verktøy 2 |
| 3 Kule + armer | `out/body.3mf` | hvit | – | ingen |

- Verktøybyttene og fargene er lagt inn i .3mf-filene (`# tool_change` i `<del>.slicer.ini`): bare åpne,
  Slice og print. Legg filamentene i verktøyene som i tabellen. PrusaSlicer lager et lite rensetårn selv.
- Sokkelen får en tynn rød ring (0,8 mm) nederst på stolpen, i samme høyde som teksten.
- `all_parts.3mf` gir alt i én farge i én print (206 × 218 mm). Et verktøybytte ved en laghøyde gjelder
  alle delene på plata, derfor separate filer for farger.

## Montering
1. Klipp to biter filament (1,75 mm) på **9 mm** – de er styrepinner mellom kulehalvdelene.
2. Lim halvdelene sammen (superlim) med pinnene i hullene. Hullet til sokkelen skal bli rundt.
3. Lim en vinge på hver arm: tappen på armen passer bare én vei i lommen på vingens glatte side.
   Ribbene skal peke utover.
4. Sett skipet på stolpen (ikke lim – da kan det tas av). Vinduet skal peke mot midten av teksten.

## Design
- Ingen målte verdier – ren pyntemodell. Alle valg står øverst i `_tie.scad` (størrelse, vinkel, tekst).
- Tekst endres med `base_text` (sett `""` for ingen tekst). Positur: `pose_pitch`.
- Detaljer: åttekantet cockpitvindu (nedsenkede ruter), luke på toppen, to ionemotorer bak,
  gravérte linjer på innsiden av vingene.
- Passform bruker `FIT_SNUG` (tapp/lomme, pinner) og `FIT_LOOSE` (stolpe i kula) fra `lib/common.scad`.
- `_assembly.scad` er bare forhåndsvisning (`out/assembly_*.png`), ikke en printfil.

## Usikkert / sjekk ved første print
- Stolpehullet er delt mellom to halvdeler; blir det for trangt, øk klaringen ved `post_d + FIT_LOOSE`.
- Vinduets rammer har 0,8 mm små overheng på loddrett flate – bør gå fint, men er ikke testet.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
